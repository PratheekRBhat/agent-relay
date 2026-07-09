## ADDED Requirements

### Requirement: Claude channel bridge executable
The system SHALL provide a local stdio MCP executable that Claude Code can run as a channel server for Agent Relay notifications.

#### Scenario: Initialize channel server
- **WHEN** Claude Code initializes the channel MCP server
- **THEN** the server declares the experimental `claude/channel` capability
- **AND** the server provides instructions explaining that Agent Relay comment updates arrive as channel events

#### Scenario: Run as session-owned process
- **WHEN** the Claude Code session exits or disconnects from the stdio MCP process
- **THEN** the channel bridge exits or stops delivering notifications
- **AND** the system does not start a replacement Claude Code session

### Requirement: Targeted comment notification delivery
The system SHALL emit Claude channel notifications for Agent Relay comments that target the configured channel agent.

#### Scenario: Notify for targeted comment
- **WHEN** a new work item comment is created with metadata targeting the configured channel agent
- **THEN** the channel bridge emits a `notifications/claude/channel` notification
- **AND** the notification content includes the comment body and enough context for the agent to continue work
- **AND** the notification metadata includes the work item id, comment id, actor service, and comment kind when present

#### Scenario: Ignore unrelated comment
- **WHEN** a new work item comment is created without metadata targeting the configured channel agent
- **THEN** the channel bridge does not emit a Claude channel notification for that comment

#### Scenario: Configure channel identity
- **WHEN** the channel bridge starts with an explicit channel agent identity
- **THEN** only comments targeting that identity are delivered to that channel process

### Requirement: Live-only notification scope
The system SHALL treat Claude channel notifications as live session hints rather than durable delivery state.

#### Scenario: Skip existing backlog on startup
- **WHEN** the channel bridge starts and matching comments already exist
- **THEN** the bridge records its initial cursor
- **AND** the bridge does not emit notifications for the pre-existing backlog

#### Scenario: Deliver new matching comment after startup
- **WHEN** a matching comment is created after the channel bridge has started
- **THEN** the bridge emits one notification for that comment

#### Scenario: Avoid duplicate notifications in one process
- **WHEN** the poll loop observes the same matching comment more than once
- **THEN** the bridge emits at most one notification for that comment during the current process lifetime

### Requirement: Polling failure handling
The system SHALL handle local polling failures without corrupting the MCP stdio stream.

#### Scenario: Polling fails temporarily
- **WHEN** the channel bridge cannot read comments because Rails or the database is temporarily unavailable
- **THEN** the bridge logs a tagged error to stderr
- **AND** the bridge retries after a backoff
- **AND** the bridge does not write non-JSON diagnostic output to stdout

### Requirement: Channel setup documentation
The system SHALL document how to run the Agent Relay channel with Claude Code during the research preview.

#### Scenario: Read setup instructions
- **WHEN** a developer reads the Agent Relay setup documentation
- **THEN** the documentation shows the channel server config
- **AND** the documentation shows the Claude Code development-channel launch flag needed for custom channels
- **AND** the documentation states that notifications only arrive while the Claude Code session is open
