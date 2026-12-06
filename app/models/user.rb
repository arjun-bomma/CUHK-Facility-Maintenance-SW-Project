require "openssl"
require "securerandom"

class User < ApplicationRecord
  ROLES = %w[reporter staff].freeze
  PBKDF2_ITERATIONS = 210_000

  belongs_to :facility, optional: true
  has_many :reported_requests, class_name: "MaintenanceRequest", foreign_key: :reporter_id,
           dependent: :restrict_with_error
  has_many :assigned_requests, class_name: "MaintenanceRequest", foreign_key: :assignee_id,
           dependent: :restrict_with_error
  has_many :status_changes, class_name: "StatusChange", foreign_key: :actor_id,
           dependent: :restrict_with_error

  validates :name, presence: true
  validates :email, presence: true,
                    uniqueness: { case_sensitive: false },
                    format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :role, presence: true, inclusion: { in: ROLES }
  validate :staff_must_have_facility
  validate :reporter_must_not_have_facility

  validates :password, presence: true, length: { minimum: 8 }, if: :password_required?

  before_validation :normalize_email

  attr_reader :password

  def password=(value)
    @password = value
    self.password_digest = self.class.digest_password(value) if value.present?
  end

  def authenticate(plain)
    return false if password_digest.blank? || plain.blank?

    _scheme, iterations, salt, expected = password_digest.split("$")
    return false if iterations.blank? || salt.blank? || expected.blank?

    actual = OpenSSL::KDF.pbkdf2_hmac(
      plain, salt: salt, iterations: iterations.to_i, length: 32, hash: "sha256"
    ).unpack1("H*")

    ActiveSupport::SecurityUtils.secure_compare(expected, actual)
  end

  def reporter?
    role == "reporter"
  end

  def staff?
    role == "staff"
  end

  # Digest format: pbkdf2-sha256$<iterations>$<salt hex>$<hash hex>
  def self.digest_password(plain, salt: nil)
    salt ||= SecureRandom.hex(16)
    digest = OpenSSL::KDF.pbkdf2_hmac(
      plain, salt: salt, iterations: PBKDF2_ITERATIONS, length: 32, hash: "sha256"
    ).unpack1("H*")
    "pbkdf2-sha256$#{PBKDF2_ITERATIONS}$#{salt}$#{digest}"
  end

  private

  def password_required?
    password_digest.blank? || password.present?
  end

  def normalize_email
    self.email = email.to_s.strip.downcase
  end

  def staff_must_have_facility
    errors.add(:facility, "is required for staff") if staff? && facility_id.blank?
  end

  def reporter_must_not_have_facility
    errors.add(:facility, "must be blank for reporters") if reporter? && facility_id.present?
  end
end
