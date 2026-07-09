## Why

Agent Relay can already store clarification comments, dependency requests, and work item state, but Claude Code sessions still need a manual prompt to notice that a blocked question has been answered.

A Claude Code channel bridge lets Agent Relay push relevant comment updates into an already-open Claude Code session, while preserving the user's control: closing the session stops delivery instead of spawning new work.

## What Changes

- Add a local stdio MCP channel executable for Claude Code, implemented in Ruby inside the Rails repo unless the SDK proves unsuitable.
- Advertise the Claude-specific `experimental.claude/channel` capability from that executable.
- Poll Agent Relay for new comments or comment resolution events that target the active Claude-side agent/session.
- Emit `notifications/claude/channel` events into the open Claude Code session with work item and comment metadata.
- Keep Rails and Postgres as the source of truth; the channel bridge is only a live notification adapter.
- Do not start, resume, or automate Claude Code sessions when no session is open.
- Leave two-way replies, permission relay, and generalized automation for later changes.

## Capabilities

### New Capabilities

- `claude-channel-notifications`: Live Claude Code channel delivery for Agent Relay comment updates while a Claude Code session is open.

### Modified Capabilities

- None.

## Impact

- Adds a repo-local stdio MCP executable, likely `bin/agent-relay-channel`.
- Uses the existing Ruby MCP SDK dependency if it supports the needed channel capability and notification path.
- Reads existing work item/comment state through Rails models or existing local API code.
- May add minimal comment targeting/read-state fields only if existing data cannot safely identify which comments should notify which agent.
- Adds tests for capability declaration, notification payload shape, polling/read-state behavior, and "no forced resume" semantics.
- Adds README/setup notes for launching Claude Code with the development channel flag during the research preview.
