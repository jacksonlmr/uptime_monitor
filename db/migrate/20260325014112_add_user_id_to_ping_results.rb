class AddUserIdToPingResults < ActiveRecord::Migration[8.1]
  def change
    add_reference :ping_results, :user, null: true, foreign_key: true
  end
end
