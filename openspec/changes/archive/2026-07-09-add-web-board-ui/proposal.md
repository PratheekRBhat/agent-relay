## Why

Agent Relay now has a useful queue, comments, events, MCP tools, resources, and prompts, but humans still need a quick way to see what is happening without querying the API manually.

A small Rails-served board UI gives visibility into pending, active, blocked, and resolved work while preserving the current local-first, manual phase-one workflow.

## What Changes

- Add a lightweight web UI served by the existing Rails app.
- Show work items grouped by status for quick queue visibility.
- Let a user inspect one work item with its description, payload, resolution, comments, and event history.
- Let a user add comments from the UI for clarifications, decisions, and implementation-time discoveries.
- Let a user perform basic status actions such as claim, block, and resolve through the existing REST endpoints.
- Keep the first version dependency-light: no separate frontend service, no SPA framework, and no automation loop.

## Capabilities

### New Capabilities

- `web-board-ui`: Browser-based visibility and light manual operation for Agent Relay work items, comments, and events.

### Modified Capabilities

- None.

## Impact

- Adds a root web route or static page to the existing Rails app.
- Reuses existing REST endpoints for work items, comments, events, claim, and update actions.
- May add small UI-specific controller/view/static assets if needed.
- Does not change the MCP contract or database schema.
