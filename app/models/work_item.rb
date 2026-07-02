# frozen_string_literal: true

class WorkItem < ApplicationRecord
  STATUS_PENDING = "pending"
  STATUS_IN_PROGRESS = "in_progress"
  STATUS_BLOCKED = "blocked"
  STATUS_RESOLVED = "resolved"
  STATUSES = [STATUS_PENDING, STATUS_IN_PROGRESS, STATUS_BLOCKED, STATUS_RESOLVED].freeze

  belongs_to :parent, class_name: "WorkItem", optional: true
  has_many :children, class_name: "WorkItem", foreign_key: :parent_id, dependent: :nullify, inverse_of: :parent
  has_many :events, class_name: "WorkItemEvent", dependent: :delete_all
  has_many :comments, class_name: "WorkItemComment", dependent: :delete_all

  validates :title, :description, :requester_service, :owner_service, :status, :priority, :item_type, presence: true
  validates :priority, numericality: { only_integer: true }
  validate :payload_is_object
  validate :resolution_is_object

  private

  def payload_is_object
    errors.add(:payload, "must be an object") unless payload.is_a?(Hash)
  end

  def resolution_is_object
    errors.add(:resolution, "must be an object") unless resolution.is_a?(Hash)
  end
end
