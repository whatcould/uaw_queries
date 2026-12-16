class DbFunction < DbSource

  def decorate_with_references
    table_and_view_names = source.scan(/\b(?:FROM|JOIN|UPDATE|INTO|TRUNCATE(?:\s+TABLE)?|DELETE\s+FROM)\s+([`"'\[]?[\w]+[`"'\]]?(?:\.[`"'\[]?[\w]+[`"'\]]?)?)/i).flatten.uniq.collect{|r| r.gsub("#{db_schema}.", '')}

    self.view_references = table_and_view_names & database.view_names[db_schema]
    self.table_references = table_and_view_names & database.table_names[db_schema]
  end
end