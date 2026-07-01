# frozen_string_literal: true

module AgentRelay
  module Mcp
    class CreateWorkItemTool < MCP::Tool
      extend Responses

      tool_name "create_work_item"
      title "Create Work Item"
      description "Use when a service needs another service or agent to do work. Creates a new work item, assigns it to owner_service, records a created event, and returns the created work item."
      input_schema(
        properties: {
          title: { type: "string", description: "Short human-readable summary of the work." },
          description: { type: "string", description: "Clear request details, including expected behavior and context the owner needs." },
          requester_service: { type: "string", description: "Service asking for the work, for example clientdeck." },
          owner_service: { type: "string", description: "Service expected to act on the work item, for example nirikshana or data-forge." },
          actor_service: { type: "string", description: "Service or agent creating the item. Defaults to requester_service." },
          status: { type: "string", description: "Initial status. Defaults to pending." },
          priority: { type: "integer", description: "Lower number means higher priority. Defaults to 3." },
          item_type: { type: "string", description: "Kind of work, such as requirement, dependency, bug, or clarification. Defaults to requirement." },
          parent_id: { type: "string", description: "Optional parent work item id when this is a dependent child request." },
          payload: { type: "object", description: "Structured request data such as endpoint, fields, schema, grain, or acceptance notes." },
          resolution: { type: "object", description: "Usually leave empty on create. Stores structured completion details later." },
        },
        required: ["title", "description", "requester_service", "owner_service"],
      )
      annotations(destructive_hint: false, idempotent_hint: false, open_world_hint: false, read_only_hint: false)

      def self.call(title:, description:, requester_service:, owner_service:, server_context:, actor_service: nil, **attributes)
        work_item = WorkItems::Create.call(
          attributes.merge(
            title: title,
            description: description,
            requester_service: requester_service,
            owner_service: owner_service,
          ),
          actor_service: actor_service,
        )

        json_response(work_item_json(work_item))
      rescue ActiveRecord::RecordInvalid => e
        json_response(errors: e.record.errors.to_hash)
      end
    end
  end
end
