class AddRecentSyncToDatabases < ActiveRecord::Migration[8.1]
  def change
    add_column :databases, :recent_sync_seconds, :integer
  end
end
