## Context

Agent Relay is a local Rails app with REST endpoints, MCP tools, MCP resources, workflow prompts, and Postgres-backed work items, comments, and events. Comments already carry free-form JSON `metadata`, which gives agents a place to mark clarification questions, answers, and intended recipients without adding schema before the channel behavior proves useful.

Claude Code Channels are research-preview MCP servers that run as local stdio subprocesses. A channel advertises `experimental.claude/channel` and writes `notifications/claude/channel` events into the active Claude Code session. That means delivery exists only while Claude Code keeps the MCP subprocess alive.

## Goals / Non-Goals

**Goals:**

- Notify an already-open Claude Code session when Agent Relay receives a relevant comment.
- Keep Agent Relay's Rails app and Postgres database as the source of truth.
- Implement the first channel bridge in Ruby so it lives naturally inside this Rails repo.
- Use comment metadata for targeting in phase one.
- Make notification delivery session-scoped and non-durable.
- Document the Claude Code research-preview launch command.

**Non-Goals:**

- Do not auto-start, resume, or spawn Claude Code sessions.
- Do not build a general automation runner.
- Do not implement two-way channel replies in this change.
- Do not implement Claude Code permission relay in this change.
- Do not add Slack, Discord, Telegram, or other chat bridge support.
- Do not guarantee delivery for comments created while the Claude Code session is closed.

## Decisions

### Add a Ruby stdio channel executable

Add a repo-local executable such as `bin/agent-relay-channel` that boots enough Rails context to read comments and uses the Ruby MCP SDK's stdio transport.

The server will advertise:

```ruby
capabilities: {
  experimental: {
    "claude/channel": {}
  }
}
```

Alternative considered: TypeScript/Bun bridge. That matches Claude's examples, but it adds a second runtime for a small adapter and duplicates access to Agent Relay data.

Alternative considered: mount this into the existing HTTP MCP endpoint. Claude Code Channels require a stdio subprocess, so the HTTP endpoint is the wrong surface for push delivery.

### Use comment metadata for targeting

Use existing `work_item_comments.metadata` for phase-one routing. The bridge will look for a configured target value, initially something like:

```json
{
  "target_agent": "claude",
  "kind": "clarification_answer"
}
```

The active channel process will receive its identity from an environment variable such as `AGENT_RELAY_CHANNEL_AGENT`, defaulting to `claude`.

Alternative considered: add dedicated columns such as `target_agent`, `delivered_at`, or `resolved_comment_id`. Those may become useful, but metadata is enough for the first local workflow and avoids a migration before the shape settles.

### Poll Rails data from the channel process

The channel process will run a lightweight poll loop beside the stdio MCP transport. On each interval it will read comments newer than the process start cursor, filter them by metadata target, and emit matching channel notifications.

Each notification will include concise content plus metadata attributes such as:

- `work_item_id`
- `comment_id`
- `actor_service`
- `kind`

Alternative considered: add database notifications, SSE, or ActionCable. Those are cleaner for scale, but polling is enough for a local-first session bridge and is easier to debug.

### Keep delivery live-only

The bridge will keep an in-memory seen set or timestamp cursor. It will skip the backlog present at startup and only notify for comments created while the channel process is alive.

Alternative considered: durable delivery tracking. That would create a second queue semantics beside Agent Relay's real queue. For this workflow, closing Claude Code is an intentional pause, so missed live notifications are acceptable.

### Fail soft

If Rails boot or polling fails, the channel process should log tagged errors to stderr and retry with backoff where possible. It should not write malformed JSON-RPC to stdout.

## Risks / Trade-offs

- [Risk] Claude Code Channels are still research-preview and can change -> Mitigation: isolate all channel behavior in one executable and document the required Claude Code flag.
- [Risk] Ruby MCP SDK channel support is less battle-tested than TypeScript examples -> Mitigation: add a small integration test around capability declaration and raw notification output; switch only the bridge to TypeScript if Ruby blocks us.
- [Risk] Metadata targeting can drift because it is not schema-enforced -> Mitigation: document the metadata contract and add tests around the values the bridge recognizes.
- [Risk] Polling may miss comments during process restarts -> Mitigation: make this explicit as live-only behavior and keep durable state in comments/work items rather than delivery state.
- [Risk] Channel content is prompt-visible input -> Mitigation: only deliver local Agent Relay comments, include source metadata, and keep the bridge bound to local Rails data.

## Migration Plan

1. Add tests that describe the channel capability, notification payload, metadata filtering, backlog skip, and poll failure behavior.
2. Add the channel runner and any small supporting service objects.
3. Document `.mcp.json` or Claude config setup and the `--dangerously-load-development-channels server:<name>` command.
4. Verify with automated tests and, when practical, a manual Claude Code channel smoke.

Rollback is removing the channel entry from Claude Code config. The Rails app, database, REST API, and existing MCP endpoint continue to work without the channel process.

## Open Questions

- Should the default agent identity be `claude`, `claude-code`, or fully configurable with no default?
- Should the bridge filter only by `metadata.target_agent`, or also accept `metadata.target_service` for service-level notifications?
- Should a later change add a visible comment convention for `resolves_comment_id` once the clarification-answer flow gets used in real work?
