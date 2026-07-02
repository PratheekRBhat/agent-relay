# frozen_string_literal: true

module AgentRelay
  module Mcp
    class SummarizeWorkItemPrompt < WorkflowPrompt
      prompt_name "summarize_work_item"
      title "Summarize Work Item"
      description "Summarize a work item's state, history, blockers, dependencies, and next action."
      arguments [
        prompt_argument(:work_item_id, "Work item to summarize."),
      ]

      def self.template(args, server_context: nil)
        work_item_id = argument_value(args, :work_item_id)

        prompt_result(
          description: "Read the work item, comments, and events before summarizing status, history, and next steps.",
          body: <<~TEXT,
            Read `agent-relay://work-items/#{work_item_id}` for the current state.
            Read `agent-relay://work-items/#{work_item_id}/comments` for discussion and clarification history.
            Read `agent-relay://work-items/#{work_item_id}/events` for the action timeline.
            Use `list_work_items` with `parent_id: #{work_item_id}` if child dependencies may change the summary.
            Format the summary with these sections: `Current state`, `Important history`, `Open questions`, `Dependencies`, `Validation or evidence`, and `Next action`.
            Name the requester service, owner service, status, priority, and any child work item ids when available.
            Done when a reader can understand what happened, what is blocked, and exactly who should act next without re-reading every event.
            #{repo_local_reminder}
          TEXT
        )
      end
    end
  end
end
