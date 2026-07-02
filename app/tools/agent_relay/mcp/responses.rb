# frozen_string_literal: true

module AgentRelay
  module Mcp
    module Responses
      JSON_MIME_TYPE = "application/json"

      def json_response(value)
        MCP::Tool::Response.new(
          [{ type: "text", text: value.to_json }],
          structured_content: value,
        )
      end

      def json_resource_contents(uri, value)
        MCP::Resource::TextContents.new(
          uri: uri,
          mime_type: JSON_MIME_TYPE,
          text: value.to_json,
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

      def ordered_work_items(scope)
        scope.order(created_at: :desc, id: :desc)
      end

      def comment_json(comment)
        comment.as_json
      end

      def ordered_comments(work_item)
        work_item.comments.order(created_at: :asc, id: :asc)
      end

      def event_json(event)
        event.as_json
      end

      def ordered_events(work_item)
        work_item.events.order(created_at: :asc, id: :asc)
      end

      def status_conventions_json
        {
          statuses: [
            { name: WorkItem::STATUS_PENDING, meaning: "No service has started the work yet." },
            { name: WorkItem::STATUS_IN_PROGRESS, meaning: "A service is actively working on the item." },
            { name: WorkItem::STATUS_BLOCKED, meaning: "The work cannot move until another dependency or clarification lands." },
            { name: WorkItem::STATUS_RESOLVED, meaning: "The requested work is complete and the outcome is recorded." },
          ],
          priority_convention: {
            lower_number_means_higher_priority: true,
          },
          workflow_note: "Follow repo-local skills, docs, and validation commands for service-specific implementation rules.",
        }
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
