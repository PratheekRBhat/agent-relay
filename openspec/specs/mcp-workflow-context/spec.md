## Purpose

Agent Relay exposes reusable MCP resources and prompts for cross-service work item coordination.

## Requirements

### Requirement: Common work item resources
The system SHALL expose MCP resources for common read-only board views and work item context.

#### Scenario: List pending work item resources
- **WHEN** an MCP client lists available resources or resource templates
- **THEN** the response includes discoverable entries or templates for pending work items, pending work items by service, blocked work items, a work item by id, work item comments, work item events, and status conventions

#### Scenario: Read pending work items
- **WHEN** an MCP client reads `agent-relay://work-items/pending`
- **THEN** the response contains JSON for work items whose status is `pending`, ordered newest first

#### Scenario: Read pending work items for a service
- **WHEN** an MCP client reads `agent-relay://work-items/pending/nirikshana`
- **THEN** the response contains JSON for pending work items whose owner service is `nirikshana`, ordered newest first

#### Scenario: Read work item context
- **WHEN** an MCP client reads a valid `agent-relay://work-items/{id}` resource
- **THEN** the response contains JSON for that work item

#### Scenario: Read related comments and events
- **WHEN** an MCP client reads valid `agent-relay://work-items/{id}/comments` or `agent-relay://work-items/{id}/events` resources
- **THEN** the response contains JSON for the requested comments or events ordered oldest first

#### Scenario: Unknown resource
- **WHEN** an MCP client reads an unknown or missing work item resource
- **THEN** the server returns an MCP resource not found error

### Requirement: Workflow prompts
The system SHALL expose MCP prompts for shared cross-service agent workflows.

#### Scenario: List workflow prompts
- **WHEN** an MCP client lists prompts
- **THEN** the response includes prompts named `pick_next_work_item`, `handoff_to_service`, `ask_for_clarification`, `resolve_work_item`, `create_dependency_request`, and `summarize_work_item`

#### Scenario: Get next-work prompt
- **WHEN** an MCP client gets the `pick_next_work_item` prompt
- **THEN** the returned prompt instructs the agent to inspect pending work, choose a suitable item, claim it before starting, and add comments when clarification is needed

#### Scenario: Get handoff prompt
- **WHEN** an MCP client gets the `handoff_to_service` prompt
- **THEN** the returned prompt instructs the agent to create a dependent work item with `parent_id`, correct requester and owner services, structured payload, and a parent comment explaining the dependency

#### Scenario: Get resolution prompt
- **WHEN** an MCP client gets the `resolve_work_item` prompt
- **THEN** the returned prompt instructs the agent to capture completion details in `resolution`, update the status to `resolved`, and add a comment when useful context should remain visible

### Requirement: Separation of shared workflows and repo-specific rules
The system SHALL keep MCP prompts focused on shared Agent Relay workflow rules rather than repository-specific implementation standards.

#### Scenario: Prompt defers repo-specific work
- **WHEN** an MCP client gets any workflow prompt
- **THEN** the prompt reminds the agent to follow repo-local skills, docs, and validation commands for service-specific implementation details
