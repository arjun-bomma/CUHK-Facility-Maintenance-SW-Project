class Facility < ApplicationRecord
  has_many :staff, class_name: "User", dependent: :restrict_with_error
  has_many :maintenance_requests, dependent: :restrict_with_error

  validates :name, presence: true
  validates :code, presence: true, uniqueness: { case_sensitive: false }

  def to_s
    name
  end
end
