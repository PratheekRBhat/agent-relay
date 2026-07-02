# frozen_string_literal: true

module AgentRelay
  module Mcp
    class CreateDependencyRequestPrompt < WorkflowPrompt
      prompt_name "create_dependency_request"
      title "Create Dependency Request"
      description "Create a clear child dependency request with enough context for another service to act."
      arguments [
        prompt_argument(:work_item_id, "Parent work item that is blocked on another service."),
        prompt_argument(:owner_service, "Service that should own the dependency request."),
      ]

      def self.template(args, server_context: nil)
        work_item_id = argument_value(args, :work_item_id)
        owner_service = argument_value(args, :owner_service)

        prompt_result(
          description: "Create a dependency child item with enough structure for another service to act on it.",
          body: <<~TEXT,
            Read `agent-relay://work-items/#{work_item_id}` so the dependency request matches the parent request.
            Use `list_work_items` with `parent_id: #{work_item_id}` if you need to confirm whether a child dependency already exists.
            Call `create_work_item` with `parent_id: #{work_item_id}`.
            Set `owner_service` to `#{owner_service}`.
            Set `requester_service` to the parent work item's `owner_service` unless the parent context clearly names a different requesting service.
            Use `item_type: dependency` unless the parent context points to a more specific type.
            Use a structured `payload` with keys like `required_outcome`, `context`, `blocking_reason`, `acceptance_criteria`, and any API or data contract details.
            Call `add_comment` on the parent item to explain why the dependency was created and what is now waiting on it.
            If the parent item cannot continue until the dependency is complete, call `update_work_item` to move it to `blocked`.
            Done when the dependency child item exists, the parent records why it exists, and the parent status matches the actual blocking state.
            #{repo_local_reminder}
          TEXT
        )
      end
    end
  end
end
