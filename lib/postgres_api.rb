require 'benchmark'

class PostgresApi
  def initialize(database)
    @database = database
  end

  def schema_names
    names = run_query('SELECT schema_name FROM information_schema.schemata;').collect{|r| r['schema_name']}
    names.select{|n| ! n.include?('pg_')} - %w(information_schema temp)
  end

  def table_names(schema = 'public')
    run_query("SELECT tablename FROM pg_catalog.pg_tables WHERE schemaname = '#{schema}';")
      .collect{|r| r['tablename']}
  end

  def view_names(schema = 'public')
    run_query("SELECT viewname FROM pg_catalog.pg_views WHERE schemaname = '#{schema}';")
    .collect{|r| r['viewname']}
  end

  def db_functions(schema = 'public')
    run_query(<<~EOT
    SELECT p.proname AS name,
          pg_get_functiondef(p.oid) AS code
          FROM pg_proc p
          JOIN pg_namespace n ON n.oid = p.pronamespace
          WHERE n.nspname  = '#{schema}';
    EOT
  )
    .collect{|r| {name: r['name'], source: r['code']}}
  end

  def table_columns(table_name, schema = 'public')
    query = <<~EOT
    SELECT
        column_name,
        data_type,
        character_maximum_length,
        is_nullable
    FROM
        information_schema.columns
    WHERE
        table_schema = '#{schema}'
        AND table_name = '#{table_name}'
    ORDER BY
        ordinal_position;
    EOT
    run_query(query)
      .collect{|r|
        {
          name: r['column_name'],
          type: r['data_type'],
          length: r['character_maximum_length']
        }
      }
  end

  def row_count(table_name, schema = 'public')
    query = "select count(*) as row_count from #{schema}.#{table_name}"
    run_query(query)[0]['row_count'].to_i
  end

  def get_function_tables_and_views(function_name, schema = 'public')
    query = <<~EOT
        SELECT DISTINCT
            (regexp_matches(
                p.prosrc,
                '(?:FROM|JOIN|INTO|UPDATE)\s+([a-zA-Z0-9_."]+)',
                'gi'
            ))[1] AS referenced_table
        FROM pg_proc p
        JOIN pg_namespace n ON p.pronamespace = n.oid
        WHERE n.nspname = '#{schema}'
          AND p.proname = '#{function_name}';
    EOT
  run_query(query).collect{|r| r['referenced_table'].split('.').last}
  end

  def view_source(view_name, schema='public')
    run_query("SELECT pg_get_viewdef('#{schema}.#{view_name}'::regclass, true);")[0]['pg_get_viewdef']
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