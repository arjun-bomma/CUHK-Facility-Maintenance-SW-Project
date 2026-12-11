require "rails_helper"

RSpec.describe MaintenanceRequest, type: :model do
  let(:library) { Facility.create!(name: "Library", code: "LIB") }
  let(:sports)  { Facility.create!(name: "Sports", code: "SPO") }
  let(:reporter)     { User.create!(name: "Rep", email: "rep@example.com", role: "reporter", password: "password123") }
  let(:lib_staff)    { User.create!(name: "Lib", email: "lib@example.com", role: "staff", facility: library, password: "password123") }
  let(:sports_staff) { User.create!(name: "Spo", email: "spo@example.com", role: "staff", facility: sports, password: "password123") }

  def build_request(overrides = {})
    MaintenanceRequest.new({
      title: "Broken light",
      description: "The light is out",
      priority: "medium",
      status: "reported",
      facility: library,
      reporter: reporter
    }.merge(overrides))
  end

  describe "validations" do
    it "requires title, description, facility and reporter" do
      req = MaintenanceRequest.new
      expect(req).not_to be_valid
      %i[title description facility reporter].each do |attr|
        expect(req.errors[attr]).to be_present
      end
    end

    it "requires a resolution note when resolved" do
      req = build_request(status: "resolved", resolution_note: nil)
      expect(req).not_to be_valid
      expect(req.errors[:resolution_note]).to be_present
    end

    it "rejects an unknown status or priority" do
      expect(build_request(status: "bogus")).not_to be_valid
      expect(build_request(priority: "urgent")).not_to be_valid
    end
  end

  describe "state machine" do
    it "rejects stale work without duplicating history" do
      req = build_request
      req.save!
      stale = described_class.find(req.id)
      expect(req.assign!(lib_staff)).to be(true)
      expect(stale.assign!(lib_staff)).to be(false)
      expect(req.status_changes.count).to eq(1)
    end

    it "protects stored history and disallows direct state updates" do
      req = build_request
      req.save!
      expect(req.update(status: "assigned")).to be(false)
      req.reload.assign!(lib_staff)
      row = req.status_changes.first
      expect { row.update!(note: "tampered") }.to raise_error(ActiveRecord::ReadOnlyRecord)
      expect { row.destroy! }.to raise_error(ActiveRecord::ReadOnlyRecord)
      expect(req.destroy).to be(false)
    end

    it "checks facility, trims notes and retains the original fix after reassignment" do
      req = build_request
      req.save!
      req.assign!(lib_staff)
      expect(req.resolve!(sports_staff, "Fixed it thoroughly")).to be(false)
      [nil, "    123456789  ", ["long enough"]].each do |note|
        expect(req.resolve!(lib_staff, note)).to be(false)
      end
      expect(req.resolve!(lib_staff, "  New fixture  ")).to be(true)
      expect(req.reopen!(reporter)).to be(true)
      expect(req.reload.assignee).to be_nil
      expect(req.assign!(lib_staff)).to be(true)
      expect(req.status_changes.pluck(:to_status)).to eq(%w[assigned resolved reopened assigned])
      expect(req.status_changes.find_by!(to_status: "resolved").note).to eq("New fixture")
    end

    it "assigns a reported request to a same-facility staff member" do
      req = build_request
      req.save!
      expect(req.assign!(lib_staff)).to be(true)
      expect(req.reload.status).to eq("assigned")
      expect(req.assignee).to eq(lib_staff)
      expect(req.status_changes.map(&:to_status)).to eq(["assigned"])
    end

    it "rejects assignment by a staff member of another facility" do
      req = build_request
      req.save!
      expect(req.assign!(sports_staff)).to be(false)
      expect(req.reload.status).to eq("reported")
      expect(req.status_changes.count).to eq(0)
    end

    it "resolves an assigned request and records the note" do
      req = build_request
      req.save!
      req.assign!(lib_staff)
      expect(req.resolve!(lib_staff, "Replaced the bulb")).to be(true)
      expect(req.reload.status).to eq("resolved")
      expect(req.resolution_note).to eq("Replaced the bulb")
      expect(req.resolved_by).to eq(lib_staff)
    end

    it "rejects resolution without a long enough note" do
      req = build_request
      req.save!
      req.assign!(lib_staff)
      expect(req.resolve!(lib_staff, "short")).to be(false)
      expect(req.reload.status).to eq("assigned")
    end

    it "rejects resolving an unassigned request" do
      req = build_request
      req.save!
      expect(req.resolve!(lib_staff, "Fixed it completely")).to be(false)
    end

    it "lets the reporting user reopen their resolved request" do
      req = build_request
      req.save!
      req.assign!(lib_staff)
      req.resolve!(lib_staff, "Fixed the issue completely")
      expect(req.reopen!(reporter)).to be(true)
      expect(req.reload.status).to eq("reopened")
      expect(req.resolution_note).to be_nil
      expect(req.resolved_by).to be_nil
    end

    it "rejects reopening by a different user or from a non-resolved state" do
      other = User.create!(name: "O", email: "o@example.com", role: "reporter", password: "password123")
      req = build_request
      req.save!
      expect(req.reopen!(other)).to be(false)
      expect(req.reopen!(reporter)).to be(false)
    end

    it "records an immutable audit trail across the full lifecycle" do
      req = build_request
      req.save!
      req.assign!(lib_staff)
      req.resolve!(lib_staff, "Fixed the issue completely")
      req.reopen!(reporter)
      expect(req.reload.status_changes.map { |c| [c.from_status, c.to_status] }).to eq(
        [%w[reported assigned], %w[assigned resolved], %w[resolved reopened]]
      )
    end
  end
end
