class CreatePingResults < ActiveRecord::Migration[8.1]
  def change
    create_table :ping_results do |t|
      t.string :target_url
      t.boolean :status
      t.float :response_time_ms
      t.integer :http_status_code
      t.text :error_message

      t.timestamps
    end
  end
end
