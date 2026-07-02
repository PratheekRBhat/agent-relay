# frozen_string_literal: true

module AgentRelay
  module Mcp
    class ResolveWorkItemPrompt < WorkflowPrompt
      prompt_name "resolve_work_item"
      title "Resolve Work Item"
      description "Close a work item only after recording the outcome, validation, and follow-up context."
      arguments [
        prompt_argument(:work_item_id, "Work item that is ready to resolve."),
      ]

      def self.template(args, server_context: nil)
        work_item_id = argument_value(args, :work_item_id)

        prompt_result(
          description: "Record the outcome in resolution data, resolve the item, and leave visible context when useful.",
          body: <<~TEXT,
            Read `agent-relay://work-items/#{work_item_id}` before you close the work so the final update matches the latest state.
            Review `agent-relay://work-items/#{work_item_id}/comments` and `agent-relay://work-items/#{work_item_id}/events` if there is any uncertainty about what was asked or what changed.
            Call `update_work_item` with `id: #{work_item_id}` and `status: resolved`.
            Put completion details into a structured `resolution` payload with keys like `summary`, `changed_files`, `validation`, and `follow_up`.
            Include failed or skipped validation in `resolution.validation` instead of hiding it.
            If a future reader should see extra context without reading the full audit trail, call `add_comment` with the key outcome or follow-up note.
            Done when the work item status is `resolved`, the `resolution` explains what changed and how it was validated, and any useful reader context is visible as a comment.
            #{repo_local_reminder}
          TEXT
        )
      end
    end
  end
end
