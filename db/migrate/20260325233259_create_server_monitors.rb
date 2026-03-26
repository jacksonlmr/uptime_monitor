class CreateServerMonitors < ActiveRecord::Migration[8.1]
  def change
    create_table :server_monitors do |t|
      t.references :user, null: false, foreign_key: true
      t.string  :target_url,       null: false
      t.boolean :active,           null: false, default: true
      t.integer :interval_minutes, null: false, default: 5

      t.timestamps
    end

    add_index :server_monitors, [ :user_id, :target_url ], unique: true
  end
end
