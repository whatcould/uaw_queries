class DbSource < ApplicationRecord
  belongs_to :database

  has_paper_trail only: [:source]

  def base_type
    type.delete_prefix('Db')
  end
end
