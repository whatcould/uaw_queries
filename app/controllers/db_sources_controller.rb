class DbSourcesController < ApplicationController
  def index
    scope = DbSource.includes(:database).order(:name)
    scope = scope.where(database_id: params[:database_id]) if params[:database_id].present?

    @schema = params[:schema].to_s.strip
    if @schema.present?
      scope = scope.where(db_schema: @schema)
    end

    search = params[:search].to_s.strip
    if search.present?
      term = "%#{DbSource.sanitize_sql_like(search)}%"
      scope = scope.where("db_sources.view_references::text ILIKE :search OR db_sources.table_references::text ILIKE :search", search: term)
    end

    @database = Database.find(params[:database_id]) if params[:database_id].present?
    @pagy, @db_sources = pagy(:offset, scope)
  end

  def show
    @db_source = DbSource.includes(:database).find(params[:id])
  end
end
