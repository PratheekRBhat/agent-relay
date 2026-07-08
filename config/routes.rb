require Rails.root.join("app/tools/agent_relay/mcp/responses")
require Rails.root.join("app/tools/agent_relay/mcp/ping_tool")
require Rails.root.join("app/tools/agent_relay/mcp/create_work_item_tool")
require Rails.root.join("app/tools/agent_relay/mcp/list_work_items_tool")
require Rails.root.join("app/tools/agent_relay/mcp/claim_work_item_tool")
require Rails.root.join("app/tools/agent_relay/mcp/update_work_item_tool")
require Rails.root.join("app/tools/agent_relay/mcp/add_comment_tool")
require Rails.root.join("app/tools/agent_relay/mcp/list_comments_tool")
require Rails.root.join("app/tools/agent_relay/mcp/list_events_tool")
require Rails.root.join("app/tools/agent_relay/mcp/server")

Rails.application.routes.draw do
  root "board#index"

  mount AgentRelay::Mcp::Server.transport => "/mcp"
  resources :work_items do
    post :claim, on: :member
    resources :comments, controller: "work_item_comments", only: [:index, :create]
    resources :events, controller: "work_item_events", only: [:index]
  end
  resources :work_item_comments, only: [:show, :update, :destroy]
  resources :work_item_events, only: [:show]

  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Defines the root path route ("/")
  # root "posts#index"
end
