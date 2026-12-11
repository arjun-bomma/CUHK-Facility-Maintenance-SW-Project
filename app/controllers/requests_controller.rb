class RequestsController < ApplicationController
  before_action :require_reporter, only: %i[new create]

  def index
    @facilities = Facility.order(:name) if current_user.reporter?
    @requests = scoped_requests.includes(:facility)
                .by_facility(params[:facility_id])
                .by_status(params[:status])
                .by_priority(params[:priority])
                .matching(params[:q])
                .newest_first

    @statuses = MaintenanceRequest::STATUSES
    @priorities = MaintenanceRequest::PRIORITIES
  end

  def show
    @request = find_visible_request
  end

  def new
    @request = MaintenanceRequest.new(priority: "medium")
    @facilities = Facility.order(:name)
  end

  def create
    @request = MaintenanceRequest.new(request_params)
    @request.reporter = current_user
    @request.status = "reported"

    if @request.save
      redirect_to request_path(@request), notice: "Request submitted."
    else
      @facilities = Facility.order(:name)
      render :new, status: :unprocessable_content
    end
  end

  rescue_from ActiveRecord::StaleObjectError do
    redirect_to requests_path, alert: "This request changed. Refresh and try again."
  end

  def edit
    @request = find_visible_request
    return if performed?

    return render_forbidden unless current_user.reporter? && @request.status == "reported"

    @facilities = Facility.order(:name)
  end

  def update
    @request = find_visible_request
    return if performed?

    return render_forbidden unless current_user.reporter? && @request.status == "reported"

    if @request.update(request_params)
      redirect_to request_path(@request), notice: "Request updated."
    else
      @facilities = Facility.order(:name)
      render :edit, status: :unprocessable_content
    end
  end

  def assign
    @request = find_visible_request
    return if performed?
    return render_forbidden unless can_assign_request?(@request)

    if @request.assign!(current_user)
      redirect_to request_path(@request), notice: "Request assigned to you."
    else
      redirect_to request_path(@request), alert: "Request could not be assigned."
    end
  end

  def resolve
    @request = find_visible_request
    return if performed?
    return render_forbidden unless can_resolve_request?(@request)

    if @request.resolve!(current_user, params[:resolution_note])
      redirect_to request_path(@request), notice: "Request resolved."
    else
      redirect_to request_path(@request), alert: "Resolution note (10+ chars) is required, and the request must be assigned."
    end
  end

  def reopen
    @request = find_visible_request
    return if performed?
    return render_forbidden unless can_reopen_request?(@request)

    if @request.reopen!(current_user)
      redirect_to request_path(@request), notice: "Request reopened."
    else
      redirect_to request_path(@request), alert: "Request could not be reopened."
    end
  end

  private

  def scoped_requests
    current_user.staff? ? MaintenanceRequest.where(facility_id: current_user.facility_id) : MaintenanceRequest.where(reporter_id: current_user.id)
  end

  def request_params
    params.expect(maintenance_request: [:title, :description, :priority, :facility_id])
  end
end
