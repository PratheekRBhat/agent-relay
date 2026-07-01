# frozen_string_literal: true

class WorkItemComment < ApplicationRecord
  belongs_to :work_item

  validates :actor_service, :body, presence: true
  validate :metadata_is_object

  private

  def metadata_is_object
    errors.add(:metadata, "must be an object") unless metadata.is_a?(Hash)
  end
end
