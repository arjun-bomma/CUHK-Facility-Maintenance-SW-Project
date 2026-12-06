class CreateMaintenanceRequests < ActiveRecord::Migration[8.1]
  def change
    create_table :maintenance_requests do |t|
      t.string :title, null: false
      t.text :description, null: false
      t.string :priority, null: false, default: "medium"
      t.string :status, null: false, default: "reported"

      t.references :facility, null: false, foreign_key: true
      t.references :reporter, null: false, foreign_key: { to_table: :users }
      t.references :assignee, foreign_key: { to_table: :users }

      t.text :resolution_note
      t.datetime :resolved_at
      t.references :resolved_by, foreign_key: { to_table: :users }

      t.timestamps
    end

    add_index :maintenance_requests, :status
    add_index :maintenance_requests, :priority
  end
end
