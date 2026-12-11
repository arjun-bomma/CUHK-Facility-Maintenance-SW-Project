require "rails_helper"

RSpec.describe "Demo facility queues", type: :request do
  it "seeds repeatably and shows each staff login only its own tickets" do
    2.times { load Rails.root.join("db/seeds.rb") }
    expect([Facility.count, User.count, MaintenanceRequest.count, StatusChange.count]).to eq([6, 7, 8, 6])
    Facility.find_each do |facility|
      staff = facility.staff.sole
      sign_in staff
      get requests_path
      expect(response).to have_http_status(:ok)
      titles = Nokogiri::HTML(response.body).css("tbody a").map(&:text)
      expect(titles).not_to be_empty
      expect(titles).to match_array(facility.maintenance_requests.pluck(:title))
      delete logout_path
    end
  end
end
