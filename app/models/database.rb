class Database < ApplicationRecord
  has_many :streams
  has_many :db_views
  has_many :db_functions

  encrypts :password

  scope :with_password, -> { where.not(password: nil) }
  scope :active, -> { where.not(password: nil) }

  def name_display
    name ? name.gsub(' Database', '') : database_name
  end

  def self.decorate_all
    self.with_password.each do |db|
      db.decorate_streams_with_kind
      db.decorate_views_with_source
    end
  end

  def self.all_benchmarks
    self.with_password.each do |db|
      db.run_benchmarks_for_views
    end
  end

  def decorate_with_table_and_view_names
    self.table_names = pg_api.table_names.sort
    self.view_names = pg_api.view_names.sort
    self.save!
  end

  def decorate_streams_with_kind
    table_names = pg_api.table_names
    view_names = pg_api.view_names
    streams.where(name: table_names).update_all(kind: 'table')
    streams.where(name: view_names).update_all(kind: 'view')
    pg_api.close_connection
  end

  def decorate_streams_with_source
    streams.kind_view.each do |stream|
      source = pg_api.view_source(stream.name)
      stream.update(view_sql: source)
    end
    pg_api.close_connection
  end

  def decorate_views_with_source
    view_names.each do |view_name|
      view = db_views.find_or_initialize_by(name: view_name)
      view.source = pg_api.view_source(view.name)
      view.decorate_with_references
      view.save!
    end
    pg_api.close_connection
  end

  def create_and_decorate_functions
    function_list = pg_api.db_functions
    function_list.each do |hsh|
      db_func = db_functions.find_or_initialize_by(name: hsh[:name])
      db_func.source = hsh[:source]
      db_func.decorate_with_references
      db_func.save!
    end

  end

  def decorate_views_with_view_counts
    streams.kind_view.each do |stream|
      stream.decorate_with_view_counts
    end
    pg_api.close_connection
  end

  def run_benchmarks_for_views
    streams.each do |stream|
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
