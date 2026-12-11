class AddAverageRuntimeToStreams < ActiveRecord::Migration[8.1]
  def change
    add_column :streams, :average_runtime, :float
  end
end
