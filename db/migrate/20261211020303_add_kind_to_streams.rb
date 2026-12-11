class AddKindToStreams < ActiveRecord::Migration[8.1]
  def change
    add_column :streams, :kind, :integer, default: 0, null: false
  end
end
