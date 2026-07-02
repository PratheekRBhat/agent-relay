# frozen_string_literal: true

require "test_helper"

class McpToolsTest < ActionDispatch::IntegrationTest
  test "work item and comment tools" do
    create = call_tool(
      "create_work_item",
      title: "Add health score",
      description: "Expose health score on organisation detail.",
      requester_service: "clientdeck",
      owner_service: "nirikshana",
      priority: 2,
      payload: { endpoint: "/api/v1/organisations/:id" },
    )

    work_item_id = create["id"]
    assert_equal "pending", create["status"]
    assert_equal "clientdeck", WorkItemEvent.last.actor_service

    list = call_tool("list_work_items", owner_service: "nirikshana", status: "pending")
    assert_includes list.map { |item| item["id"] }, work_item_id

    claim = call_tool("claim_work_item", id: work_item_id, owner_service: "nirikshana")
    assert_equal "in_progress", claim["status"]

    update = call_tool(
      "update_work_item",
      id: work_item_id,
      actor_service: "nirikshana",
      status: "resolved",
      resolution: { note: "Existing data covers it." },
    )

    assert_equal "resolved", update["status"]
    assert_equal "nirikshana", WorkItemEvent.last.actor_service
    assert_equal ["in_progress", "resolved"], WorkItemEvent.last.payload.dig("changes", "status")

    comment = call_tool(
      "add_comment",
      work_item_id: work_item_id,
      actor_service: "clientdeck",
      body: "This is only needed on the detail page.",
      metadata: { kind: "clarification" },
    )

    assert_equal work_item_id, comment["work_item_id"]

    comments = call_tool("list_comments", work_item_id: work_item_id)
    assert_equal [comment["id"]], comments.map { |item| item["id"] }

    events = call_tool("list_events", work_item_id: work_item_id)
    assert_equal ["created", "updated", "updated"], events.map { |event| event["event_type"] }
  end

  test "lists expected tools" do
    post "/mcp", params: {
      jsonrpc: "2.0",
      id: 1,
      method: "tools/list",
    }.to_json, headers: mcp_headers

    assert_response :success
    names = response.parsed_body.dig("result", "tools").map { |tool| tool["name"] }
    assert_includes names, "create_work_item"
    assert_includes names, "list_work_items"
    assert_includes names, "claim_work_item"
    assert_includes names, "update_work_item"
    assert_includes names, "add_comment"
    assert_includes names, "list_comments"
    assert_includes names, "list_events"

    create_tool = response.parsed_body.dig("result", "tools").find { |tool| tool["name"] == "create_work_item" }
    assert_includes create_tool["description"], "Use when a service needs another service"
    assert_equal "Service expected to act on the work item, for example nirikshana or data-forge.",
      create_tool.dig("inputSchema", "properties", "owner_service", "description")
  end

  test "returns mcp tool errors for invalid records" do
    invalid = call_tool_result(
      "create_work_item",
      title: "",
      description: "Missing title should fail validation.",
      requester_service: "clientdeck",
      owner_service: "nirikshana",
    )

    assert_equal true, invalid["isError"]
    assert_equal "validation_failed", invalid.dig("structuredContent", "error")
    assert_equal ["can't be blank"], invalid.dig("structuredContent", "errors", "title")

    missing = call_tool_result("list_events", work_item_id: SecureRandom.uuid)
    assert_equal true, missing["isError"]
    assert_equal "not_found", missing.dig("structuredContent", "error")
  end

  private

  def call_tool(name, arguments = {})
    call_tool_result(name, arguments).fetch("structuredContent")
  end

  def call_tool_result(name, arguments = {})
    post "/mcp", params: {
      jsonrpc: "2.0",
      id: SecureRandom.uuid,
      method: "tools/call",
      params: {
        name: name,
        arguments: arguments,
      },
    }.to_json, headers: mcp_headers

    assert_response :success
    response.parsed_body.fetch("result")
  end

  def mcp_headers
    {
      "CONTENT_TYPE" => "application/json",
      "ACCEPT" => "application/json",
    }
  end
end
