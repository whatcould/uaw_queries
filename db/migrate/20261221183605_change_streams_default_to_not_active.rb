class ChangeStreamsDefaultToNotActive < ActiveRecord::Migration[8.1]
  def change
    change_column :streams, :active, :boolean, default: false
  end
end
