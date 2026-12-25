class Database < ApplicationRecord
  has_many :streams, dependent: :destroy
  has_many :active_streams, -> { where(active: true)}, class_name: 'Stream'
  has_many :db_views, dependent: :destroy
  has_many :db_functions, dependent: :destroy
  has_many :db_tables, dependent: :destroy

  encrypts :password

  scope :with_password, -> { where.not(password: nil) }
  scope :active, -> { where.not(password: nil) }

  def display_name
    name ? name.gsub(' Database', '') : database_name
  end

  def connection_string
    "postgres://#{user}:#{password}@#{host}:#{port}/#{database_name}"
  end

  def self.decorate_all
    self.active.each do |db|
      begin
        db.decorate_all
      rescue => e
        puts e.message.inspect
      end
    end
  end

  def decorate_all
    decorate_with_schema_names
    decorate_with_table_and_view_names
    create_and_decorate_tables
    decorate_streams_with_kind
    decorate_views_with_source
    create_and_decorate_functions
  end

  def self.all_benchmarks
    self.with_password.each do |db|
      db.run_benchmarks_for_views
    end
  end

  def decorate_with_schema_names
    self.schema_names = pg_api.schema_names
    save!
  end

  def decorate_with_table_and_view_names
    self.table_names = schema_names.collect{|schema|
      [schema, pg_api.table_names(schema).sort]}.to_h
    self.view_names = schema_names.collect{|schema|
      [schema, pg_api.view_names(schema).sort]}.to_h
    save!
  end

  def decorate_streams_with_kind
    table_names = pg_api.table_names('public')
    view_names = pg_api.view_names('public')
    streams.where(name: table_names).update_all(kind: 'table')
    streams.where(name: view_names).update_all(kind: 'view')
    pg_api.close_connection
  end

  def decorate_streams_with_source
    streams.kind_view.each do |stream|
      begin
        source = pg_api.view_source(stream.name)
        stream.update(view_sql: source)
      rescue => e
        puts e.message
      end
    end
    pg_api.close_connection
  end

  def create_and_decorate_tables
    schema_names.each do |schema|
      table_names[schema].each do |table_name|
        table = db_tables.find_or_initialize_by(name: table_name, db_schema: schema)
        table.columns = pg_api.table_columns(table.name, schema).sort_by { |col| col[:name] }
        table.row_count = pg_api.row_count(table.name, schema)
        table.save!
      end
    end
    pg_api.close_connection
  end

  def decorate_views_with_source
    schema_names.each do |schema|
      view_names[schema].each do |view_name|
        view = db_views.find_or_initialize_by(name: view_name, db_schema: schema)
        view.source = pg_api.view_source(view.name, schema)
        view.decorate_with_references
        view.save!
      end
    end
    pg_api.close_connection
  end

  def create_and_decorate_functions
    schema_names.each do |schema|
      function_list = pg_api.db_functions(schema)
      function_list.each do |hsh|
        puts "Creating db function #{hsh[:name]}"
        db_func = db_functions.find_or_initialize_by(name: hsh[:name], db_schema: schema)
        db_func.source = hsh[:source]
        db_func.decorate_with_references
        db_func.save!
      end
    end
  end

  def decorate_views_with_view_counts
    streams.kind_view.each do |stream|
      stream.decorate_with_view_counts
    end
    pg_api.close_connection
  end

  def run_benchmarks_for_views
    streams.active.each do |stream|
      Rails.logger.info "Benchmarking stream #{stream.id} for db #{stream.database.name} / #{stream.database_id}"
      stream.benchmark_self(pg_api)
    end
    pg_api.close_connection
  end

  def pg_api
    # circular reference!?!
    @pg_api ||= PostgresApi.new(self)
  end
end
