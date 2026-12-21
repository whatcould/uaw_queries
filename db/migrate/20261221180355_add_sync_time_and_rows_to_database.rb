class AddSyncTimeAndRowsToDatabase < ActiveRecord::Migration[8.1]
  def change
    add_column :databases, :sync_seconds, :integer
    add_column :databases, :rows_synced, :integer
  end
end
