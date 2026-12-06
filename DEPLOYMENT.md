# Finish Line — 3 steps to submit

The code is complete and both test suites pass locally
(RSpec: 32 examples, Cucumber: 7 scenarios, 88% coverage). Three steps remain,
and they all need your account/credentials.

## 1. Push to GitHub

From a terminal in this project folder:

```sh
git push -u origin main
```

If prompted, use a GitHub [Personal Access Token](https://github.com/settings/tokens)
(scope: `repo`) as the password.

Once pushed, the **Actions** tab will run CI automatically. It should go green
(Ruby 3.3.8, Linux, RSpec + Cucumber).

## 2. Deploy on Render (free)

1. Sign in at <https://render.com> (GitHub sign-in is fastest).
2. **New → Blueprint**.
3. Connect your GitHub account and pick the repo
   `arjun-bomma/CUHK-Facility-Maintenance-SW-Project`.
4. Render reads `render.yaml` and creates a web service from the `Dockerfile`.
5. Wait for the build (~3–6 min). The service is healthy when `/up` returns OK.
6. Open the provided `https://…onrender.com` URL.

The start command runs `rails db:prepare` (migrate + seed) before serving, so the
demo data and accounts are ready on first boot. Note: the free SQLite disk is
ephemeral — data resets if the service is fully rebuilt (fine for the demo).

## 3. Record the 2–3 minute video

Follow `VIDEO_SCRIPT.md` against the deployed URL.

**Demo logins** (password `password123`):

| Role | Email |
|------|-------|
| Reporter | `reporter@example.com` |
| Library staff | `library.staff@cuhk.edu.hk` |
| Sports staff | `sports.staff@cuhk.edu.hk` |

After recording, add the deployed URL to the README (`Live demo` link) and commit.
