class QueryRun < ApplicationRecord
  belongs_to :stream

  scope :successful, -> { where.not(runtimed: nil) }
  scope :original, -> { where('created_at < ?', Date.new(2026,12,21))}

end
