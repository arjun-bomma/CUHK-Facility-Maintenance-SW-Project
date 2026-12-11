require "rails_helper"

RSpec.describe "Requests authorization", type: :request do
  let(:library) { Facility.create!(name: "Library", code: "LIB") }
  let(:sports)  { Facility.create!(name: "Sports", code: "SPO") }
  let(:alice)       { create_user(name: "Alice", email: "alice@example.com", role: "reporter") }
  let(:bob)         { create_user(name: "Bob", email: "bob@example.com", role: "reporter") }
  let(:lib_staff)   { create_user(name: "Lib Staff", email: "libstaff@example.com", role: "staff", facility: library) }
  let(:sports_staff){ create_user(name: "Spo Staff", email: "spostaff@example.com", role: "staff", facility: sports) }

  describe "direct requests" do
    let!(:ticket) { create_request(title: "Keypad", description: "Broken", facility: library, reporter: alice) }

    it "rejects forged ownership, assignment and state on edit and reports invalid input" do
      sign_in alice
      sports # Create the second facility before rendering the form.
      get edit_request_path(ticket)
      expect(response.body).to include("Sports")
      patch request_path(ticket), params: { maintenance_request: { title: "" } }
      expect(response).to have_http_status(422)
      expect(response.body).to include("Title")
      patch request_path(ticket), params: { maintenance_request: {
        title: "New keypad", reporter_id: bob.id, status: "assigned", assignee_id: lib_staff.id
      } }
      expect(ticket.reload.attributes.values_at("title", "reporter_id", "status", "assignee_id"))
        .to eq(["New keypad", alice.id, "reported", nil])
      ticket.assign!(lib_staff)
      patch request_path(ticket), params: { maintenance_request: { facility_id: sports.id } }
      expect(response).to have_http_status(403)
      expect(ticket.reload.facility).to eq(library)
    end

    it "rejects foreign queues and resolution even with forged filters" do
      ticket.assign!(lib_staff)
      sign_in sports_staff
      get facility_path(sports)
      expect(response).to have_http_status(200)
      get facility_path(library)
      expect(response).to have_http_status(404)
      get requests_path, params: { facility_id: library.id, q: "Keypad" }
      expect(response.body).not_to include("Keypad</a>")
      post resolve_request_path(ticket), params: { resolution_note: "Replaced keypad" }
      expect(response).to have_http_status(404)
      expect(ticket.reload.status).to eq("assigned")
      expect(ticket.status_changes.count).to eq(1)
    end

    it "denies another reporter a resolved ticket and requires login after logout" do
      ticket.assign!(lib_staff)
      ticket.resolve!(lib_staff, "Replaced keypad")
      sign_in bob
      post reopen_request_path(ticket)
      expect(response).to have_http_status(404)
      delete logout_path
      post reopen_request_path(ticket)
      expect(response).to redirect_to(login_path)
      expect(ticket.reload.status).to eq("resolved")
    end
  end

  describe "authentication" do
    it "redirects anonymous users to the login page" do
      get requests_path
      expect(response).to redirect_to(login_path)
    end

    it "signs in with valid credentials" do
      post login_path, params: { email: alice.email, password: "password123" }
      expect(response).to redirect_to(root_path)
    end

    it "rejects invalid credentials" do
      post login_path, params: { email: alice.email, password: "wrong" }
      expect(response).to have_http_status(:unprocessable_content)
    end
  end

  describe "organization isolation" do
    it "does not reveal another facility's request to a staff member (404)" do
      other = create_request(title: "Other facility", description: "x", priority: "low",
                             status: "reported", facility: sports, reporter: alice)
      sign_in lib_staff
      get request_path(other)
      expect(response).to have_http_status(:not_found)
    end

    it "does not reveal another reporter's request (404)" do
      alice_req = create_request(title: "Alice's", description: "x", priority: "low",
                                 status: "reported", facility: library, reporter: alice)
      sign_in bob
      get request_path(alice_req)
      expect(response).to have_http_status(:not_found)
    end

    it "scopes the index to the staff member's facility" do
      create_request(title: "Library issue", description: "x", priority: "low",
                     status: "reported", facility: library, reporter: alice)
      create_request(title: "Sports issue", description: "x", priority: "low",
                     status: "reported", facility: sports, reporter: alice)
      sign_in lib_staff
      get requests_path
      expect(response.body).to include("Library issue")
      expect(response.body).not_to include("Sports issue")
    end
  end

  describe "staff workflow" do
    it "assigns and resolves a request within the facility" do
      req = create_request(title: "Broken lift", description: "x", priority: "high",
                           status: "reported", facility: library, reporter: alice)
      sign_in lib_staff

      post assign_request_path(req)
      expect(req.reload.status).to eq("assigned")
      expect(req.assignee).to eq(lib_staff)

      post resolve_request_path(req), params: { resolution_note: "Fixed the lift completely" }
      expect(req.reload.status).to eq("resolved")
    end

    it "blocks a staff member from assigning in another facility (404)" do
      req = create_request(title: "Broken lift", description: "x", priority: "high",
                           status: "reported", facility: library, reporter: alice)
      sign_in sports_staff
      post assign_request_path(req)
      expect(response).to have_http_status(:not_found)
      expect(req.reload.status).to eq("reported")
    end

    it "blocks resolution without a valid note" do
      req = create_request(title: "Broken lift", description: "x", priority: "high",
                           status: "assigned", facility: library, reporter: alice, assignee: lib_staff)
      sign_in lib_staff
      post resolve_request_path(req), params: { resolution_note: "short" }
      expect(req.reload.status).to eq("assigned")
    end
  end

  describe "reporter workflow" do
    it "lets a reporter submit a request" do
      sign_in alice
      post requests_path, params: { maintenance_request: {
        title: "Leaking pipe", description: "Pipe leaks in the hall", priority: "high", facility_id: library.id
      } }
      req = MaintenanceRequest.order(:created_at).last
      expect(req.status).to eq("reported")
      expect(req.reporter).to eq(alice)
      expect(req.facility).to eq(library)
    end

    it "lets a reporter reopen their own resolved request" do
      req = create_request(title: "Broken lift", description: "x", priority: "high",
                           status: "resolved", facility: library, reporter: alice,
                           assignee: lib_staff, resolution_note: "Fixed it completely")
      sign_in alice
      post reopen_request_path(req)
      expect(req.reload.status).to eq("reopened")
    end

    it "forbids a reporter from resolving a request (403)" do
      req = create_request(title: "Broken lift", description: "x", priority: "high",
                           status: "assigned", facility: library, reporter: alice, assignee: lib_staff)
      sign_in alice
      post resolve_request_path(req), params: { resolution_note: "Fixed it completely" }
      expect(response).to have_http_status(:forbidden)
    end

    it "forbids a reporter from accessing the facilities queue (redirect)" do
      sign_in alice
      get facility_path(library)
      expect(response).to redirect_to(root_path)
    end
  end

  describe "search and filter" do
    before do
      sign_in alice
      create_request(title: "Open issue", description: "x", priority: "low",
                     status: "reported", facility: library, reporter: alice)
      create_request(title: "Done issue", description: "x", priority: "low",
                     status: "resolved", facility: library, reporter: alice,
                     resolution_note: "Fixed it completely")
    end

    it "filters personal requests by facility" do
      create_request(title: "Gym noise", description: "x", priority: "low", facility: sports, reporter: alice)
      get requests_path, params: { facility_id: library.id }
      expect(response.body).to include("Open issue")
      expect(response.body).not_to include("Gym noise")
    end

    it "filters by status" do
      get requests_path, params: { status: "resolved" }
      expect(response.body).to include("Done issue")
      expect(response.body).not_to include("Open issue")
    end

    it "searches by keyword" do
      get requests_path, params: { q: "Open" }
      expect(response.body).to include("Open issue")
      expect(response.body).not_to include("Done issue")
    end
  end
end
