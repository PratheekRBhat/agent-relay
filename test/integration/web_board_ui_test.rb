# frozen_string_literal: true

require "test_helper"

class WebBoardUiTest < ActionDispatch::IntegrationTest
  test "serves the board at the root route" do
    get root_path

    assert_response :success
    assert_equal "text/html", response.media_type
    assert_includes response.body, "Agent Relay Board"
    assert_includes response.body, "pending"
    assert_includes response.body, "in_progress"
    assert_includes response.body, "blocked"
    assert_includes response.body, "resolved"
    assert_includes response.body, "/work_items"
  end

  test "supports json flows used by the board" do
    post work_items_path, params: {
      work_item: {
        title: "Add board metrics",
        description: "Expose queue health in the local board.",
        requester_service: "clientdeck",
        owner_service: "nirikshana",
        priority: 2,
        item_type: "requirement",
        payload: { metric: "queue_health" },
      },
    }, as: :json

    assert_response :created
    work_item_id = response.parsed_body.fetch("id")

    get work_items_path
    assert_response :success
    listed = response.parsed_body.find { |item| item.fetch("id") == work_item_id }
    assert_equal "Add board metrics", listed.fetch("title")
    assert_equal "clientdeck", listed.fetch("requester_service")
    assert_equal "nirikshana", listed.fetch("owner_service")
    assert_equal 2, listed.fetch("priority")
    assert_equal "requirement", listed.fetch("item_type")
    assert listed.fetch("updated_at").present?

    get work_item_path(work_item_id)
    assert_response :success
    detail = response.parsed_body
    assert_equal "Expose queue health in the local board.", detail.fetch("description")
    assert_equal "pending", detail.fetch("status")
    assert_equal({ "metric" => "queue_health" }, detail.fetch("payload"))
    assert_equal({}, detail.fetch("resolution"))

    post work_item_comments_path(work_item_id), params: {
      comment: {
        actor_service: "web-ui",
        body: "First clarification.",
      },
    }, as: :json
    assert_response :created

    post work_item_comments_path(work_item_id), params: {
      comment: {
        actor_service: "web-ui",
        body: "Second clarification.",
      },
    }, as: :json
    assert_response :created

    get work_item_comments_path(work_item_id)
    assert_response :success
    assert_equal ["First clarification.", "Second clarification."], response.parsed_body.map { |comment| comment.fetch("body") }

    post claim_work_item_path(work_item_id), params: {
      owner_service: "data-forge",
      actor_service: "web-ui",
    }, as: :json
    assert_response :success
    assert_equal "data-forge", response.parsed_body.fetch("owner_service")
    assert_equal "in_progress", response.parsed_body.fetch("status")

    patch work_item_path(work_item_id), params: {
      actor_service: "web-ui",
      work_item: {
        status: "blocked",
      },
    }, as: :json
    assert_response :success
    assert_equal "blocked", response.parsed_body.fetch("status")

    patch work_item_path(work_item_id), params: {
      actor_service: "web-ui",
      work_item: {
        status: "resolved",
      },
    }, as: :json
    assert_response :success
    assert_equal "resolved", response.parsed_body.fetch("status")

    get work_item_events_path(work_item_id)
    assert_response :success
    assert_equal ["created", "updated", "updated", "updated"], response.parsed_body.map { |event| event.fetch("event_type") }
  end
end
