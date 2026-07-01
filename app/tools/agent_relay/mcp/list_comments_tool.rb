# frozen_string_literal: true

module AgentRelay
  module Mcp
    class ListCommentsTool < MCP::Tool
      extend Responses

      tool_name "list_comments"
      title "List Comments"
      description "Use to read the discussion and clarifications attached to a work item. Returns comments oldest first."
      input_schema(
        properties: {
          work_item_id: { type: "string", description: "Work item whose comments should be returned." },
        },
        required: ["work_item_id"],
      )
      annotations(destructive_hint: false, idempotent_hint: true, open_world_hint: false, read_only_hint: true)

      def self.call(work_item_id:, server_context:)
        comments = WorkItem.find(work_item_id).comments.order(created_at: :asc)
        json_response(comments.map { |comment| comment_json(comment) })
      rescue ActiveRecord::RecordNotFound => e
        record_not_found_response(e)
      end
    end
  end
end
