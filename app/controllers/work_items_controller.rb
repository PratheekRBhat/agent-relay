# frozen_string_literal: true

class WorkItemsController < ApplicationController
  FILTERS = [:owner_service, :requester_service, :status, :priority, :item_type, :parent_id].freeze

  before_action :set_work_item, only: [:show, :update, :destroy, :claim]

  def index
    render json: WorkItem.where(index_filters).order(created_at: :desc)
  end

  def show
    render json: @work_item
  end

  def create
    work_item = WorkItems::Create.call(work_item_params, actor_service: actor_service)
    render json: work_item, status: :created
  rescue ActiveRecord::RecordInvalid => e
    render json: { errors: e.record.errors.to_hash }, status: :unprocessable_entity
  end

  def update
    work_item = WorkItems::Update.call(@work_item, work_item_params, actor_service: actor_service)
    render json: work_item
  rescue ActiveRecord::RecordInvalid => e
    render json: { errors: e.record.errors.to_hash }, status: :unprocessable_entity
  end

  def destroy
    @work_item.destroy!
    head :no_content
  end

  def claim
    work_item = WorkItems::Claim.call(@work_item, owner_service: params.require(:owner_service), actor_service: actor_service)
    render json: work_item
  rescue ActiveRecord::RecordInvalid => e
    render json: { errors: e.record.errors.to_hash }, status: :unprocessable_entity
  end

  private

  def set_work_item
    @work_item = WorkItem.find(params[:id])
  end

  def work_item_params
    attrs = params.require(:work_item).permit(
      :title,
      :description,
      :requester_service,
      :owner_service,
      :status,
      :priority,
      :item_type,
      :parent_id,
    ).to_h

    attrs[:payload] = params[:work_item][:payload] if params[:work_item].key?(:payload)
    attrs[:resolution] = params[:work_item][:resolution] if params[:work_item].key?(:resolution)
    attrs
  end

  def index_filters
    params.permit(*FILTERS).to_h.compact_blank
  end

  def actor_service
    params[:actor_service].presence
  end
end
