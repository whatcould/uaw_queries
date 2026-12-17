class AddLastRuntimeToStreams < ActiveRecord::Migration[8.1]
  def change
    add_column :streams, :last_runtime, :float
  end
end
