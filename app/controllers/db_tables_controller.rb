class DbTablesController < ApplicationController
  def index
    scope = DbTable.includes(:database).order(:db_schema, :name)
    scope = scope.where(database_id: params[:database_id]) if params[:database_id].present?

    @schema = params[:schema].to_s.strip
    if @schema.present?
      scope = scope.where(db_schema: @schema)
    end

    @search = params[:search].to_s.strip
    if @search.present?
      scope = scope.where(name: @search)
    end

    @database = Database.find(params[:database_id]) if params[:database_id].present?
    @pagy, @db_tables = pagy(:offset, scope)
  end

  def show
    @db_table = DbTable.includes(:database).find(params[:id])
  end

  def compare
    @table_name = params[:table_name]
    @tables = DbTable.where(name: @table_name).joins(:database).order("databases.name")

    @columns = {}
    @database_names = @tables.collect { |t| t.database.display_name }.sort
    @all_databases = Database.active.order(:name).pluck(:name, :id)
    @count = @tables.length

    difference = @all_databases.collect { |r| r[0] } - @database_names
    @database_name_description = if @all_databases.length == @count
      "All"
    elsif @count > @all_databases.length - 3
      "All except #{difference.join(', ')}"
    elsif @count < 2
      "Only #{@database_names.join(', ')}"
    else
      @database_names.join(", ")
    end


    @tables.each do |table|
      table.columns.each do |col|
        @columns[col["name"]] ||= { databases: [], type: col["type"] }
        @columns[col["name"]][:databases] << table.database.display_name
      end
    end

    @columns.each do |key, col|
      difference = @database_names - col[:databases]
      col[:description] = if col[:databases].length == @count
        "All"
      elsif difference.length == 1
        "All except #{difference[0]}"
      elsif difference.length == 2
        "All except #{difference.sort.join(',')}"
      elsif col[:databases].length < 3
        "Only #{col[:databases].join(', ')}"
      else
        col[:databases].join(", ")
      end
    end
  end
end
