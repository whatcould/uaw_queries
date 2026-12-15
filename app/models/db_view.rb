class DbView < ApplicationRecord
  belongs_to :database

  def decorate_with_references
    vq = ViewQuery.new(database, source)
    self.view_references = vq.views_referenced
    self.table_references = vq.tables_referenced
  end
end
