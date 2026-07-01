# frozen_string_literal: true

class WorkItemEventsController < ApplicationController
  before_action :set_work_item, only: [:index]
  before_action :set_event, only: [:show]

  def index
    render json: @work_item.events.order(created_at: :asc, id: :asc)
  end

  def show
    render json: @event
  end

  private

  def set_work_item
    @work_item = WorkItem.find(params[:work_item_id])
  end

  def set_event
    @event = WorkItemEvent.find(params[:id])
  end
end
