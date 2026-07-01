# frozen_string_literal: true

module AgentRelay
  module Mcp
    module Responses
      def json_response(value)
        MCP::Tool::Response.new(
          [{ type: "text", text: value.to_json }],
          structured_content: value,
        )
      end

      def error_response(value)
        MCP::Tool::Response.new(
          [{ type: "text", text: value.to_json }],
          structured_content: value,
          error: true,
        )
      end

      def work_item_json(work_item)
        work_item.as_json
      end

      def comment_json(comment)
        comment.as_json
      end

      def event_json(event)
        event.as_json
      end

      def record_invalid_response(error)
        error_response(error: "validation_failed", errors: error.record.errors.to_hash)
      end

      def record_not_found_response(error)
        error_response(error: "not_found", message: error.message)
      end
    end
  end
end
