class CreateDatabases < ActiveRecord::Migration[8.1]
  def change
    create_table :databases do |t|
      t.string :name
      t.string :airbyte_source_id
      t.string :host
      t.string :port
      t.string :database_name
      t.string :user
      t.string :password

      t.timestamps
    end
  end
end
