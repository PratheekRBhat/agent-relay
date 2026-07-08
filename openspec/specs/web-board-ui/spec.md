## Purpose

Browser-based visibility and manual operation for Agent Relay work items, comments, and events.

## Requirements

### Requirement: Board Overview
The system SHALL provide a browser-accessible board that shows work items grouped by status.

#### Scenario: View grouped board
- **WHEN** a user opens the Agent Relay web UI
- **THEN** the system shows pending, in-progress, blocked, and resolved work item groups

#### Scenario: Inspect work item summary
- **WHEN** work items are visible on the board
- **THEN** each item shows its title, requester service, owner service, priority, item type, and last updated time

### Requirement: Work Item Detail
The system SHALL allow a user to inspect the full context for a selected work item.

#### Scenario: View selected work item
- **WHEN** a user selects a work item from the board
- **THEN** the system shows the work item's description, payload, resolution, status, requester service, owner service, priority, and item type

#### Scenario: View discussion and audit context
- **WHEN** a user views a selected work item
- **THEN** the system shows comments oldest first and events oldest first

### Requirement: Manual Commenting
The system SHALL allow a user to add comments to a work item from the web UI.

#### Scenario: Add clarification comment
- **WHEN** a user submits a comment for a selected work item
- **THEN** the system creates the comment and shows it in the work item's comment history

#### Scenario: Preserve implementation discovery context
- **WHEN** a user records a clarification, decision, escalation, or implementation-time discovery
- **THEN** the system stores it as a work item comment rather than an event-only audit entry

### Requirement: Manual Status Actions
The system SHALL allow a user to perform basic manual work item actions from the web UI.

#### Scenario: Claim work item
- **WHEN** a user claims a work item for an owner service
- **THEN** the system moves the work item to `in_progress` and refreshes the board state

#### Scenario: Block or resolve work item
- **WHEN** a user changes a work item status to `blocked` or `resolved`
- **THEN** the system updates the work item and refreshes the visible detail and board state

### Requirement: Local Lightweight Delivery
The system SHALL deliver the first web UI from the existing Rails application without requiring a separate frontend server.

#### Scenario: Run existing server
- **WHEN** a user starts Agent Relay with the existing Rails server command
- **THEN** the web UI is available from that same local server

#### Scenario: Avoid separate frontend stack
- **WHEN** the first web UI is implemented
- **THEN** the implementation does not require a separate React, Vite, or terminal UI application
