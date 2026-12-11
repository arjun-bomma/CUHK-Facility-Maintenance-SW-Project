module MaintenanceWorld
  def facility_named(name)
    Facility.find_or_create_by!(code: name.parameterize.upcase) { |f| f.name = name }
  end

  def user_for(email, role:, facility: nil)
    User.find_or_initialize_by(email: email).tap do |u|
      u.name = email.split("@").first.titleize
      u.role = role
      u.facility = facility
      u.password = "password123"
      u.save!
    end
  end

  def request_named(title)
    MaintenanceRequest.find_by!(title: title)
  end

  def sign_in(email)
    visit "/login"
    fill_in "email", with: email
    fill_in "password", with: "password123"
    click_button "Sign in"
  end
end

World(MaintenanceWorld)

Given(/^facility "([^"]*)"$/) do |name|
  facility_named(name)
end

Given(/^a reporter "([^"]*)"$/) do |email|
  user_for(email, role: "reporter")
end

Given(/^a staff user "([^"]*)" at facility "([^"]*)"$/) do |email, facility_name|
  user_for(email, role: "staff", facility: facility_named(facility_name))
end

Given(/^a reported request "([^"]*)" for facility "([^"]*)"$/) do |title, facility_name|
  reporter = user_for("reporter@example.com", role: "reporter")
  MaintenanceRequest.create!(
    title: title, description: "A reported issue", priority: "medium",
    status: "reported", facility: facility_named(facility_name), reporter: reporter
  )
end

Given(/^an assigned request "([^"]*)" for facility "([^"]*)"$/) do |title, facility_name|
  facility = facility_named(facility_name)
  reporter = user_for("reporter@example.com", role: "reporter")
  staff = user_for("staff@example.com", role: "staff", facility: facility)
  req = MaintenanceRequest.create!(
    title: title, description: "An assigned issue", priority: "medium",
    status: "reported", facility: facility, reporter: reporter
  )
  req.assign!(staff)
end

Given(/^a resolved request "([^"]*)" for reporter "([^"]*)" at facility "([^"]*)"$/) do |title, reporter_email, facility_name|
  facility = facility_named(facility_name)
  reporter = user_for(reporter_email, role: "reporter")
  staff = user_for("staff@example.com", role: "staff", facility: facility)
  req = MaintenanceRequest.create!(
    title: title, description: "A resolved issue", priority: "medium",
    status: "reported", facility: facility, reporter: reporter
  )
  req.assign!(staff)
  req.resolve!(staff, "Issue fixed and verified by the team.")
end

When(/^"([^"]*)" signs in$/) do |email|
  sign_in(email)
end

When(/^they submit a request "([^"]*)" with priority "([^"]*)" at facility "([^"]*)"$/) do |title, priority, facility_name|
  visit "/requests/new"
  fill_in "Title", with: title
  select facility_name, from: "Facility"
  select priority.titleize, from: "Priority"
  fill_in "Description", with: "Detailed description of the problem."
  click_button "Submit request"
end

When(/^they assign the request "([^"]*)"$/) do |title|
  req = request_named(title)
  visit "/requests/#{req.id}"
  click_button "Assign to me"
end

When(/^they resolve the request "([^"]*)" with note "([^"]*)"$/) do |title, note|
  req = request_named(title)
  visit "/requests/#{req.id}"
  fill_in "Resolution note (min 10 characters)", with: note
  click_button "Resolve"
end

When(/^they try to resolve "([^"]*)" with note "([^"]*)"$/) do |title, note|
  req = request_named(title)
  visit "/requests/#{req.id}"
  fill_in "Resolution note (min 10 characters)", with: note
  click_button "Resolve"
end

When(/^they reopen the request "([^"]*)"$/) do |title|
  req = request_named(title)
  visit "/requests/#{req.id}"
  click_button "Reopen"
end

Then(/^the request "([^"]*)" has status "([^"]*)"$/) do |title, status|
  expect(request_named(title).status).to eq(status)
end

Then(/^the page shows "([^"]*)"$/) do |text|
  expect(page).to have_content(text)
end

Then(/^the page does not show "([^"]*)"$/) do |text|
  expect(page).not_to have_content(text)
end

Then(/^the page shows the "([^"]*)" badge$/) do |status|
  expect(page).to have_css(".badge--#{status}")
end

Then(/^they are told access is forbidden$/) do
  expect(page.status_code).to eq(403)
end

When("they filter for high priority reported library requests") do
  visit "/requests"
  select "University Library", from: "facility_id"
  select "High", from: "priority"
  select "Reported", from: "status"
  click_button "Filter"
end
