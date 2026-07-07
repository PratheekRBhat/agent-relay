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

    list = call_tool("list_work_items", owner_service: "nirikshana", status: "pending").fetch("work_items")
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

    comments = call_tool("list_comments", work_item_id: work_item_id).fetch("comments")
    assert_equal [comment["id"]], comments.map { |item| item["id"] }

    events = call_tool("list_events", work_item_id: work_item_id).fetch("events")
    assert_equal ["created", "updated", "updated"], events.map { |event| event["event_type"] }
  end

  test "lists expected tools" do
    tools = call_mcp("tools/list").fetch("tools")
    names = tools.map { |tool| tool["name"] }

    assert_includes names, "create_work_item"
    assert_includes names, "list_work_items"
    assert_includes names, "claim_work_item"
    assert_includes names, "update_work_item"
    assert_includes names, "add_comment"
    assert_includes names, "list_comments"
    assert_includes names, "list_events"

    create_tool = tools.find { |tool| tool["name"] == "create_work_item" }
    assert_includes create_tool["description"], "Use when a service needs another service"
    assert_equal "Service expected to act on the work item, for example nirikshana or data-forge.",
      create_tool.dig("inputSchema", "properties", "owner_service", "description")
  end

  test "lists expected resources and resource templates" do
    resources = call_mcp("resources/list").fetch("resources")
    resource_templates = call_mcp("resources/templates/list").fetch("resourceTemplates")

    assert_includes resources.map { |resource| resource["uri"] }, "agent-relay://work-items/pending"
    assert_includes resources.map { |resource| resource["uri"] }, "agent-relay://work-items/blocked"
    assert_includes resources.map { |resource| resource["uri"] }, "agent-relay://status-conventions"

    assert_includes resource_templates.map { |template| template["uriTemplate"] }, "agent-relay://work-items/pending/{service}"
    assert_includes resource_templates.map { |template| template["uriTemplate"] }, "agent-relay://work-items/{id}"
    assert_includes resource_templates.map { |template| template["uriTemplate"] }, "agent-relay://work-items/{id}/comments"
    assert_includes resource_templates.map { |template| template["uriTemplate"] }, "agent-relay://work-items/{id}/events"

    pending_resource = resources.find { |resource| resource["uri"] == "agent-relay://work-items/pending" }
    assert_equal "application/json", pending_resource["mimeType"]
  end

  test "reads expected resources" do
    older_pending = create_work_item_record(
      title: "Older pending",
      owner_service: "nirikshana",
      created_at: Time.zone.parse("2026-07-01 10:00:00 UTC"),
    )
    other_pending = create_work_item_record(
      title: "Other pending",
      owner_service: "clientdeck",
      created_at: Time.zone.parse("2026-07-01 11:00:00 UTC"),
    )
    newer_pending = create_work_item_record(
      title: "Newer pending",
      owner_service: "nirikshana",
      created_at: Time.zone.parse("2026-07-01 12:00:00 UTC"),
    )
    blocked_item = create_work_item_record(
      title: "Blocked item",
      owner_service: "data-forge",
      status: WorkItem::STATUS_BLOCKED,
      created_at: Time.zone.parse("2026-07-01 13:00:00 UTC"),
    )

    first_comment = newer_pending.comments.create!(
      actor_service: "clientdeck",
      body: "Need the API shape.",
      metadata: { kind: "clarification" },
      created_at: Time.zone.parse("2026-07-01 12:05:00 UTC"),
      updated_at: Time.zone.parse("2026-07-01 12:05:00 UTC"),
    )
    second_comment = newer_pending.comments.create!(
      actor_service: "nirikshana",
      body: "Added the expected fields.",
      metadata: {},
      created_at: Time.zone.parse("2026-07-01 12:06:00 UTC"),
      updated_at: Time.zone.parse("2026-07-01 12:06:00 UTC"),
    )
    first_event = newer_pending.events.create!(
      actor_service: "clientdeck",
      event_type: "created",
      payload: {},
      created_at: Time.zone.parse("2026-07-01 12:01:00 UTC"),
    )
    second_event = newer_pending.events.create!(
      actor_service: "nirikshana",
      event_type: "updated",
      payload: { changes: { status: ["pending", "in_progress"] } },
      created_at: Time.zone.parse("2026-07-01 12:02:00 UTC"),
    )

    pending_items = read_resource_json("agent-relay://work-items/pending")
    service_items = read_resource_json("agent-relay://work-items/pending/nirikshana")
    blocked_items = read_resource_json("agent-relay://work-items/blocked")
    work_item = read_resource_json("agent-relay://work-items/#{newer_pending.id}")
    comments = read_resource_json("agent-relay://work-items/#{newer_pending.id}/comments")
    events = read_resource_json("agent-relay://work-items/#{newer_pending.id}/events")
    status_conventions = read_resource_json("agent-relay://status-conventions")

    assert_equal [newer_pending.id, other_pending.id, older_pending.id], pending_items.map { |item| item["id"] }
    assert_equal [newer_pending.id, older_pending.id], service_items.map { |item| item["id"] }
    assert_equal [blocked_item.id], blocked_items.map { |item| item["id"] }
    assert_equal newer_pending.id, work_item["id"]
    assert_equal [first_comment.id, second_comment.id], comments.map { |comment| comment["id"] }
    assert_equal [first_event.id, second_event.id], events.map { |event| event["id"] }
    assert_equal WorkItem::STATUSES, status_conventions.fetch("statuses").map { |status| status["name"] }
  end

  test "returns resource not found errors for unknown uris and missing work items" do
    unknown_uri = "agent-relay://does-not-exist"
    unknown_error = call_mcp_error("resources/read", uri: unknown_uri)

    assert_equal(-32602, unknown_error.fetch("code"))
    assert_equal("Resource not found: #{unknown_uri}", unknown_error.fetch("message"))
    assert_equal({ "uri" => unknown_uri }, unknown_error.fetch("data"))

    missing_uri = "agent-relay://work-items/#{SecureRandom.uuid}"
    missing_error = call_mcp_error("resources/read", uri: missing_uri)

    assert_equal(-32602, missing_error.fetch("code"))
    assert_equal("Resource not found: #{missing_uri}", missing_error.fetch("message"))
    assert_equal({ "uri" => missing_uri }, missing_error.fetch("data"))

    malformed_uri = "agent-relay://work-items/not-a-uuid"
    malformed_error = call_mcp_error("resources/read", uri: malformed_uri)

    assert_equal(-32602, malformed_error.fetch("code"))
    assert_equal("Resource not found: #{malformed_uri}", malformed_error.fetch("message"))
    assert_equal({ "uri" => malformed_uri }, malformed_error.fetch("data"))
  end

  test "lists expected prompts" do
    prompts = call_mcp("prompts/list").fetch("prompts")
    prompt_names = prompts.map { |prompt| prompt["name"] }

    assert_includes prompt_names, "pick_next_work_item"
    assert_includes prompt_names, "handoff_to_service"
    assert_includes prompt_names, "ask_for_clarification"
    assert_includes prompt_names, "resolve_work_item"
    assert_includes prompt_names, "create_dependency_request"
    assert_includes prompt_names, "summarize_work_item"

    pick_next = prompts.find { |prompt| prompt["name"] == "pick_next_work_item" }
    handoff = prompts.find { |prompt| prompt["name"] == "handoff_to_service" }

    assert_includes pick_next["description"], "best actionable item"
    assert_includes handoff["description"], "tracked child work item"
    assert_nil pick_next["arguments"]
    assert_equal ["work_item_id", "target_service"], handoff.fetch("arguments").map { |argument| argument["name"] }
  end

  test "returns expected workflow prompts" do
    pick_next_prompt = call_mcp("prompts/get", name: "pick_next_work_item")
    handoff_prompt = call_mcp(
      "prompts/get",
      name: "handoff_to_service",
      arguments: { work_item_id: "work-123", target_service: "data-forge" },
    )
    resolve_prompt = call_mcp(
      "prompts/get",
      name: "resolve_work_item",
      arguments: { work_item_id: "work-123" },
    )
    clarification_prompt = call_mcp(
      "prompts/get",
      name: "ask_for_clarification",
      arguments: { work_item_id: "work-123" },
    )
    dependency_prompt = call_mcp(
      "prompts/get",
      name: "create_dependency_request",
      arguments: { work_item_id: "work-123", owner_service: "data-forge" },
    )
    summary_prompt = call_mcp(
      "prompts/get",
      name: "summarize_work_item",
      arguments: { work_item_id: "work-123" },
    )

    pick_next_text = prompt_text(pick_next_prompt)
    handoff_text = prompt_text(handoff_prompt)
    resolve_text = prompt_text(resolve_prompt)
    clarification_text = prompt_text(clarification_prompt)
    dependency_text = prompt_text(dependency_prompt)
    summary_text = prompt_text(summary_prompt)

    assert_includes pick_next_text, "agent-relay://work-items/pending"
    assert_includes pick_next_text, "lower `priority` numbers first"
    assert_includes pick_next_text, "claim_work_item"
    assert_includes pick_next_text, "Done when one actionable item is claimed"
    assert_includes pick_next_text, "repo-local skills"
    assert_includes pick_next_text, "ask for a decision instead of improvising"

    assert_includes handoff_text, "create_work_item"
    assert_includes handoff_text, "parent_id"
    assert_includes handoff_text, "parent work item's `owner_service`"
    assert_includes handoff_text, "owner_service` to `data-forge"
    assert_includes handoff_text, "required_outcome"
    assert_includes handoff_text, "add_comment"
    assert_includes handoff_text, "repo-local skills"

    assert_includes clarification_text, "If the question is helpful but not blocking, leave the current status unchanged."
    assert_includes clarification_text, "Escalate instead of guessing"
    assert_includes clarification_text, "Done when the clarification comment names the missing decision"

    assert_includes dependency_text, "item_type: dependency"
    assert_includes dependency_text, "acceptance_criteria"
    assert_includes dependency_text, "actual blocking state"

    assert_includes resolve_text, "update_work_item"
    assert_includes resolve_text, "status: resolved"
    assert_includes resolve_text, "resolution"
    assert_includes resolve_text, "validation"
    assert_includes resolve_text, "add_comment"

    assert_includes summary_text, "Current state"
    assert_includes summary_text, "Validation or evidence"
    assert_includes summary_text, "who should act next"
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

  def call_mcp(method, params = nil)
    call_mcp_response(method, params).fetch("result")
  end

  def call_mcp_error(method, params = nil)
    call_mcp_response(method, params).fetch("error")
  end

  def call_tool(name, arguments = {})
    call_tool_result(name, arguments).fetch("structuredContent")
  end

  def call_tool_result(name, arguments = {})
    call_mcp("tools/call", name: name, arguments: arguments)
  end

  def read_resource_json(uri)
    result = call_mcp("resources/read", uri: uri)
    JSON.parse(result.fetch("contents").first.fetch("text"))
  end

  def prompt_text(result)
    result.fetch("messages").first.dig("content", "text")
  end

  def call_mcp_response(method, params = nil)
    request = {
      jsonrpc: "2.0",
      id: SecureRandom.uuid,
      method: method,
    }
    request[:params] = params if params.present?

    post "/mcp", params: request.to_json, headers: mcp_headers

    assert_response :success
    response.parsed_body
  end

  def create_work_item_record(title:, owner_service:, created_at:, status: WorkItem::STATUS_PENDING)
    WorkItem.create!(
      title: title,
      description: "Integration test work item.",
      requester_service: "clientdeck",
      owner_service: owner_service,
      status: status,
      priority: 2,
      item_type: "requirement",
      payload: {},
      resolution: {},
      created_at: created_at,
      updated_at: created_at,
    )
  end

  def mcp_headers
    {
      "CONTENT_TYPE" => "application/json",
      "ACCEPT" => "application/json",
    }
  end
end
