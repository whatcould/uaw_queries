class AddExceptionToQueryRun < ActiveRecord::Migration[8.1]
  def change
    add_column :query_runs, :exception, :text
  end
end
