class AddTableAndViewNamesToDatabase < ActiveRecord::Migration[8.1]
  def change
    add_column :databases, :table_names, :jsonb, default: [], null: false
    add_column :databases, :view_names, :jsonb, default: [], null: false
  end
end
