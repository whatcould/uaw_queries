class ViewQuery

  attr_accessor :database, :query

  def initialize(database, query)
    @database = database
    @query = query
  end

  # Parse SQL and find attributes
  def parsed_query
    @parsed_query ||= PgQuery.parse(@query)
  end

  def tables_referenced
    parsed_query.tables & database.table_names['public']
  end

  def views_referenced
    parsed_query.tables & database.view_names['public']
  end

  def pg_api
    @database.pg_api
  end

  def subview_queries
    @subview_queries ||= begin
      views_referenced.collect do |view_name|
        view_sql = pg_api.view_source(view_name)
        ViewQuery.new(@database, view_sql)
      end
    end
  end

  def nested_view_depth
    return 0 if views_referenced.length == 0
    subview_queries.collect(&:nested_view_depth).max + 1
  end

  def total_nested_views_referenced
    return 0 if views_referenced.length == 0
    subview_queries.collect(&:total_nested_views_referenced).sum + views_referenced.length
  end

end