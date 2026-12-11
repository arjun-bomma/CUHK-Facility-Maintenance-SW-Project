class AddRequestLock < ActiveRecord::Migration[8.1]
  def change
    add_column :maintenance_requests, :lock_version, :integer, null: false, default: 0
  end
end
