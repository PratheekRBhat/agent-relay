# frozen_string_literal: true

require "test_helper"

class WorkItemsTest < ActionDispatch::IntegrationTest
  test "crud lifecycle" do
    assert_difference("WorkItem.count", 1) do
      assert_difference("WorkItemEvent.count", 1) do
        post work_items_path, params: {
          work_item: {
            title: "Add health score",
            description: "Expose health score on organisation detail.",
            requester_service: "clientdeck",
            owner_service: "nirikshana",
            priority: 2,
            payload: { endpoint: "/api/v1/organisations/:id" },
          },
        }, as: :json
      end
    end

    assert_response :created
    created = response.parsed_body
    assert_equal "pending", created["status"]
    assert_equal "requirement", created["item_type"]
    assert_equal({ "endpoint" => "/api/v1/organisations/:id" }, created["payload"])
    assert_equal "created", WorkItemEvent.last.event_type
    assert_equal "clientdeck", WorkItemEvent.last.actor_service

    get work_item_path(created["id"])
    assert_response :success
    assert_equal created["id"], response.parsed_body["id"]

    assert_difference("WorkItemEvent.count", 1) do
      patch work_item_path(created["id"]), params: {
        actor_service: "nirikshana",
        work_item: {
          status: "resolved",
          resolution: { note: "Served from existing account_overview data." },
        },
      }, as: :json
    end

    assert_response :success
    assert_equal "resolved", response.parsed_body["status"]
    assert_equal({ "note" => "Served from existing account_overview data." }, response.parsed_body["resolution"])
    assert_equal "updated", WorkItemEvent.last.event_type
    assert_equal "nirikshana", WorkItemEvent.last.actor_service
    assert_equal ["pending", "resolved"], WorkItemEvent.last.payload.dig("changes", "status")

    assert_difference("WorkItemEvent.count", 1) do
      post claim_work_item_path(created["id"]), params: {
        owner_service: "data-forge",
        actor_service: "nirikshana",
      }
    end

    assert_response :success
    assert_equal "data-forge", response.parsed_body["owner_service"]
    assert_equal "in_progress", response.parsed_body["status"]
    assert_equal "nirikshana", WorkItemEvent.last.actor_service

    get work_items_path
    assert_response :success
    assert_includes response.parsed_body.map { |item| item["id"] }, created["id"]

    assert_difference("WorkItem.count", -1) do
      delete work_item_path(created["id"])
    end

    assert_response :no_content
  end

  test "rejects invalid json fields" do
    post work_items_path, params: {
      work_item: {
        title: "Bad item",
        description: "Payload should be an object.",
        requester_service: "clientdeck",
        owner_service: "nirikshana",
        payload: "not an object",
      },
    }, as: :json

    assert_response :unprocessable_entity
    assert_equal ["must be an object"], response.parsed_body.dig("errors", "payload")
  end

  test "returns json not found" do
    get work_item_path(SecureRandom.uuid)

    assert_response :not_found
    assert_equal "not_found", response.parsed_body["error"]
  end

  test "filters index" do
    parent = WorkItem.create!(
      title: "Parent",
      description: "Parent request.",
      requester_service: "clientdeck",
      owner_service: "nirikshana",
    )
    match = WorkItem.create!(
      title: "Matching child",
      description: "Matching request.",
      requester_service: "clientdeck",
      owner_service: "data-forge",
      status: "pending",
      priority: 1,
      item_type: "dependency",
      parent: parent,
    )
    WorkItem.create!(
      title: "Wrong owner",
      description: "Should not match.",
      requester_service: "clientdeck",
      owner_service: "nirikshana",
      status: "pending",
      priority: 1,
      item_type: "dependency",
      parent: parent,
    )

    get work_items_path, params: {
      owner_service: "data-forge",
      status: "pending",
      priority: 1,
      item_type: "dependency",
      parent_id: parent.id,
    }

    assert_response :success
    assert_equal [match.id], response.parsed_body.map { |item| item["id"] }
  end
end
