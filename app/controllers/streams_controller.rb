class StreamsController < ApplicationController
  def index
    scope = Stream.active.includes(:database).order('average_runtime DESC NULLS LAST, streams.name')

    @pagy, @streams = pagy(:offset, scope)
  end
end
