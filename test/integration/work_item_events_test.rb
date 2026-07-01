# frozen_string_literal: true

require "test_helper"

class WorkItemEventsTest < ActionDispatch::IntegrationTest
  test "reads work item events" do
    post work_items_path, params: {
      work_item: {
        title: "Add health score",
        description: "Expose health score on organisation detail.",
        requester_service: "clientdeck",
        owner_service: "nirikshana",
      },
    }, as: :json
    work_item_id = response.parsed_body["id"]

    patch work_item_path(work_item_id), params: {
      actor_service: "nirikshana",
      work_item: {
        status: "resolved",
      },
    }, as: :json

    get work_item_events_path(work_item_id)
    assert_response :success

    events = response.parsed_body
    assert_equal ["created", "updated"], events.map { |event| event["event_type"] }
    assert_equal ["clientdeck", "nirikshana"], events.map { |event| event["actor_service"] }
    assert_equal ["pending", "resolved"], events.last.dig("payload", "changes", "status")

    get work_item_event_path(events.first["id"])
    assert_response :success
    assert_equal "created", response.parsed_body["event_type"]
  end
end
