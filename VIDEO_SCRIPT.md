# Demo Video Script (target 2–3 minutes)

**Setup before recording:** log in to the deployed app with a clean browser
profile. Have the three demo accounts ready (password `password123`):

- Reporter: `reporter@example.com`
- Library staff: `library.staff@cuhk.edu.hk`
- Sports staff: `sports.staff@cuhk.edu.hk`

---

## 1. Intro (0:00–0:15)

> "This is my CSCI 3100 course project — a multi-tenant Facility Maintenance
> app built with Ruby on Rails. Students and staff can report broken facilities,
> and each facility's maintenance team can triage and resolve them."

## 2. Reporter submits a request (0:15–0:45)

1. Sign in as `reporter@example.com`.
2. Click **New request**.
3. Fill: title "Leaking pipe in the washroom", facility "University Library",
   priority "High", description.
4. Submit → show the request page with the **reported** badge.

## 3. Reporter tracks + can't resolve (0:45–1:05)

1. Show **My Requests** list (only this reporter's own requests).
2. Open the request → point out there is **no resolve button** for a reporter
   (staff-only action).

## 4. Staff assigns + resolves (1:05–1:45)

1. Sign out, sign in as `library.staff@cuhk.edu.hk`.
2. Show the **University Library Queue** (only Library requests — isolation).
3. Open the "Leaking pipe" request → click **Assign to me** → status **assigned**.
4. Type a resolution note and click **Resolve** → status **resolved**.
5. Scroll to **Status history** and show the audit trail
   (`reported → assigned → resolved`).

## 5. Business rule: note required (1:45–2:00)

1. Open another assigned request and try to resolve with a one-word note.
2. Show that it stays **assigned** (mandatory ≥10-character note).

## 6. Reopen (2:00–2:20)

1. Sign out, sign in as `reporter@example.com`.
2. Open the "Leaking pipe" request → click **Reopen** → status **reopened**.

## 7. Isolation demo (2:20–2:40)

1. Sign in as `sports.staff@cuhk.edu.hk`.
2. Show the **Sports Centre** queue — no Library requests appear.
3. (Optional) try opening a Library request URL directly → **404**.

## 8. Wrap-up (2:40–3:00)

> "The app enforces role-based access control and facility-level isolation
> server-side, tracks the full request lifecycle with an immutable audit trail,
> and is covered by RSpec and Cucumber test suites with an 80% coverage gate."
