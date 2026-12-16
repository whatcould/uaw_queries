class CreateDbSources < ActiveRecord::Migration[8.1]
  def change
    create_table :db_sources do |t|
      t.string :name
      t.string :type
      t.references :database, null: false, foreign_key: true
      t.text :source
      t.jsonb :view_references, default: []
      t.jsonb :table_references, default: []

      t.timestamps
    end
  end
end
