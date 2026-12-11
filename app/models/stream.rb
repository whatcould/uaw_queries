class Stream < ApplicationRecord
  belongs_to :database
  has_many :query_runs

  enum :kind, %w(view table), prefix: true

  def benchmark_self(pg_api)
    runtime = pg_api.benchmark_query("SELECT * FROM #{name}")
    query_runs.create(runtime: runtime)
    update_column(:average_runtime, query_runs.average(:runtime))
  end
end
