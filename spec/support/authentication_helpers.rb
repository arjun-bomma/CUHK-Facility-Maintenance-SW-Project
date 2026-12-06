module AuthenticationHelpers
  PASSWORD = "password123"

  def sign_in(user)
    post login_path, params: { email: user.email, password: PASSWORD }
    follow_redirect! if response.redirect?
  end

  def create_facility(**attrs)
    Facility.create!(attrs)
  end

  def create_user(**attrs)
    User.create!({ password: PASSWORD }.merge(attrs))
  end

  def create_request(**attrs)
    MaintenanceRequest.create!(attrs)
  end
end

RSpec.configure do |config|
  config.include AuthenticationHelpers
end
