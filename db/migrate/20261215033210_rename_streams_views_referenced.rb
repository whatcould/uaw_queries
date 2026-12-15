class RenameStreamsViewsReferenced < ActiveRecord::Migration[8.1]
  def change
    rename_column :streams, :views_referenced, :views_referenced_count
  end
end
