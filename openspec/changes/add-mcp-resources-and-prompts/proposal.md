## Why

Agent Relay now has enough MCP tools to act as a local board, but agents still need shared read-only views and workflow guidance. Adding MCP resources and prompts keeps common board reads and cross-service playbooks inside the server instead of duplicating them across repo-local skills.

## What Changes

- Add MCP resources for common work item views, specific work item context, comments, events, and status conventions.
- Add MCP prompts for common agent workflows such as picking the next item, handing work to another service, asking for clarification, resolving work, creating dependency requests, and summarizing work history.
- Keep existing MCP tools for actions and controlled queries.
- Do not replace repo-local skills for service-specific rules such as test commands, documentation requirements, or codebase conventions.

## Capabilities

### New Capabilities

- `mcp-workflow-context`: Agent Relay exposes reusable MCP resources and prompts for cross-service work item coordination.

### Modified Capabilities

- None.

## Impact

- Affects the Rails MCP server under `app/tools/agent_relay/mcp`.
- Adds read-only MCP resource handlers for board and work item context.
- Adds MCP prompt handlers for workflow playbooks.
- Updates integration tests for MCP resource and prompt listing/reading.
- Updates README usage guidance for resources, prompts, and the remaining role of repo-local skills.
