class MaintenanceRequest < ApplicationRecord
  STATUSES = %w[reported assigned resolved reopened].freeze
  PRIORITIES = %w[low medium high].freeze
  OPEN_STATUSES = %w[reported assigned reopened].freeze
  MIN_RESOLUTION_NOTE_LENGTH = 10

  belongs_to :facility
  belongs_to :reporter, class_name: "User"
  belongs_to :assignee, class_name: "User", optional: true
  belongs_to :resolved_by, class_name: "User", optional: true
  has_many :status_changes, dependent: :restrict_with_error

  validates :title, presence: true, length: { maximum: 120 }
  validates :description, presence: true
  validates :priority, presence: true, inclusion: { in: PRIORITIES }
  validates :status, presence: true, inclusion: { in: STATUSES }
  validates :facility_id, presence: true
  validates :reporter_id, presence: true
  validates :resolution_note, presence: true, length: { minimum: MIN_RESOLUTION_NOTE_LENGTH },
            if: -> { status == "resolved" }

  validate :status_requires_transition, on: :update

  scope :by_facility, ->(id) { id.present? ? where(facility_id: id) : all }
  scope :by_status,    ->(s) { s.present? ? where(status: s) : all }
  scope :by_priority,  ->(p) { p.present? ? where(priority: p) : all }
  scope :matching,     ->(q) { q.present? ? where("title LIKE :q OR description LIKE :q", q: "%#{q}%") : all }
  scope :open,         -> { where(status: OPEN_STATUSES) }
  scope :newest_first, -> { order(created_at: :desc) }

  # --------------------------------------------------------------------------
  # State machine. Each method enforces a valid transition AND records an
  # read-only StatusChange row. Check authority here as well as at the HTTP boundary.
  # --------------------------------------------------------------------------

  def assign!(staff)
    return false unless %w[reported reopened].include?(status)
    return false unless staff&.staff? && staff.facility_id == facility_id

    transition(to: "assigned", actor: staff) { self.assignee = staff }
  end

  def resolve!(staff, note)
    return false unless status == "assigned"
    return false unless staff&.staff? && staff.facility_id == facility_id
    return false unless note.is_a?(String) && note.strip.length >= MIN_RESOLUTION_NOTE_LENGTH && note.present?

    transition(to: "resolved", actor: staff, note: note.strip) do
      self.resolution_note = note.strip
      self.resolved_by = staff
      self.resolved_at = Time.current
    end
  end

  def reopen!(user)
    return false unless status == "resolved"
    return false unless user&.reporter? && user.id == reporter_id

    transition(to: "reopened", actor: user) do
      self.assignee = nil
      self.resolution_note = nil
      self.resolved_by = nil
      self.resolved_at = nil
    end
  end

  def open?
    OPEN_STATUSES.include?(status)
  end

  private

  def status_requires_transition
    errors.add(:status, "must use a workflow action") if will_save_change_to_status? && !@transitioning
  end

  def transition(to:, actor:, note: nil)
    @transitioning = true
    from = status
    transaction(requires_new: true) do
      self.status = to
      yield
      save!
      status_changes.create!(actor: actor, from_status: from, to_status: to, note: note)
    end
    true
  rescue ActiveRecord::RecordInvalid, ActiveRecord::StaleObjectError
    reload
    false
  ensure
    @transitioning = false
  end
end
