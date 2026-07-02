# frozen_string_literal: true

module AgentRelay
  module Mcp
    class Server
      def self.transport
        @transport ||= MCP::Server::Transports::StreamableHTTPTransport.new(
          server,
          stateless: true,
          enable_json_response: true,
        )
      end

      def self.server
        @server ||= MCP::Server.new(
          name: "agent-relay",
          title: "Agent Relay",
          version: "0.1.0",
        instructions: "Use these tools to coordinate local cross-service agent work items.",
        tools: [
          PingTool,
          CreateWorkItemTool,
          ListWorkItemsTool,
          ClaimWorkItemTool,
          UpdateWorkItemTool,
          AddCommentTool,
          ListCommentsTool,
          ListEventsTool,
        ],
      )
    end
  end
end
end
