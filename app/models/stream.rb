class Stream < ApplicationRecord
  has_paper_trail only: [:view_sql]
  belongs_to :database
  has_many :query_runs

  enum :kind, %w(view table), prefix: true

  scope :active, -> { where(active: true) }

  def benchmark_self(pg_api)
    begin
      puts "Benchmarking #{kind} #{name}:"
      runtime = pg_api.benchmark_query("SELECT * FROM #{name}")
      query_runs.create(runtime: runtime)
      update(average_runtime: query_runs.original.average(:runtime), last_runtime: runtime)
    rescue => e
      query_runs.create(exception: e.inspect + "\n" + e.backtrace.join('\n'))
    end
  end

  def decorate_with_view_counts
    return if kind_table?
    vq = ViewQuery.new(database, view_sql)
    self.views_referenced_count = vq.views_referenced.length
    self.nested_view_depth = vq.nested_view_depth
    self.total_nested_views_referenced = vq.total_nested_views_referenced
    save!
  end

  def runs_fail?
    total = query_runs.count
    return false if total.zero?

    failed = query_runs.where(runtime: nil).count
    (failed * 100.0 / total) > 90
  end

end
