class AddActiveToStreams < ActiveRecord::Migration[8.1]
  def change
    add_column :streams, :active, :boolean, default: true
  end
end
