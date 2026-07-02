# frozen_string_literal: true

module AgentRelay
  module Mcp
    class ClaimWorkItemTool < MCP::Tool
      extend Responses

      tool_name "claim_work_item"
      title "Claim Work Item"
      description "Use when an agent starts working on an item. Sets owner_service, moves status to in_progress, records an updated event, and returns the work item."
      input_schema(
        properties: {
          id: { type: "string", description: "Work item id to claim." },
          owner_service: { type: "string", description: "Service taking ownership of the item." },
          actor_service: { type: "string", description: "Service or agent performing the claim. Defaults to owner_service." },
        },
        required: ["id", "owner_service"],
      )
      annotations(destructive_hint: true, idempotent_hint: false, open_world_hint: false, read_only_hint: false)

      def self.call(id:, owner_service:, server_context:, actor_service: nil)
        work_item = WorkItem.find(id)
        WorkItems::Claim.call(work_item, owner_service: owner_service, actor_service: actor_service)
        json_response(work_item_json(work_item))
      rescue ActiveRecord::RecordInvalid => e
        record_invalid_response(e)
      rescue ActiveRecord::RecordNotFound => e
        record_not_found_response(e)
      end
    end
  end
end
