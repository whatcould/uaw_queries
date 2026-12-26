class AddTableAndViewNamesToDatabase < ActiveRecord::Migration[8.1]
  def change
    add_column :databases, :table_names, :json, default: [], null: false
    add_column :databases, :view_names, :json, default: [], null: false
  end
end
