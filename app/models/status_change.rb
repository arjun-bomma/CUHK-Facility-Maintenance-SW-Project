class StatusChange < ApplicationRecord
  belongs_to :maintenance_request
  belongs_to :actor, class_name: "User"

  validates :from_status, presence: true, inclusion: { in: MaintenanceRequest::STATUSES }
  validates :to_status, presence: true, inclusion: { in: MaintenanceRequest::STATUSES }

  default_scope { order(created_at: :asc, id: :asc) }

  def readonly?
    persisted? || super
  end
end
