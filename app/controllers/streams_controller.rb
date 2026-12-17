class StreamsController < ApplicationController
  def index
    scope = Stream.active.includes(:database)
    scope = scope.where(database_id: params[:database_id]) if params[:database_id].present?

    sort = params[:sort].to_s
    @sort = %w[average_runtime last_runtime].include?(sort) ? sort : "average_runtime"
    scope = scope.order(Arel.sql("streams.#{@sort} DESC NULLS LAST"), "streams.name")

    @database = Database.find(params[:database_id]) if params[:database_id].present?
    @pagy, @streams = pagy(:offset, scope)
  end

  def show
    @stream = Stream.active.includes(:database).find(params[:id])
  end
end
