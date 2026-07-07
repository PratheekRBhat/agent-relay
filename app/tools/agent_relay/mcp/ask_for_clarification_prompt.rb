# frozen_string_literal: true

module AgentRelay
  module Mcp
    class AskForClarificationPrompt < WorkflowPrompt
      prompt_name "ask_for_clarification"
      title "Ask For Clarification"
      description "Ask a precise question on a work item and block it only when the answer is required to proceed."
      arguments [
        prompt_argument(:work_item_id, "Work item that needs more information."),
      ]

      def self.template(args, server_context: nil)
        work_item_id = argument_value(args, :work_item_id)

        prompt_result(
          description: "Leave a clear clarification request and update status if the work is blocked.",
          body: <<~TEXT,
            Read `agent-relay://work-items/#{work_item_id}` first so the question stays tied to the current request.
            Review `agent-relay://work-items/#{work_item_id}/comments` and `agent-relay://work-items/#{work_item_id}/events` to avoid asking for context that is already recorded.
            Call `add_comment` with the specific question, the decision you need, and any implementation context that will help the responder.
            Use structured `metadata` when it helps label the comment, for example `kind: clarification` or `kind: escalation`.
            Escalate instead of guessing when code behavior, validation output, data shape, or repo conventions contradict the work item plan.
            If the missing answer prevents forward progress, call `update_work_item` to move the item to `blocked`.
            If the question is helpful but not blocking, leave the current status unchanged.
            Once the answer arrives, use the same resources to re-check context before continuing.
            Done when the clarification comment names the missing decision, why it matters, and whether the item is blocked.
            #{repo_local_reminder}
          TEXT
        )
      end
    end
  end
end
