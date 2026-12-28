class DecorateJob < ApplicationJob
  queue_as :default

  def perform(*args)
    Database.decorate_all
  end
end
