class CreateStreams < ActiveRecord::Migration[8.1]
  def change
    create_table :streams do |t|
      t.string :name
      t.string :namespace
      t.integer :field_count
      t.text :view_sql
      t.references :database, null: false, foreign_key: true

      t.timestamps
    end
  end
end
