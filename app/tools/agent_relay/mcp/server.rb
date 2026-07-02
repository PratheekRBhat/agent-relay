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
          instructions: "Use tools for actions, resources for shared board context, and prompts for workflow playbooks.",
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
          prompts: [
            PickNextWorkItemPrompt,
            HandoffToServicePrompt,
            AskForClarificationPrompt,
            ResolveWorkItemPrompt,
            CreateDependencyRequestPrompt,
            SummarizeWorkItemPrompt,
          ],
          resources: ResourceCatalog.resources,
          resource_templates: ResourceCatalog.resource_templates,
        ).tap do |server|
          server.resources_read_handler do |params|
            ResourceCatalog.read(uri: params[:uri])
          end
        end
      end
    end
  end
end
