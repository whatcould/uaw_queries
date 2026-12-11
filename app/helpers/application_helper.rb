module ApplicationHelper
  include Pagy::NumericHelpers


  def minutes_seconds(seconds)
    minutes, remainder_seconds = seconds.divmod(60)
    format("%02d:%02d", minutes, remainder_seconds)
  end

end
