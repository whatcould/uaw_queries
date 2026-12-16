class DbSource < ApplicationRecord
  belongs_to :database

  def base_type
    type.delete_prefix('Db')
  end
end
