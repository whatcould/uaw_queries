class DbSourcesController < ApplicationController
  def index
    scope = DbSource.joins(:database)
    scope = scope.where(database_id: params[:database_id]) if params[:database_id].present?

    @schema = params[:schema].to_s.strip
    if @schema.present?
      scope = scope.where(db_schema: @schema)
    end

    search = params[:search].to_s.strip
    if search.present?
      term = "%#{DbSource.sanitize_sql_like(search)}%"
      scope = scope.where("db_sources.view_references LIKE :search OR db_sources.table_references LIKE :search", search: term)
    end

    @name_search = params[:name_search].to_s.strip
    if @name_search.present?
      term = "%#{DbSource.sanitize_sql_like(@name_search)}%"
      scope = scope.where("LOWER(db_sources.name) LIKE :name_search", name_search: term)
    end

    sort = params[:sort].to_s
    @sort = %w[name updated_at].include?(sort) ? sort : "name"
    scope = if @sort == "updated_at"
      scope.order(Arel.sql("db_sources.updated_at DESC"), "db_sources.name")
    else
      scope.order(Arel.sql("db_sources.name ASC"), "databases.name")
    end

    @database = Database.find(params[:database_id]) if params[:database_id].present?
    @pagy, @db_sources = pagy(:offset, scope)
  end

  def show
    @db_source = DbSource.includes(:database).find(params[:id])
    @prev_version = @db_source.versions.order(:created_at).last
  end

  def lookup
    if @db_source = DbSource.find_by(database_id: params[:database_id], name: params[:source_name])
      redirect_to db_source_path(@db_source.id)
    elsif @db_table = DbTable.find_by(database_id: params[:database_id], name: params[:source_name])
      redirect_to db_table_path(@db_table.id)
    end
  end

  def version
    @version = PaperTrail::Version.find(params[:version_id])
    @source = @version.reify
    render layout: false
  end
end
