class CreateFacilities < ActiveRecord::Migration[8.1]
  def change
    create_table :facilities do |t|
      t.string :name, null: false
      t.string :code, null: false
      t.string :description

      t.timestamps
    end

    add_index :facilities, :code, unique: true
  end
end
