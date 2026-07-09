## Context

Agent Relay is a local Rails API and MCP server for coordinating work between service-specific agents. It already stores work items, comments, and events, and exposes REST endpoints for CRUD-style actions.

The missing piece is human visibility. A user currently needs MCP calls, curl, or direct API inspection to understand queue state, blockers, comments, and recent activity.

## Goals / Non-Goals

**Goals:**

- Provide a browser UI for viewing the Agent Relay board.
- Reuse the existing Rails process and REST endpoints.
- Make comments and events easy to inspect beside each work item.
- Allow basic manual actions: add comment, claim, block, resolve.
- Keep the first version simple enough to run locally with the existing server.

**Non-Goals:**

- Do not add a separate frontend application or dev server.
- Do not add agent automation, polling workers, or OpenCode integration.
- Do not change the MCP contract.
- Do not add authentication or multi-user authorization in this local-first phase.

## Decisions

### Serve the UI from Rails

Use the existing Rails app to serve the first UI.

Alternative considered: a separate React/Vite app. That would make sense once the UI becomes rich enough to justify a frontend toolchain, but it adds a second server and more moving parts before the board proves useful.

### Reuse REST APIs for Actions

Use existing REST routes for work item listing, detail, claim, update, comments, and events.

Alternative considered: make the UI call MCP directly. MCP is the agent surface, while the REST controllers already fit browser-style actions and are easier to exercise from vanilla JavaScript.

### Start with a Board and Detail View

Show status-grouped work items first, then reveal the selected item with details, payload, resolution, comments, and events.

Alternative considered: a terminal UI or Thor CLI. That is useful for quick commands later, but it does not solve the main visibility problem as well as a browser board.

### Keep the First UI Dependency-Light

Prefer Rails views, static HTML, and small vanilla JavaScript over a frontend framework for the first implementation.

Alternative considered: Hotwire, React, or another UI framework. Those can be added later if interaction complexity grows, but they are not required for listing, filtering, reading, and posting comments.

## Risks / Trade-offs

- [Risk] The UI grows beyond what vanilla JavaScript handles comfortably -> Mitigation: keep the first pass scoped to board/detail/manual actions and revisit a frontend stack only when the file becomes painful.
- [Risk] REST behavior and UI expectations drift -> Mitigation: add integration/system-level tests for the JSON flows the UI depends on.
- [Risk] Local unauthenticated UI exposes data on the developer machine -> Mitigation: bind the Rails server to localhost and document that this is a local tool.
- [Risk] Status actions hide important judgment calls -> Mitigation: keep comments first-class in the detail view and make add-comment available before/alongside state changes.
