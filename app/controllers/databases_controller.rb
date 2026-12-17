class DatabasesController < ApplicationController
  def index
    sort = params[:sort].to_s
    @sort = %w[total_runtime name].include?(sort) ? sort : "name"

    scope = Database.left_joins(:streams).select("databases.*, COALESCE(SUM(streams.average_runtime), 0) AS total_runtime").group("databases.id")
    scope = if @sort == "total_runtime"
      scope.order(Arel.sql("total_runtime DESC"), :name)
    else
      scope.order(Arel.sql("databases.name DESC"))
    end

    @databases = scope
  end
end
