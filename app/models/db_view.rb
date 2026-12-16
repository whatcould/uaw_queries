class DbView < DbSource

  def decorate_with_references
    vq = ViewQuery.new(database, source)
    self.view_references = vq.views_referenced
    self.table_references = vq.tables_referenced
  end
end
