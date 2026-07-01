# frozen_string_literal: true

module AgentRelay
  module Mcp
    class ListEventsTool < MCP::Tool
      extend Responses

      tool_name "list_events"
      title "List Events"
      description "Use to read audit history for a work item. Returns events oldest first. Events are created by work item actions and are not writable through MCP."
      input_schema(
        properties: {
          work_item_id: { type: "string", description: "Work item whose audit events should be returned." },
        },
        required: ["work_item_id"],
      )
      annotations(destructive_hint: false, idempotent_hint: true, open_world_hint: false, read_only_hint: true)

      def self.call(work_item_id:, server_context:)
        events = WorkItem.find(work_item_id).events.order(created_at: :asc, id: :asc)
        json_response(events.map { |event| event_json(event) })
      rescue ActiveRecord::RecordNotFound => e
        record_not_found_response(e)
      end
    end
  end
end
