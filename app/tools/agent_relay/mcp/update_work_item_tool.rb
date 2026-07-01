# frozen_string_literal: true

module AgentRelay
  module Mcp
    class UpdateWorkItemTool < MCP::Tool
      extend Responses

      tool_name "update_work_item"
      title "Update Work Item"
      description "Use after making progress on a work item. Updates only the supplied fields, records an updated event when anything changes, and returns the updated work item."
      input_schema(
        properties: {
          id: { type: "string", description: "Work item id to update." },
          actor_service: { type: "string", description: "Service or agent making the change. Defaults to the current owner_service." },
          title: { type: "string", description: "Replacement title." },
          description: { type: "string", description: "Replacement request details." },
          requester_service: { type: "string", description: "Replacement requesting service." },
          owner_service: { type: "string", description: "Replacement owning service. Use this to hand off work." },
          status: { type: "string", description: "New status, for example pending, in_progress, blocked, or resolved." },
          priority: { type: "integer", description: "New priority. Lower number means higher priority." },
          item_type: { type: "string", description: "Replacement work type." },
          parent_id: { type: "string", description: "Replacement parent work item id." },
          payload: { type: "object", description: "Replacement structured request data." },
          resolution: { type: "object", description: "Structured completion details, usually set when resolving the item." },
        },
        required: ["id"],
      )
      annotations(destructive_hint: true, idempotent_hint: false, open_world_hint: false, read_only_hint: false)

      def self.call(id:, server_context:, actor_service: nil, **attributes)
        work_item = WorkItem.find(id)
        WorkItems::Update.call(work_item, attributes.compact, actor_service: actor_service)
        json_response(work_item_json(work_item))
      rescue ActiveRecord::RecordInvalid => e
        record_invalid_response(e)
      rescue ActiveRecord::RecordNotFound => e
        record_not_found_response(e)
      end
    end
  end
end
