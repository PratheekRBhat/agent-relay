# frozen_string_literal: true

module AgentRelay
  module Mcp
    class HandoffToServicePrompt < WorkflowPrompt
      prompt_name "handoff_to_service"
      title "Handoff To Service"
      description "Guide for handing part of a work item to another service as a tracked dependency."
      arguments [
        prompt_argument(:work_item_id, "Parent work item that needs a cross-service handoff."),
        prompt_argument(:target_service, "Service that should own the dependent work item."),
      ]

      def self.template(args, server_context: nil)
        work_item_id = argument_value(args, :work_item_id)
        target_service = argument_value(args, :target_service)

        prompt_result(
          description: "Create a dependent work item and leave a visible parent handoff note.",
          body: <<~TEXT,
            Read `agent-relay://work-items/#{work_item_id}` before you hand work off.
            Review `agent-relay://work-items/#{work_item_id}/comments` and `agent-relay://work-items/#{work_item_id}/events` so the handoff includes current context.
            Call `create_work_item` to create a dependent child item.
            Set `parent_id` to `#{work_item_id}`.
            Set `requester_service` to the service asking for the dependency.
            Set `owner_service` to `#{target_service}`.
            Put the required context, expected outcome, and any blocking details into a structured `payload`.
            Call `add_comment` on the parent item to explain the dependency and reference the child work item id.
            If the parent cannot move until the dependency is done, call `update_work_item` to move it to `blocked`.
            #{repo_local_reminder}
          TEXT
        )
      end
    end
  end
end
