class AddNamespaceToDbSources < ActiveRecord::Migration[8.1]
  def change
    add_column :db_sources, :db_schema, :string, default: 'public', null: false
    add_column :databases, :schema_names, :jsonb, default: []
  end
end
