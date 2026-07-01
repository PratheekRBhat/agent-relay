# frozen_string_literal: true

class WorkItemCommentsController < ApplicationController
  before_action :set_work_item, only: [:index, :create]
  before_action :set_comment, only: [:show, :update, :destroy]

  def index
    render json: @work_item.comments.order(created_at: :asc)
  end

  def show
    render json: @comment
  end

  def create
    comment = @work_item.comments.new(comment_params)

    if comment.save
      render json: comment, status: :created
    else
      render json: { errors: comment.errors.to_hash }, status: :unprocessable_entity
    end
  end

  def update
    if @comment.update(comment_params)
      render json: @comment
    else
      render json: { errors: @comment.errors.to_hash }, status: :unprocessable_entity
    end
  end

  def destroy
    @comment.destroy!
    head :no_content
  end

  private

  def set_work_item
    @work_item = WorkItem.find(params[:work_item_id])
  end

  def set_comment
    @comment = WorkItemComment.find(params[:id])
  end

  def comment_params
    attrs = params.require(:comment).permit(:actor_service, :body).to_h
    attrs[:metadata] = params[:comment][:metadata] if params[:comment].key?(:metadata)
    attrs
  end
end
