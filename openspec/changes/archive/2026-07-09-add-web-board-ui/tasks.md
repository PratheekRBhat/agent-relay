## 1. Rails UI Entry Point

- [x] 1.1 Add a root route for the Agent Relay board.
- [x] 1.2 Add the minimal controller/view or static entry point needed to serve the board from the existing Rails server.

## 2. Board And Detail Experience

- [x] 2.1 Render work items grouped by `pending`, `in_progress`, `blocked`, and `resolved`.
- [x] 2.2 Show compact work item summary fields: title, requester service, owner service, priority, item type, and last updated time.
- [x] 2.3 Load and display selected work item details, including description, payload, resolution, status, requester service, owner service, priority, and item type.
- [x] 2.4 Load and display selected work item comments and events oldest first.

## 3. Manual Actions

- [x] 3.1 Add a comment form that posts to the existing comments endpoint and refreshes the selected item context.
- [x] 3.2 Add claim, block, and resolve actions using the existing claim/update endpoints.
- [x] 3.3 Keep comments visible near status actions so clarifications and escalations stay first-class.

## 4. Verification And Docs

- [x] 4.1 Add focused tests for the UI route and the JSON flows the UI depends on.
- [x] 4.2 Run `bin/rails test`.
- [x] 4.3 Update README with the local web UI URL and first-version scope.
