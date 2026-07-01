# frozen_string_literal: true

module AgentRelay
  module Mcp
    class AddCommentTool < MCP::Tool
      extend Responses

      tool_name "add_comment"
      title "Add Comment"
      description "Use to ask a clarification question, provide an answer, or leave implementation context on a work item. Returns the created comment."
      input_schema(
        properties: {
          work_item_id: { type: "string", description: "Work item the comment belongs to." },
          actor_service: { type: "string", description: "Service or agent writing the comment." },
          body: { type: "string", description: "Comment text. Put the actual question, answer, or context here." },
          metadata: { type: "object", description: "Optional structured metadata, such as kind: question or answers_comment_id." },
        },
        required: ["work_item_id", "actor_service", "body"],
      )
      annotations(destructive_hint: false, idempotent_hint: false, open_world_hint: false, read_only_hint: false)

      def self.call(work_item_id:, actor_service:, body:, server_context:, metadata: {})
        comment = WorkItem.find(work_item_id).comments.create!(
          actor_service: actor_service,
          body: body,
          metadata: metadata,
        )

        json_response(comment_json(comment))
      rescue ActiveRecord::RecordInvalid => e
        record_invalid_response(e)
      rescue ActiveRecord::RecordNotFound => e
        record_not_found_response(e)
      end
    end
  end
end
