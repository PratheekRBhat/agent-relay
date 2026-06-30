# frozen_string_literal: true

module AgentRelay
  module Mcp
    class PingTool < MCP::Tool
      title "Ping"
      description "Checks whether the Agent Relay MCP server is available."
      annotations(
        read_only_hint: true,
        destructive_hint: false,
        idempotent_hint: true,
        open_world_hint: false,
      )

      def self.call(server_context:)
        MCP::Tool::Response.new([{ type: "text", text: "agent-relay mcp is alive" }])
      end
    end
  end
end
