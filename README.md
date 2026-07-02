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
bin/rails server -b 127.0.0.1 -p 3020
```

MCP endpoint:

```text
http://127.0.0.1:3020/mcp
```

## MCP Tools

- `create_work_item`: create a work item for another service and record a `created` event.
- `list_work_items`: list newest work items first with optional exact filters.
- `claim_work_item`: assign a work item to a service and move it to `in_progress`.
- `update_work_item`: update supplied fields and record an `updated` event.
- `add_comment`: add a clarification, answer, or context note to a work item.
- `list_comments`: list comments for a work item oldest first.
- `list_events`: list audit events for a work item oldest first.
- `ping_tool`: check that the MCP server is reachable.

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
curl -sS -X POST http://127.0.0.1:3020/mcp \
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
