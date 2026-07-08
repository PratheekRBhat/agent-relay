# Agent Relay

Local work-item relay for coordinating coding agents across microservices.

Agent Relay is a small Rails API service with an MCP endpoint. It gives repo-specific agents a shared local board for work items, audit events, and comments.

## Model

- `work_items`: current state of the request.
- `work_item_events`: append-only audit trail written by work item actions.
- `work_item_comments`: discussion, questions, answers, and implementation context.

## Setup

```sh
bundle install
bin/rails db:create db:migrate
```

## Run

```sh
bin/rails server -b 127.0.0.1 -p 4020
```

MCP endpoint:

```text
http://127.0.0.1:4020/mcp
```

Web board UI:

```text
http://127.0.0.1:4020/
```

The first web UI is intentionally local and lightweight. It shows work items grouped by status, selected item details, comments, events, and basic manual actions for adding comments, claiming work, blocking work, and resolving work. It is served by the existing Rails process and does not require a separate frontend server.

## MCP Client Setup

Start Agent Relay first:

```sh
bin/rails server -b 127.0.0.1 -p 4020
```

For MCP clients that support Streamable HTTP, use:

```json
{
  "mcpServers": {
    "agent-relay": {
      "type": "http",
      "url": "http://127.0.0.1:4020/mcp"
    }
  }
}
```

The same example lives in `.mcp.example.json`.

Claude Code can also add it directly:

```sh
claude mcp add --transport http agent-relay http://127.0.0.1:4020/mcp
```

Quick non-mutating smoke test:

```sh
curl -sS -X POST http://127.0.0.1:4020/mcp \
  -H 'Content-Type: application/json' \
  -H 'Accept: application/json' \
  -d '{"jsonrpc":"2.0","id":1,"method":"tools/list"}'
```

## MCP Surface

Use MCP tools for actions, MCP resources for shared read-only board context, and MCP prompts for reusable workflow playbooks.

Repo-local skills and docs still own service-specific implementation rules, test commands, and codebase conventions.

## MCP Tools

- `create_work_item`: create a work item for another service and record a `created` event.
- `list_work_items`: list newest work items first with optional exact filters. Returns `{ "work_items": [...] }`.
- `claim_work_item`: assign a work item to a service and move it to `in_progress`.
- `update_work_item`: update supplied fields and record an `updated` event.
- `add_comment`: add a clarification, answer, or context note to a work item.
- `list_comments`: list comments for a work item oldest first. Returns `{ "comments": [...] }`.
- `list_events`: list audit events for a work item oldest first. Returns `{ "events": [...] }`.
- `ping_tool`: check that the MCP server is reachable.

## MCP Resources

Static resources:

- `agent-relay://work-items/pending`: newest pending work items across all services.
- `agent-relay://work-items/blocked`: newest blocked work items across all services.
- `agent-relay://status-conventions`: shared status and priority guidance.

Resource templates:

- `agent-relay://work-items/pending/{service}`: newest pending work items for one owner service.
- `agent-relay://work-items/{id}`: one work item by id.
- `agent-relay://work-items/{id}/comments`: comments for one work item, oldest first.
- `agent-relay://work-items/{id}/events`: audit events for one work item, oldest first.

All MCP resources return JSON text with MIME type `application/json`.

## MCP Prompts

- `pick_next_work_item`: inspect pending work, choose the best actionable item, and claim it.
- `handoff_to_service`: create a tracked child work item when another service must take over part of the request.
- `ask_for_clarification`: ask a precise question and block the item only when the answer is required to proceed.
- `resolve_work_item`: record outcome, validation, and follow-up context before marking the item resolved.
- `create_dependency_request`: create a clear child dependency request with enough context for another service to act.
- `summarize_work_item`: summarize state, history, blockers, dependencies, validation, and next action.

Prompts reference the existing MCP tools and resources instead of executing actions directly.

## Work Item Fields

- `requester_service`: service asking for the work, for example `clientdeck`.
- `owner_service`: service expected to act, for example `nirikshana` or `data-forge`.
- `actor_service`: service or agent performing an action.
- `status`: use `pending`, `in_progress`, `blocked`, or `resolved`.
- `priority`: lower number means higher priority.
- `item_type`: free-form for now, commonly `requirement`, `dependency`, `bug`, or `clarification`.
- `parent_id`: links dependent child work to a parent item.
- `payload`: structured request details.
- `resolution`: structured completion details.

## MCP Example

```sh
curl -sS -X POST http://127.0.0.1:4020/mcp \
  -H 'Content-Type: application/json' \
  -H 'Accept: application/json' \
  -d '{
    "jsonrpc": "2.0",
    "id": 1,
    "method": "tools/call",
    "params": {
      "name": "create_work_item",
      "arguments": {
        "title": "Add health score",
        "description": "Expose health score on organisation detail.",
        "requester_service": "clientdeck",
        "owner_service": "nirikshana",
        "priority": 2,
        "payload": {
          "endpoint": "/api/v1/organisations/:id"
        }
      }
    }
  }'
```

## REST API

```text
GET    /work_items
POST   /work_items
GET    /work_items/:id
PATCH  /work_items/:id
DELETE /work_items/:id
POST   /work_items/:id/claim

GET    /work_items/:work_item_id/comments
POST   /work_items/:work_item_id/comments
GET    /work_item_comments/:id
PATCH  /work_item_comments/:id
DELETE /work_item_comments/:id

GET    /work_items/:work_item_id/events
GET    /work_item_events/:id
```

`GET /work_items` supports exact-match filters:

```text
owner_service
requester_service
status
priority
item_type
parent_id
```

## Tests

```sh
bin/rails test
```
