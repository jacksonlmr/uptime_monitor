class AddServerMonitorIdToPingResults < ActiveRecord::Migration[8.1]
  def change
    add_reference :ping_results, :server_monitor, null: true, foreign_key: true
  end
end
