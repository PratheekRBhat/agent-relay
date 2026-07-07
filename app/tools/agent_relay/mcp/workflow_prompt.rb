# frozen_string_literal: true

module AgentRelay
  module Mcp
    class WorkflowPrompt < MCP::Prompt
      REPO_LOCAL_REMINDER = "Follow repo-local skills, docs, and validation commands for service-specific implementation details. If implementation reality conflicts with the work item plan, stop and use `add_comment` to ask for a decision instead of improvising."

      class << self
        def prompt_result(description:, body:)
          MCP::Prompt::Result.new(
            description: description,
            messages: [
              MCP::Prompt::Message.new(
                role: "user",
                content: MCP::Content::Text.new(body.strip),
              ),
            ],
          )
        end

        def prompt_argument(name, description, required: true)
          MCP::Prompt::Argument.new(
            name: name.to_s,
            description: description,
            required: required,
          )
        end

        def argument_value(args, key)
          args&.[](key.to_sym) || args&.[](key.to_s)
        end

        def repo_local_reminder
          REPO_LOCAL_REMINDER
        end
      end
    end
  end
end
