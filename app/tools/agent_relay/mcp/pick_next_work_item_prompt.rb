# frozen_string_literal: true

module AgentRelay
  module Mcp
    class PickNextWorkItemPrompt < WorkflowPrompt
      prompt_name "pick_next_work_item"
      title "Pick Next Work Item"
      description "Guide for selecting and claiming the next shared work item."

      def self.template(args, server_context: nil)
        prompt_result(
          description: "Inspect pending work, choose a suitable item, and claim it before starting.",
          body: <<~TEXT,
            Read `agent-relay://work-items/pending` for the shared queue.
            Read `agent-relay://work-items/pending/<owner_service>` if you only want one service backlog.
            Use `list_work_items` when you need exact filters beyond the named resources.
            Choose the highest-priority item you can actually advance.
            Read `agent-relay://work-items/<id>/comments` and `agent-relay://work-items/<id>/events` when you need discussion history or audit context.
            Call `claim_work_item` before you begin implementation.
            Use `add_comment` when you need clarification or want to leave coordination notes.
            #{repo_local_reminder}
          TEXT
        )
      end
    end
  end
end
