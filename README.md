# CUHK Facility Maintenance

CSCI 3100 Fall 2026 · Option D · Arjun Bomma (solo)

Unofficial course demonstration. Use fictional data only.

- [Source repository](https://github.com/arjun-bomma/CUHK-Facility-Maintenance-SW-Project)
- [Open the live course demo](https://cuhk-facility-maintenance.onrender.com/login) on Render Free. The first request after inactivity may take a minute. Demo changes may reset when the instance restarts.
- [Final grading SHA and exact CI run](https://github.com/arjun-bomma/CUHK-Facility-Maintenance-SW-Project/blob/main/README.md#submission-evidence). The [cleaned code passed CI](https://github.com/arjun-bomma/CUHK-Facility-Maintenance-SW-Project/actions/runs/48786143465). Only documentation, comments and whitespace changed after recording.
- [Passing GitHub Actions run for the demonstrated application](https://github.com/arjun-bomma/CUHK-Facility-Maintenance-SW-Project/actions/runs/48782764510) at commit `a4ac3b5d7375d88633d7fb77221c992b32e3cf29`. RSpec, Cucumber and coverage upload passed.

## What to try

1. As a reporter, submit a title, description, priority and facility. Track only your own reports. Combine facility, priority, status and keyword filters. Edit only in the reported state.
2. As Library staff, find the request in your facility queue and assign it to yourself. Try resolving with “short”. The request stays assigned. Supply at least ten characters after trimming. Any staff member of that facility may resolve an assigned request.
3. As the original reporter, reopen a resolved issue. The old note remains in history, the assignee clears and staff can assign it again. Try the Library ticket URL as Sports staff to see a 404.

## Local setup

Use Ruby 3.3.8, Bundler 2.5.22 and native build tools (RubyInstaller with Devkit on Windows, or build-essential and libyaml-dev on Ubuntu). Rails components 8.1.4.1, Puma 6.6.1 and sqlite3 gem 2.10.2 are locked in [Gemfile.lock](Gemfile.lock). Start with RAILS_ENV and DATABASE_URL unset.

~~~sh
git clone https://github.com/arjun-bomma/CUHK-Facility-Maintenance-SW-Project.git
cd CUHK-Facility-Maintenance-SW-Project
bundle install
bundle exec ruby bin/rails db:prepare
bundle exec ruby bin/rails db:seed
bundle exec ruby bin/rails server
~~~

Open <http://localhost:3000>. For an existing checkout run db:prepare before starting to apply the lock_version migration. On Windows, if strscan.so is locked, run `bundle check` to see if the dependencies are already available. Use a clean Ruby environment if dependencies are missing.

### Fictional demo logins

All seven accounts use the demo password `password123`.

| Role | Email | Access |
| --- | --- | --- |
| Reporter | reporter@example.com | Own reports across facilities |
| Staff | library.staff@cuhk.edu.hk | University Library |
| Staff | sports.staff@cuhk.edu.hk | Sports Centre |
| Staff | lsk.staff@example.com | Lee Shau Kee Building |
| Staff | science.staff@example.com | Science Centre |
| Staff | bfc.staff@example.com | Benjamin Franklin Centre |
| Staff | engineering.staff@example.com | Engineering Building |

Fresh seeds create six facilities, seven accounts, eight tickets spanning all four states and six changes. Repeating the seed skips existing emails and matching reporter/facility/title combinations. It does not reset progress or passwords.

## Tests and evidence

In a separate terminal set `$env:RAILS_ENV = 'test'` in PowerShell or `export RAILS_ENV=test` on Linux/macOS. Use the separate test database without seeds. Run these sequentially to avoid SQLite writer contention.

~~~sh
bundle exec ruby bin/rails db:migrate
bundle exec rspec
bundle exec cucumber --publish-quiet
~~~

Local Windows run on a fresh test database with the frozen bundle
- RSpec Core 3.13.7 — **40 examples, 0 failures**.
- Cucumber 9.2.1 with cucumber-rails 3.1.1 and Capybara Rack::Test — **8 scenarios, 78 steps passed**.
- RSpec alone — **95.56% line coverage (237/248)**. [SimpleCov 0.22 configuration](spec/rails_helper.rb) starts before Rails, tracks all 11 Ruby files under `app/**/*.rb` including unloaded files, and enforces 80%. Open `coverage/index.html` after RSpec. This excludes ERB, CSS, configuration and acceptance execution.

| Rule | Evidence |
| --- | --- |
| Submission, filtering and reopen | [Reporter acceptance](features/reporter_workflow.feature) |
| Assignment and mandatory note | [Staff acceptance](features/staff_workflow.feature) |
| Separate facilities and reporters | [Access scenarios](features/permissions.feature) |
| Login, logout, forged fields and direct requests | [Request tests](spec/requests/requests_authorization_spec.rb) |
| Transitions, stale writes and audit protection | [Model tests](spec/models/maintenance_request_spec.rb) |

### Test-first iteration during final review

A reporter with issues in multiple buildings needs to isolate one facility.
The new example `filters personal requests by facility` failed before implementation
(seed 3922, one example, one failure). Selecting the Library still returned “Gym noise”.
The fix adds a dashboard selector and chains the model's by_facility filter onto the
already authorized relation in RequestsController. The next full run passed all 33
examples at that stage. A subsequent Cucumber scenario combines facility, priority
and status. This is the observed review iteration. Earlier test-writing order is unverified.

## Architecture and limits

Rails MVC controllers enforce login and scope each record to its reporter or staff facility. Passwords use salted PBKDF2-HMAC-SHA256. MaintenanceRequest checks actor and state, uses optimistic locking and writes a transition and its history in one transaction. The timeline starts with creation and displays actor, time and any resolution note. Persisted StatusChange records are read-only through ordinary model updates and destroys. Privileged SQL and bulk writes can bypass application controls.

The proposal anticipated PostgreSQL. This implementation uses SQLite, permitted by the specification, for one demo instance. PostgreSQL is unconfigured. Data persists locally under storage. Ephemeral cloud storage can reset on restart or redeploy. Shared demo credentials, no account recovery, no notifications and no rate limiting make this unsuitable for real reports. See [deployment checks](DEPLOYMENT.md) and [video script](VIDEO_SCRIPT.md).

## Credits and assistance

The application uses Rails conventions, Ruby OpenSSL, SQLite, Puma, RSpec, Cucumber, Capybara, Database Cleaner and SimpleCov. See the [Gemfile](Gemfile) and lockfile for dependencies. CI uses actions/checkout, ruby/setup-ruby and actions/upload-artifact.

DeepSeek assisted with initial application development. OpenAI Codex reviewed the specification and implementation, added filters and workflow safeguards, revised the UI, tests, seeds and CI/deployment configuration, ran local checks and assisted with documentation and the video script. Codex also assembled the demo from local browser captures with Microsoft David text-to-speech narration. The author is responsible for originality, correctness and submission.

## Submission evidence

Grading revision [141ddba9a7aa3b6b421318eb113ea267184cf279](https://github.com/arjun-bomma/CUHK-Facility-Maintenance-SW-Project/commit/141ddba9a7aa3b6b421318eb113ea267184cf279) · [Passing GitHub Actions run](https://github.com/arjun-bomma/CUHK-Facility-Maintenance-SW-Project/actions/runs/48786390541).
