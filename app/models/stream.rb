class Stream < ApplicationRecord
  belongs_to :database
  enum :kind, %w(view table), prefix: true
end
