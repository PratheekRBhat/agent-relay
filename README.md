# Agent Relay

Local MCP-backed coordination service for cross-repo coding agents.

## GitHub Description

Local work-item relay for coordinating coding agents across microservices.

## What It Does

Agent Relay is a small Rails API service that exposes an MCP endpoint for agent coordination.

For now it only proves the MCP server is wired correctly with a `ping_tool`.
The work-item board schema and real tools come next.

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
