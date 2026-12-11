class CreateQueryRuns < ActiveRecord::Migration[8.1]
  def change
    create_table :query_runs do |t|
      t.references :stream, null: false, foreign_key: true
      t.float :runtime

      t.timestamps
    end
  end
end
