class DbFunction < ApplicationRecord
  belongs_to :database

  def decorate_with_references
    table_and_view_names = source.scan(/\b(?:FROM|JOIN|UPDATE|INTO|TRUNCATE(?:\s+TABLE)?|DELETE\s+FROM)\s+([`"'\[]?[\w]+[`"'\]]?(?:\.[`"'\[]?[\w]+[`"'\]]?)?)/i).flatten.uniq.collect{|r| r.gsub('public.', '')}

    self.view_references = table_and_view_names & database.view_names
    self.table_references = table_and_view_names & database.table_names
  end
end