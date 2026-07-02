# frozen_string_literal: true

module AgentRelay
  module Mcp
    class ResourceCatalog
      extend Responses

      PENDING_URI = "agent-relay://work-items/pending"
      BLOCKED_URI = "agent-relay://work-items/blocked"
      STATUS_CONVENTIONS_URI = "agent-relay://status-conventions"

      PENDING_SERVICE_TEMPLATE = "agent-relay://work-items/pending/{service}"
      WORK_ITEM_TEMPLATE = "agent-relay://work-items/{id}"
      WORK_ITEM_COMMENTS_TEMPLATE = "agent-relay://work-items/{id}/comments"
      WORK_ITEM_EVENTS_TEMPLATE = "agent-relay://work-items/{id}/events"

      PENDING_SERVICE_PATTERN = %r{\Aagent-relay://work-items/pending/(?<service>[^/]+)\z}
      WORK_ITEM_COMMENTS_PATTERN = %r{\Aagent-relay://work-items/(?<id>[^/]+)/comments\z}
      WORK_ITEM_EVENTS_PATTERN = %r{\Aagent-relay://work-items/(?<id>[^/]+)/events\z}
      WORK_ITEM_PATTERN = %r{\Aagent-relay://work-items/(?<id>[^/]+)\z}
      UUID_PATTERN = /\A[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}\z/i

      class << self
        def resources
          [
            resource(
              uri: PENDING_URI,
              name: "pending_work_items",
              title: "Pending Work Items",
              description: "Newest pending work items across all services.",
            ),
            resource(
              uri: BLOCKED_URI,
              name: "blocked_work_items",
              title: "Blocked Work Items",
              description: "Newest blocked work items across all services.",
            ),
            resource(
              uri: STATUS_CONVENTIONS_URI,
              name: "status_conventions",
              title: "Status Conventions",
              description: "Shared work item status and priority guidance.",
            ),
          ]
        end

        def resource_templates
          [
            template(
              uri_template: PENDING_SERVICE_TEMPLATE,
              name: "pending_work_items_by_service",
              title: "Pending Work Items By Service",
              description: "Pending work items for one owner service, newest first.",
            ),
            template(
              uri_template: WORK_ITEM_TEMPLATE,
              name: "work_item_context",
              title: "Work Item Context",
              description: "A single work item by id.",
            ),
            template(
              uri_template: WORK_ITEM_COMMENTS_TEMPLATE,
              name: "work_item_comments",
              title: "Work Item Comments",
              description: "Comments for one work item, oldest first.",
            ),
            template(
              uri_template: WORK_ITEM_EVENTS_TEMPLATE,
              name: "work_item_events",
              title: "Work Item Events",
              description: "Events for one work item, oldest first.",
            ),
          ]
        end

        def read(uri:)
          case uri
          when PENDING_URI
            contents(uri, ordered_work_items(WorkItem.where(status: WorkItem::STATUS_PENDING)).map { |item| work_item_json(item) })
          when BLOCKED_URI
            contents(uri, ordered_work_items(WorkItem.where(status: WorkItem::STATUS_BLOCKED)).map { |item| work_item_json(item) })
          when STATUS_CONVENTIONS_URI
            contents(uri, status_conventions_json)
          when PENDING_SERVICE_PATTERN
            service = Regexp.last_match[:service]
            scope = WorkItem.where(status: WorkItem::STATUS_PENDING, owner_service: service)
            contents(uri, ordered_work_items(scope).map { |item| work_item_json(item) })
          when WORK_ITEM_COMMENTS_PATTERN
            work_item = find_work_item(Regexp.last_match[:id], uri)
            contents(uri, ordered_comments(work_item).map { |comment| comment_json(comment) })
          when WORK_ITEM_EVENTS_PATTERN
            work_item = find_work_item(Regexp.last_match[:id], uri)
            contents(uri, ordered_events(work_item).map { |event| event_json(event) })
          when WORK_ITEM_PATTERN
            contents(uri, work_item_json(find_work_item(Regexp.last_match[:id], uri)))
          else
            raise MCP::Server::ResourceNotFoundError.new(uri)
          end
        rescue ActiveRecord::RecordNotFound
          raise MCP::Server::ResourceNotFoundError.new(uri)
        end

        private

        def contents(uri, value)
          [json_resource_contents(uri, value)]
        end

        def find_work_item(id, uri)
          raise MCP::Server::ResourceNotFoundError.new(uri) unless id.match?(UUID_PATTERN)

          WorkItem.find(id)
        end

        def resource(uri:, name:, title:, description:)
          MCP::Resource.new(
            uri: uri,
            name: name,
            title: title,
            description: description,
            mime_type: Responses::JSON_MIME_TYPE,
          )
        end

        def template(uri_template:, name:, title:, description:)
          MCP::ResourceTemplate.new(
            uri_template: uri_template,
            name: name,
            title: title,
            description: description,
            mime_type: Responses::JSON_MIME_TYPE,
          )
        end
      end
    end
  end
end
