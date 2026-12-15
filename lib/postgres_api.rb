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

  def db_functions
    run_query('SELECT p.proname AS name,
          pg_get_functiondef(p.oid) AS code
          FROM pg_proc p
          JOIN pg_namespace n ON n.oid = p.pronamespace
          WHERE n.nspname  = \'public\';')
    .collect{|r| {name: r['name'], source: r['code']}}
  end

  def get_function_tables_and_views(function_name)
    query = <<~EOT
        SELECT DISTINCT
            (regexp_matches(
                p.prosrc,
                '(?:FROM|JOIN|INTO|UPDATE)\s+([a-zA-Z0-9_."]+)',
                'gi'
            ))[1] AS referenced_table
        FROM pg_proc p
        JOIN pg_namespace n ON p.pronamespace = n.oid
        WHERE n.nspname = 'public'
          AND p.proname = '#{function_name}';
    EOT
  run_query(query).collect{|r| r['referenced_table'].gsub('public.', '')}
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