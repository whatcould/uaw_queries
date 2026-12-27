class BenchmarkJob < ApplicationJob
  queue_as :default

  def perform(*args)
    Database.all_benchmarks
  end
end
