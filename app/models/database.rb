class Database < ApplicationRecord
  has_many :streams

  encrypts :password

  def decorate_streams_with_kind
    table_names = pg_api.table_names
    view_names = pg_api.view_names
    streams.where(name: table_names).update_all(kind: 'table')
    streams.where(name: view_names).update_all(kind: 'view')
  end

  def decorate_views_with_source
    streams.kind_view.each do |stream|
      source = pg_api.view_source(stream.name)
      stream.update(view_sql: source)
    end
  end

  def pg_api
    # circular reference!?!
    @pg_api ||= PostgresApi.new(self)
  end
end
