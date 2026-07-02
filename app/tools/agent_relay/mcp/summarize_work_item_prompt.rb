# frozen_string_literal: true

module AgentRelay
  module Mcp
    class SummarizeWorkItemPrompt < WorkflowPrompt
      prompt_name "summarize_work_item"
      title "Summarize Work Item"
      description "Guide for summarizing the current state and history of a work item."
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
            Summarize the current status, the most important completed work, open questions, active dependencies, and the next expected action.
            Use `list_work_items` with `parent_id: #{work_item_id}` if child dependencies may change the summary.
            #{repo_local_reminder}
          TEXT
        )
      end
    end
  end
end
