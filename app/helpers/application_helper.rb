module ApplicationHelper
  def status_badge(status)
    classes = {
      "reported" => "badge badge--reported",
      "assigned" => "badge badge--assigned",
      "resolved" => "badge badge--resolved",
      "reopened" => "badge badge--reopened"
    }
    content_tag(:span, status.titleize, class: classes.fetch(status, "badge"))
  end

  def priority_badge(priority)
    classes = {
      "low" => "badge badge--low",
      "medium" => "badge badge--medium",
      "high" => "badge badge--high"
    }
    content_tag(:span, priority.titleize, class: classes.fetch(priority, "badge"))
  end
end
