# frozen_string_literal: true

class CreateWorkItemComments < ActiveRecord::Migration[7.2]
  def change
    create_table :work_item_comments do |t|
      t.references :work_item, type: :uuid, null: false, foreign_key: true, index: false
      t.string :actor_service, null: false
      t.text :body, null: false
      t.jsonb :metadata, null: false, default: {}

      t.timestamps
    end

    add_index :work_item_comments, [:work_item_id, :created_at]
  end
end
