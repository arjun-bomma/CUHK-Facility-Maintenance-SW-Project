# Seed six facilities, demo users and requests in every lifecycle state.
# Original demo accounts (password: "password123"):
#   reporter@example.com        (reporter)
#   library.staff@cuhk.edu.hk   (staff, University Library)
#   sports.staff@cuhk.edu.hk    (staff, Sports Centre)

puts "Seeding facilities..."
library = Facility.find_or_create_by!(code: "LIB") do |f|
  f.name = "University Library"
  f.description = "Main library building and study spaces."
end

sports = Facility.find_or_create_by!(code: "SPO") do |f|
  f.name = "Sports Centre"
  f.description = "Gym, courts, and swimming pool."
end

puts "Seeding users..."
def seed_user(email:, name:, role:, facility: nil)
  u = User.find_or_initialize_by(email: email)
  return u if u.persisted?

  u.name = name
  u.role = role
  u.facility = facility
  u.password = "password123"
  u.save!
  u
end

reporter = seed_user(email: "reporter@example.com", name: "Alex Student", role: "reporter")
lib_staff = seed_user(email: "library.staff@cuhk.edu.hk", name: "Sam Lee", role: "staff", facility: library)
spo_staff = seed_user(email: "sports.staff@cuhk.edu.hk", name: "Jo Chan", role: "staff", facility: sports)

puts "Seeding requests..."

# Build a request and walk it through the real state machine so the audit trail is realistic.
def seed_request(reporter:, facility:, title:, description:, priority:, assignee: nil, resolve: false, reopen: false)
  existing = MaintenanceRequest.find_by(reporter: reporter, facility: facility, title: title)
  return existing if existing

  req = MaintenanceRequest.new(
    reporter: reporter, facility: facility, title: title,
    description: description, priority: priority, status: "reported"
  )
  req.save!
  raise "Assignment failed" if assignee && !req.assign!(assignee)
  if resolve
    raise "Resolution failed" unless req.resolve!(assignee, "Issue inspected and fixed by the facilities team.")
  end
  raise "Reopen failed" if reopen && !req.reopen!(reporter)
  req
end

seed_request(
  reporter: reporter, facility: library,
  title: "Leaky ceiling on 4th floor",
  description: "Water is dripping from the ceiling near the quiet study area.",
  priority: "high"
)

seed_request(
  reporter: reporter, facility: library,
  title: "Broken self-checkout machine",
  description: "The self-checkout kiosk near the entrance keeps rebooting.",
  priority: "medium", assignee: lib_staff
)

seed_request(
  reporter: reporter, facility: sports,
  title: "Gym air conditioning not working",
  description: "AC in the main gym is blowing warm air during peak hours.",
  priority: "high", assignee: spo_staff, resolve: true
)

seed_request(
  reporter: reporter, facility: library,
  title: "Flickering lights in the stairwell",
  description: "The stairwell lights flicker every few seconds after dark.",
  priority: "low", assignee: lib_staff, resolve: true, reopen: true
)

# Keep the original accounts and request IDs stable on existing installations.
[
  ["LSK", "Lee Shau Kee Building", "lsk", "Jamie Wong", "Projector loses signal", "The projector in lecture room 2 goes blank every five minutes.", "medium"],
  ["SCI", "Science Centre", "science", "Taylor Ho", "Cooling failure in teaching lab", "The air conditioner in lab 3 blows warm air even at the lowest setting.", "high"],
  ["BFC", "Benjamin Franklin Centre", "bfc", "Morgan Lau", "Loose table in the dining area", "The table beside the west entrance wobbles when used.", "low"],
  ["ENG", "Engineering Building", "engineering", "Casey Lam", "Study room door sticks", "The door to study room 204 catches on the floor when opened.", "medium"]
].each do |code, name, prefix, staff_name, title, description, priority|
  facility = Facility.find_or_create_by!(code: code) { |f| f.name = name }
  seed_user(email: "#{prefix}.staff@example.com", name: staff_name, role: "staff", facility: facility)
  seed_request(reporter: reporter, facility: facility, title: title, description: description, priority: priority)
end

puts "Seed complete."
