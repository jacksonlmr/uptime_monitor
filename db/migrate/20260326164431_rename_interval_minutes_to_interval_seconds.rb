class RenameIntervalMinutesToIntervalSeconds < ActiveRecord::Migration[8.1]
  def change
    rename_column :server_monitors, :interval_minutes, :interval_seconds
    change_column_default :server_monitors, :interval_seconds, from: 5, to: 300
    # Convert existing minute values to seconds
    reversible do |dir|
      dir.up   { execute "UPDATE server_monitors SET interval_seconds = interval_seconds * 60" }
      dir.down { execute "UPDATE server_monitors SET interval_seconds = interval_seconds / 60" }
    end
  end
end
