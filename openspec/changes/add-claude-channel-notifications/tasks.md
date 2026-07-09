## 1. Channel Contract Tests

- [ ] 1.1 Add tests for the channel server initialization response declaring `experimental.claude/channel`.
- [ ] 1.2 Add tests for notification payload shape, including content, work item id, comment id, actor service, and kind metadata.
- [ ] 1.3 Add tests for metadata targeting so matching comments notify and unrelated comments do not.
- [ ] 1.4 Add tests for live-only behavior: startup backlog is skipped and duplicate notifications are not emitted in one process.
- [ ] 1.5 Add tests that polling errors are logged to stderr without writing diagnostics to stdout.

## 2. Channel Bridge Implementation

- [ ] 2.1 Add a small channel bridge class that tracks the configured channel agent identity and initial cursor.
- [ ] 2.2 Implement comment polling that reads comments created after startup and filters by metadata target.
- [ ] 2.3 Implement notification formatting for `notifications/claude/channel`.
- [ ] 2.4 Add a repo-local executable such as `bin/agent-relay-channel` that boots Rails, starts the poll loop, and runs the stdio MCP transport.
- [ ] 2.5 Add tagged stderr logging and retry backoff for polling failures.

## 3. Documentation And Verification

- [ ] 3.1 Document the Claude Code MCP server config for the channel executable.
- [ ] 3.2 Document the `--dangerously-load-development-channels server:<name>` launch flag and the live-session-only behavior.
- [ ] 3.3 Document the comment metadata convention for targeting channel notifications.
- [ ] 3.4 Run the Rails test suite.
- [ ] 3.5 Perform a manual or script-level smoke check that the channel executable emits a valid notification for a matching comment.
