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

      def work_item_json(work_item)
        work_item.as_json
      end

      def comment_json(comment)
        comment.as_json
      end
    end
  end
end
