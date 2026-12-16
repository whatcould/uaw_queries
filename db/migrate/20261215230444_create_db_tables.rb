class CreateDbTables < ActiveRecord::Migration[8.1]
  def change
    create_table :db_tables do |t|
      t.string :name
      t.references :database, null: false, foreign_key: true
      t.string :db_schema
      t.jsonb :columns, default: []
      t.timestamps
    end
  end
end
