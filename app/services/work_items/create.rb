# frozen_string_literal: true

module WorkItems
  class Create
    def self.call(attributes, actor_service: nil)
      new(attributes, actor_service: actor_service).call
    end

    def initialize(attributes, actor_service: nil)
      @attributes = attributes
      @actor_service = actor_service
    end

    def call
      WorkItem.transaction do
        work_item = WorkItem.create!(@attributes)
        work_item.events.create!(
          actor_service: @actor_service.presence || work_item.requester_service,
          event_type: "created",
          payload: {},
        )
        work_item
      end
    end
  end
end
