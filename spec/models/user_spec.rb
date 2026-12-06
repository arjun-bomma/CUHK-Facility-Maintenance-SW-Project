require "rails_helper"

RSpec.describe User, type: :model do
  let(:facility) { Facility.create!(name: "Library", code: "LIB") }

  describe "validations" do
    it "requires name, email, role and password" do
      user = User.new
      expect(user).not_to be_valid
      expect(user.errors[:name]).to be_present
      expect(user.errors[:email]).to be_present
      expect(user.errors[:role]).to be_present
      expect(user.errors[:password]).to be_present
    end

    it "enforces unique emails case-insensitively" do
      User.create!(name: "A", email: "a@example.com", role: "reporter", password: "password123")
      dup = User.new(name: "B", email: "A@EXAMPLE.COM", role: "reporter", password: "password123")
      expect(dup).not_to be_valid
      expect(dup.errors[:email]).to be_present
    end

    it "requires staff to belong to a facility" do
      user = User.new(name: "S", email: "s@example.com", role: "staff", password: "password123")
      expect(user).not_to be_valid
      expect(user.errors[:facility]).to be_present
    end

    it "forbids reporters from having a facility" do
      user = User.new(name: "R", email: "r@example.com", role: "reporter", facility: facility, password: "password123")
      expect(user).not_to be_valid
      expect(user.errors[:facility]).to be_present
    end

    it "requires role to be reporter or staff" do
      user = User.new(name: "X", email: "x@example.com", role: "admin", password: "password123")
      expect(user).not_to be_valid
      expect(user.errors[:role]).to be_present
    end
  end

  describe "password authentication" do
    it "hashes the password and authenticates correctly" do
      user = User.create!(name: "A", email: "a@example.com", role: "reporter", password: "correcthorse")
      expect(user.password_digest).not_to eq("correcthorse")
      expect(user.password_digest).to start_with("pbkdf2-sha256$")
      expect(user.authenticate("correcthorse")).to be(true)
      expect(user.authenticate("wrongpassword")).to be(false)
      expect(user.authenticate(nil)).to be(false)
    end
  end
end
