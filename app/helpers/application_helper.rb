module ApplicationHelper
  include Pagy::NumericHelpers


  def minutes_seconds(seconds)
    minutes, remainder_seconds = seconds.divmod(60)
    format("%02d:%02d", minutes, remainder_seconds)
  end

  def current_page_under(path)
    request.fullpath.index(path) == 0
  end

  def nav_link(str, path, html_options = {}, condition = nil)
    active_test = begin
      if condition.nil?
        current_page_under(path)
      elsif condition.is_a?(String)
        controller_name == condition
      else
        !! condition
      end
    end
    classes = ['navbar-item', ('is-selected' if active_test)].compact.join(' ')
    link_to str, path, html_options.merge({class: classes})
  end

  def tables_title
    title = if @database
      "Tables for #{@database.display_name}"
    else
      'Tables'
    end
    @schema.present? ? "#{title} in #{@schema}" : title
  end

end
