# frozen_string_literal: true

module WorkItems
  class Claim
    def self.call(work_item, owner_service:, actor_service: nil)
      WorkItems::Update.call(
        work_item,
        {
          owner_service: owner_service,
          status: WorkItem::STATUS_IN_PROGRESS,
        },
        actor_service: actor_service.presence || owner_service,
      )
    end
  end
end
