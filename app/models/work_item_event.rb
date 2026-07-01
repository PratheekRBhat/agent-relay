# frozen_string_literal: true

class WorkItemEvent < ApplicationRecord
  belongs_to :work_item

  validates :actor_service, :event_type, presence: true
  validate :payload_is_object

  private

  def payload_is_object
    errors.add(:payload, "must be an object") unless payload.is_a?(Hash)
  end
end
