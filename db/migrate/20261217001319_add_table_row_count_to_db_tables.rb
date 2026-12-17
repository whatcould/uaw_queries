class AddTableRowCountToDbTables < ActiveRecord::Migration[8.1]
  def change
    add_column :db_tables, :row_count, :bigint, default: 0, null: false
  end
end
