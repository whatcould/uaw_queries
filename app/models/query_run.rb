class QueryRun < ApplicationRecord
  belongs_to :stream

  scope :successful, -> { where.not(runtimed: nil) }

end
