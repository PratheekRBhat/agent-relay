# frozen_string_literal: true

module AgentRelay
  module Mcp
    class ListWorkItemsTool < MCP::Tool
      extend Responses

      FILTERS = [:owner_service, :requester_service, :status, :priority, :item_type, :parent_id].freeze

      tool_name "list_work_items"
      title "List Work Items"
      description "Use to find work items to pick up or inspect. Returns { work_items: [...] } newest first. Filters are exact matches and can be combined."
      input_schema(
        properties: {
          owner_service: { type: "string", description: "Only return items assigned to this service." },
          requester_service: { type: "string", description: "Only return items requested by this service." },
          status: { type: "string", description: "Only return items with this status, for example pending or resolved." },
          priority: { type: "integer", description: "Only return items with this exact priority." },
          item_type: { type: "string", description: "Only return items of this type, for example requirement or dependency." },
          parent_id: { type: "string", description: "Only return child items of this parent work item." },
        },
      )
      annotations(destructive_hint: false, idempotent_hint: true, open_world_hint: false, read_only_hint: true)

      def self.call(server_context:, **filters)
        scope = ordered_work_items(WorkItem.where(filters.slice(*FILTERS).compact_blank))
        json_response(work_items: scope.map { |work_item| work_item_json(work_item) })
      end
    end
  end
end
