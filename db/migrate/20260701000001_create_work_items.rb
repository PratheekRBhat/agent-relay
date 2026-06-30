# frozen_string_literal: true

class CreateWorkItems < ActiveRecord::Migration[7.2]
  def change
    enable_extension "pgcrypto"

    create_table :work_items, id: :uuid, default: -> { "gen_random_uuid()" } do |t|
      t.string :title, null: false
      t.text :description, null: false
      t.string :requester_service, null: false
      t.string :owner_service, null: false
      t.string :status, null: false, default: "pending"
      t.integer :priority, null: false, default: 3
      t.string :item_type, null: false, default: "requirement"
      t.references :parent, type: :uuid, foreign_key: { to_table: :work_items }, index: true
      t.jsonb :payload, null: false, default: {}
      t.jsonb :resolution, null: false, default: {}

      t.timestamps
    end

    add_index :work_items, [:owner_service, :status, :priority, :created_at]
    add_index :work_items, :requester_service
    add_index :work_items, :payload, using: :gin
  end
end
