require 'benchmark'

class PostgresApi
  def initialize(database)
    @database = database
  end

  def table_names
    run_query("SELECT tablename FROM pg_catalog.pg_tables WHERE schemaname = 'public';")
      .collect{|r| r['tablename']}
  end

  def view_names
    run_query("SELECT viewname FROM pg_catalog.pg_views WHERE schemaname = 'public';")
    .collect{|r| r['viewname']}
  end

  def view_source(view_name)
    run_query("SELECT pg_get_viewdef('public.#{view_name}'::regclass, true);")[0]['pg_get_viewdef']
  end

  def run_query(query, params = [], long_timeout = false)
    connection.transaction do |c|
      c.exec("SET LOCAL statement_timeout = '8min'") if long_timeout
      c.exec_params(query, params)
    end
  end

  def benchmark_query(query, params = [])
    Benchmark.measure {
      run_query(query, params, true)
    }.real
  end

  def connection
    @connection ||= PG.connect(
      host: @database.host,
      port: @database.port,
      dbname: @database.database_name,
      user: @database.user,
      password: @database.password
    )
  end

  def close_connection
    connection.close
    @connection = nil
  end
end