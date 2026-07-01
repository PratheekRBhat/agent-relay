# frozen_string_literal: true

module WorkItems
  class Update
    def self.call(work_item, attributes, actor_service: nil)
      new(work_item, attributes, actor_service: actor_service).call
    end

    def initialize(work_item, attributes, actor_service: nil)
      @work_item = work_item
      @attributes = attributes
      @actor_service = actor_service
    end

    def call
      WorkItem.transaction do
        @work_item.assign_attributes(@attributes)
        changes = @work_item.changes.except("updated_at")
        @work_item.save!

        if changes.any?
          @work_item.events.create!(
            actor_service: @actor_service.presence || @work_item.owner_service,
            event_type: "updated",
            payload: { changes: changes },
          )
        end

        @work_item
      end
    end
  end
end
