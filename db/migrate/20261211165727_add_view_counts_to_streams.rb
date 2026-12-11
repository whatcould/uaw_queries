class AddViewCountsToStreams < ActiveRecord::Migration[8.1]
  def change
    add_column :streams, :views_referenced, :integer
    add_column :streams, :nested_view_depth, :integer
    add_column :streams, :total_nested_views_referenced, :integer
  end
end
