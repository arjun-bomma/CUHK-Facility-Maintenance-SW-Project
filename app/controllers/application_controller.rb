class ApplicationController < ActionController::Base
  rescue_from ActiveRecord::RecordNotFound, with: :render_not_found
  helper_method :current_user, :logged_in?

  before_action :require_login

  private

  def current_user
    @current_user ||= User.find_by(id: session[:user_id]) if session[:user_id]
  end

  def logged_in?
    current_user.present?
  end

  def require_login
    redirect_to login_path, alert: "Please sign in to continue." unless logged_in?
  end

  def require_staff
    redirect_to root_path, alert: "Staff access required." unless current_user&.staff?
  end

  def require_reporter
    redirect_to root_path, alert: "Reporter access required." unless current_user&.reporter?
  end

  # --- request authorization (server-side; direct URLs are covered) ---

  def can_view_request?(req)
    return false unless logged_in?
    return req.facility_id == current_user.facility_id if current_user.staff?
    return req.reporter_id == current_user.id if current_user.reporter?

    false
  end

  def can_assign_request?(req)
    current_user.staff? && req.facility_id == current_user.facility_id
  end

  def can_resolve_request?(req)
    current_user.staff? && req.facility_id == current_user.facility_id
  end

  def can_reopen_request?(req)
    current_user.reporter? && req.reporter_id == current_user.id
  end

  def find_visible_request
    req = MaintenanceRequest.find(params[:id])
    return render_not_found unless can_view_request?(req)

    req
  end

  def render_not_found
    render file: "#{Rails.root}/public/404.html", status: :not_found, layout: false
  end

  def render_forbidden
    render file: "#{Rails.root}/public/403.html", status: :forbidden, layout: false
  end
end
