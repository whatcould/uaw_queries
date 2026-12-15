class CreateDbFunctions < ActiveRecord::Migration[8.1]
  def change
    create_table :db_functions do |t|
      t.string :name
      t.references :database, null: false, foreign_key: true
      t.text :source
      t.jsonb :view_references, default: []
      t.jsonb :table_references, default: []

      t.timestamps
    end
  end
end
