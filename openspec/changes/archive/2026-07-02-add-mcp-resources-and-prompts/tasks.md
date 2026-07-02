## 1. Resource Catalog

- [x] 1.1 Add MCP resource definitions and resource templates for common board views and dynamic work item context.
- [x] 1.2 Implement a resource read handler that resolves Agent Relay URIs through existing ActiveRecord scopes.
- [x] 1.3 Return JSON resource contents with stable ordering for pending work, comments, and events.
- [x] 1.4 Return MCP resource not found errors for unknown URIs or missing work item ids.

## 2. Workflow Prompts

- [x] 2.1 Add prompt classes for `pick_next_work_item`, `handoff_to_service`, `ask_for_clarification`, `resolve_work_item`, `create_dependency_request`, and `summarize_work_item`.
- [x] 2.2 Include prompt arguments only where needed, such as work item id, target service, or owner service.
- [x] 2.3 Make prompt messages reference existing MCP tools and resources instead of duplicating implementation logic.
- [x] 2.4 Add explicit reminders in prompt text to follow repo-local skills and docs for service-specific implementation rules.

## 3. Server Registration

- [x] 3.1 Register resources, resource templates, and prompts in the existing MCP server.
- [x] 3.2 Keep existing tool registrations unchanged except for any shared helper extraction needed by resources and prompts.

## 4. Verification And Docs

- [x] 4.1 Add integration tests for `resources/list`, `resources/templates/list`, and `resources/read`.
- [x] 4.2 Add integration tests for `prompts/list` and `prompts/get`.
- [x] 4.3 Run `bin/rails test`.
- [x] 4.4 Update README with the resource URI catalog, prompt catalog, and the tools/resources/prompts split.
