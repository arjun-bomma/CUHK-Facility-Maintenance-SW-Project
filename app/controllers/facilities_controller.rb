class FacilitiesController < ApplicationController
  before_action :require_staff

  def show
    @facility = Facility.find(params[:id])
    # Staff may only see their own facility's queue.
    return render_not_found unless @facility.id == current_user.facility_id

    @requests = @facility.maintenance_requests.includes(:assignee)
                         .by_status(params[:status])
                         .by_priority(params[:priority])
                         .matching(params[:q])
                         .newest_first
  end
end
