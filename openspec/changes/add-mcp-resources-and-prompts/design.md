## Context

Agent Relay currently exposes the board through REST endpoints and MCP tools. Tools are useful for actions and controlled queries, but common read-only board views and repeatable cross-service workflows are better represented as MCP resources and prompts.

The Rails app already uses the official Ruby MCP SDK and mounts a stateless Streamable HTTP transport at `/mcp`. Existing tools operate on `WorkItem`, `WorkItemComment`, and `WorkItemEvent` through ActiveRecord and service objects.

## Goals / Non-Goals

**Goals:**

- Expose stable read-only MCP resources for common board views and individual work item context.
- Expose MCP prompts that encode shared cross-service workflow playbooks.
- Keep MCP tools focused on actions and precise ad hoc queries.
- Keep repo-specific implementation rules outside Agent Relay unless they are generic workflow rules.

**Non-Goals:**

- Do not add a custom UI.
- Do not replace repo-local skills that describe codebase-specific standards or validation commands.
- Do not add LLM sampling, elicitation, subscriptions, or roots support in this change.
- Do not add new database tables.

## Decisions

### Resources Are Read-Only Board Views

Agent Relay will register MCP resources and/or resource templates for common read paths:

- `agent-relay://work-items/pending`
- `agent-relay://work-items/pending/{service}`
- `agent-relay://work-items/blocked`
- `agent-relay://work-items/{id}`
- `agent-relay://work-items/{id}/comments`
- `agent-relay://work-items/{id}/events`
- `agent-relay://status-conventions`

Resources will return JSON text with `application/json` MIME type. This keeps the output easy for agents to inspect and avoids creating a second response format.

Alternative considered: use only `list_work_items`, `list_comments`, and `list_events` tools. That works, but it forces agents to know which tool/filter combination represents common board views. Resources make those views discoverable as context.

### Prompts Encode Shared Workflow Playbooks

Agent Relay will register MCP prompts for cross-service workflows:

- `pick_next_work_item`
- `handoff_to_service`
- `ask_for_clarification`
- `resolve_work_item`
- `create_dependency_request`
- `summarize_work_item`

Prompts will return instruction messages that reference the existing MCP tools and resource URIs. They will not call tools directly. The agent remains responsible for reading context, choosing actions, and asking the user when needed.

Alternative considered: keep these as repo-local skills. That duplicates shared workflow rules across ClientDeck, Nirikshana, and DataForge agents. Repo-local skills should remain for repo-specific implementation details.

### Existing Tools Stay

The current tools remain the action surface:

- `create_work_item`
- `list_work_items`
- `claim_work_item`
- `update_work_item`
- `add_comment`
- `list_comments`
- `list_events`

`list_work_items` remains useful for exact controlled queries that are not worth promoting to named resources.

### No Status Enforcement Yet

The prompt/resource change will document status conventions but will not enforce enum validation. Agents may still need temporary statuses while the workflow is settling.

## Risks / Trade-offs

- [Risk] Resource and tool behavior diverge for the same board data -> Mitigation: resources should reuse the same ActiveRecord scopes and serializers used by tools/controllers.
- [Risk] Prompts become too verbose or over-prescriptive -> Mitigation: prompts should describe workflow steps and expected tool/resource usage, not repo-specific implementation commands.
- [Risk] Dynamic resource URIs are hard to discover -> Mitigation: provide resource templates for parameterized work item and service-specific URIs where supported by the SDK.
- [Risk] Agents treat prompts as a replacement for local repo standards -> Mitigation: README and prompt text should explicitly defer codebase-specific rules to repo-local skills/docs.

## Migration Plan

1. Add MCP resource definitions, resource templates, and a resource read handler.
2. Add MCP prompt classes for the shared workflows.
3. Register resources, resource templates, and prompts in the existing MCP server.
4. Add integration tests for `resources/list`, `resources/templates/list`, `resources/read`, `prompts/list`, and `prompts/get`.
5. Update README with the resource URI catalog and prompt catalog.

Rollback is removing the registrations and new files. No database migration is involved.

## Open Questions

- Should `blocked` resources include all blocked items or be split by owner service as soon as the first version lands?
- Should prompt names include service-specific variants later, or should service-specific behavior stay entirely in repo-local skills?
