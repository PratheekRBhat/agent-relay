---
name: agent-relay
description: Use when working across multiple local service agents that need to coordinate via Agent Relay, create or pick up work items, request clarification, hand work to another service, resolve work, or understand the local MCP board for clientdeck, nirikshana, data-forge, or similar services.
---

# Agent Relay

Agent Relay is a local Rails MCP service for coordinating work between service-specific coding agents.

Use it when a request crosses service boundaries, needs a durable handoff, or needs visible context for another agent to pick up later.

Do not use it for a one-agent change that can be completed directly in the current repo.

## Why It Exists

- Keep cross-service work out of chat memory.
- Make ownership explicit with `requester_service` and `owner_service`.
- Preserve clarification and implementation context as comments.
- Force implementation-time surprises into visible comments instead of private guesses.
- Preserve state changes as events.
- Let each service agent pick up only the work meant for it.

## Start Here

Agent Relay usually runs at:

```text
http://127.0.0.1:3020/mcp
```

Use MCP tools for actions:

- `create_work_item`: ask another service to do work.
- `list_work_items`: query the board with exact filters.
- `claim_work_item`: take ownership before starting work.
- `update_work_item`: change status or record resolution.
- `add_comment`: ask questions, answer questions, or leave context.
- `list_comments`: read discussion history.
- `list_events`: read the audit trail.

Use MCP resources for common read-only context:

- `agent-relay://work-items/pending`
- `agent-relay://work-items/pending/<owner_service>`
- `agent-relay://work-items/blocked`
- `agent-relay://work-items/<id>`
- `agent-relay://work-items/<id>/comments`
- `agent-relay://work-items/<id>/events`
- `agent-relay://status-conventions`

Use MCP prompts when you want the server's workflow guidance:

- `pick_next_work_item`
- `handoff_to_service`
- `ask_for_clarification`
- `resolve_work_item`
- `create_dependency_request`
- `summarize_work_item`

## Basic Workflow

1. Read pending work for your service with `agent-relay://work-items/pending/<owner_service>`.
2. Read the item, comments, and events before acting.
3. Claim the item with `claim_work_item` before implementation.
4. Add comments for clarification, decisions, handoffs, or useful context.
5. Stop and add a comment when implementation reality conflicts with the plan.
6. Create a child work item when another service must act.
7. Resolve the item only after recording what changed and how it was validated.

Escalate instead of improvising when code behavior, validation output, data shape, or repo conventions contradict the work item plan.

Always follow the target repo's local skills, docs, and validation commands for the actual code change.
