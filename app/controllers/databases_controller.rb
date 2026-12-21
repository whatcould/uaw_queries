class DatabasesController < ApplicationController
  def index
    sort = params[:sort].to_s
    @sort = %w[total_runtime total_synctime name].include?(sort) ? sort : "name"

    scope = Database.left_joins(:active_streams).select("databases.*, COALESCE(SUM(streams.average_runtime), 0) AS total_runtime").group("databases.id")
    scope = if @sort == "total_runtime"
      scope.order(Arel.sql("total_runtime DESC"), :name)
    elsif @sort == 'total_synctime'
      scope.order('sync_seconds DESC NULLS LAST, name ASC')
    else
      scope.order(Arel.sql("databases.name "))
    end

    @databases = scope
  end
end
