# frozen_string_literal: true

class CreateWorkItemEvents < ActiveRecord::Migration[7.2]
  def change
    create_table :work_item_events do |t|
      t.references :work_item, type: :uuid, null: false, foreign_key: true, index: false
      t.string :actor_service, null: false
      t.string :event_type, null: false
      t.jsonb :payload, null: false, default: {}

      t.datetime :created_at, null: false
    end

    add_index :work_item_events, [:work_item_id, :created_at]
    add_index :work_item_events, :event_type
  end
end
