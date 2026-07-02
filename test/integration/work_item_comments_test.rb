# frozen_string_literal: true

require "test_helper"

class WorkItemCommentsTest < ActionDispatch::IntegrationTest
  test "crud lifecycle" do
    work_item = WorkItem.create!(
      title: "Add health score",
      description: "Expose health score on organisation detail.",
      requester_service: "clientdeck",
      owner_service: "nirikshana",
    )

    assert_difference("WorkItemComment.count", 1) do
      post work_item_comments_path(work_item), params: {
        comment: {
          actor_service: "nirikshana",
          body: "Should inactive accounts be included?",
          metadata: { kind: "question" },
        },
      }, as: :json
    end

    assert_response :created
    created = response.parsed_body
    assert_equal work_item.id, created["work_item_id"]
    assert_equal "nirikshana", created["actor_service"]
    assert_equal({ "kind" => "question" }, created["metadata"])

    get work_item_comment_path(created["id"])
    assert_response :success
    assert_equal "Should inactive accounts be included?", response.parsed_body["body"]

    patch work_item_comment_path(created["id"]), params: {
      comment: {
        body: "Should archived accounts be included?",
        metadata: { kind: "clarification" },
      },
    }, as: :json

    assert_response :success
    assert_equal "Should archived accounts be included?", response.parsed_body["body"]
    assert_equal({ "kind" => "clarification" }, response.parsed_body["metadata"])

    get work_item_comments_path(work_item)
    assert_response :success
    assert_equal [created["id"]], response.parsed_body.map { |comment| comment["id"] }

    assert_difference("WorkItemComment.count", -1) do
      delete work_item_comment_path(created["id"])
    end

    assert_response :no_content
  end

  test "rejects invalid metadata" do
    work_item = WorkItem.create!(
      title: "Add health score",
      description: "Expose health score on organisation detail.",
      requester_service: "clientdeck",
      owner_service: "nirikshana",
    )

    post work_item_comments_path(work_item), params: {
      comment: {
        actor_service: "clientdeck",
        body: "Use account grain.",
        metadata: "not an object",
      },
    }, as: :json

    assert_response :unprocessable_entity
    assert_equal ["must be an object"], response.parsed_body.dig("errors", "metadata")
  end

  test "returns json not found" do
    get work_item_comment_path(SecureRandom.uuid)

    assert_response :not_found
    assert_equal "not_found", response.parsed_body["error"]
  end
end
