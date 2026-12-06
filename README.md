# CUHK Facility Maintenance

A multi-tenant software-as-a-service web application for reporting and tracking
facility maintenance issues across CUHK facilities. This is the **CSCI 3100
Course Project (Phase 2)** submission, implementing **Option D — Facility
Maintenance**.

- **Stack:** Ruby on Rails 8.1, Ruby 3.3.8, SQLite, RSpec, Cucumber, SimpleCov
- **Live demo:** *(deployment URL)*
- **CI status:** [![CI](https://github.com/arjun-bomma/CUHK-Facility-Maintenance-SW-Project/actions/workflows/ci.yml/badge.svg)](https://github.com/arjun-bomma/CUHK-Facility-Maintenance-SW-Project/actions)

## Team

- **Arjun Bomma** (1155284113) — solo project.

## Overview

Two roles use the system:

| Role | Capabilities |
|------|--------------|
| **Reporter** | Submit a maintenance request to any facility, track its status, edit it while still unassigned, and reopen their own resolved requests. |
| **Staff** | Belong to exactly one facility, see that facility's queue, assign requests to themselves, and resolve them with a mandatory resolution note. |

A request moves through the lifecycle
`reported → assigned → resolved → reopened → assigned → …`, and every transition
is recorded in an append-only audit log.

### Core user stories

1. As a **reporter**, I can submit a maintenance request (title, description,
   facility, priority) and track its status over time.
2. As a **staff** member, I can view my facility's queue, filter/search it,
   assign a request to myself, and resolve it with a note.
3. As a **reporter**, I can reopen my own resolved request if the fix was not
   satisfactory.

### Business rules (beyond CRUD)

1. **Mandatory resolution note** — a request can only be resolved with a
   resolution note of at least 10 characters.
2. **Facility-scoped authority** — staff can only assign/resolve requests that
   belong to their own facility (enforced in the model *and* the controller).
3. **Reporter-only reopen** — only the original reporter may reopen, and only
   from the `resolved` state.
4. **Immutable audit trail** — status changes are append-only and never
   editable or deletable.
5. **Organization isolation** — reporters see only their own requests; staff see
   only their facility's queue. Direct URL access to another tenant's record
   returns `404`.

## Security

- **Authentication** uses PBKDF2-SHA256 (210,000 iterations, per-user salt) via
  Ruby's standard `OpenSSL` library — no native `bcrypt` dependency.
- **Authorization** is enforced server-side in every controller action, not just
  in the view layer.

## Getting started

### Prerequisites

- Ruby **3.3.8** (see `.ruby-version`)
- Bundler

### Setup

```sh
git clone https://github.com/arjun-bomma/CUHK-Facility-Maintenance-SW-Project.git
cd CUHK-Facility-Maintenance-SW-Project
bundle install
bin/rails db:prepare
bin/rails db:seed
bin/rails server
```

Open <http://localhost:3000>.

### Demo accounts (password: `password123`)

| Role | Email | Facility |
|------|-------|----------|
| Reporter | `reporter@example.com` | — |
| Staff | `library.staff@cuhk.edu.hk` | University Library |
| Staff | `sports.staff@cuhk.edu.hk` | Sports Centre |

## Tests

```sh
# Unit + request specs
bundle exec rspec

# Acceptance (Cucumber)
bundle exec cucumber

# Everything (runs both suites)
bundle exec rake test
```

### Coverage

Coverage is measured with **SimpleCov** (enabled in `spec/rails_helper.rb`) and
the suite enforces **≥ 80% line coverage** for application code. After running
RSpec, open `coverage/index.html` to inspect the report.

## Test strategy

- **RSpec (unit + request):** model validations, the state machine and its
  failure paths (missing note, wrong facility, wrong actor, wrong state), and
  request specs that drive authorization, organization isolation, and direct
  URL access (expecting `403`/`404`).
- **Cucumber (acceptance):** the reporter submission/tracking workflow, the
  staff assign/resolve workflow, the "resolution note required" business rule,
  and cross-facility isolation from a user's point of view.

### One BDD iteration (TDD/BDD loop)

For the resolution-note rule we followed a red-green-refactor loop:

1. **Red** — wrote a failing Cucumber scenario
   `Resolution requires a sufficiently detailed note` and a failing RSpec
   example `rejects resolution without a long enough note`.
2. **Green** — implemented `MaintenanceRequest#resolve!` to reject notes shorter
   than 10 characters, and the controller guard that surfaces the error.
3. **Refactor** — extracted the transition logic into a single
   `transition` helper that every state change shares, so each transition always
   writes its audit row atomically.

## Deployment

The app is containerized (`Dockerfile`) and configured for Render
(`render.yaml`). On Render, "New + Blueprint" and point it at this repository;
the SQLite database lives on the instance's disk (suitable for a demo). The
`/up` endpoint serves as the health check.

## Limitations

- Single sign-in session per user; no email verification or password reset.
- No real-time notifications (e.g., email on assignment).
- SQLite is fine for a single-node demo; a multi-instance deployment would use
  PostgreSQL.
- Requests cannot be cancelled/closed without resolving them first.

## Versions

- Ruby 3.3.8
- Rails 8.1.4.1
- SQLite 3 (via `sqlite3` gem 2.10.x)
- RSpec 3.13 / rspec-rails 7.x, Cucumber 3.x / cucumber-rails 3.x, SimpleCov 0.22

## AI assistance disclosure

This project was developed with the assistance of an AI coding agent. The AI
helped scaffold the application structure, implement models/controllers/views,
draft the test suites, and troubleshoot the local toolchain (Ruby, native gem
compilation, and the Windows sandbox). All requirements, domain rules, and test
scenarios were reviewed and verified against the project specification by the
author, who remains responsible for the final submission.
