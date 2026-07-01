# Agent Relay

Local MCP-backed coordination service for cross-repo coding agents.

## GitHub Description

Local work-item relay for coordinating coding agents across microservices.

## What It Does

Agent Relay is a small Rails API service that exposes an MCP endpoint for agent coordination.

It tracks work items, audit events, and comments for local cross-service agent workflows.

Current MCP tools:

- `create_work_item`
- `list_work_items`
- `update_work_item`
- `add_comment`
- `list_comments`
- `ping_tool`

## Setup

```sh
bundle install
bin/rails db:create
```

## Run

```sh
bin/rails server -b 127.0.0.1 -p 3020
```

MCP is mounted at:

```text
http://127.0.0.1:3020/mcp
```

## Smoke Check

```sh
curl -sS -X POST http://127.0.0.1:3020/mcp \
  -H 'Content-Type: application/json' \
  -H 'Accept: application/json' \
  -d '{"jsonrpc":"2.0","id":1,"method":"tools/call","params":{"name":"ping_tool","arguments":{}}}'
```

Expected response:

```json
{"jsonrpc":"2.0","id":1,"result":{"content":[{"type":"text","text":"agent-relay mcp is alive"}],"isError":false}}
```

## Tests

```sh
bin/rails test
```
