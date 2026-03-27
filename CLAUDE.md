# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Description
Uptime Monitor is a web-application where users add URLs to monitor. A background job periodically sends GET requests and records status, response time, HTTP status code, and error messages as `PingResult` records.

## Sandbox
Do not use `dangerouslyDisableSandbox: true` unless there is absolutely no other way to accomplish the task — meaning every sandboxed alternative has been exhausted.

## TDD
This project follows Test Driven Development. Write failing tests before implementing any non-view code. Frontend HTML/view code is exempt.

## Docker (local development)

```bash
docker compose up        # Build and start the app + postgres (db:prepare runs automatically)
docker compose down      # Stop containers
docker compose down -v   # Stop and delete volumes (wipes the database)
```

The `web` container mounts the repo at `/uptime_monitor`, so code changes reflect immediately without rebuilding. Postgres data persists in the `postgres` Docker volume between restarts.

## Commands

```bash
bin/setup              # Install dependencies and prepare database
bin/rails server       # Start dev server on port 3000
bin/rails test         # Run unit and integration tests
bin/rails test:system  # Run Capybara system tests
bin/rails test test/models/foo_test.rb     # Run a single test file
bin/rails test test/models/foo_test.rb:42  # Run a single test by line
bin/rails console      # Rails REPL
bin/ci                 # Run full CI suite locally (lint, security, tests)
```

Linting and security:
```bash
bundle exec rubocop             # Lint Ruby code (Rails Omakase style)
bundle exec rubocop -a          # Auto-correct offenses
bundle exec brakeman            # Static security analysis
bundle exec bundler-audit       # Check gems for known CVEs
bin/importmap audit             # Audit JS dependencies
```

Database:
```bash
bin/rails db:prepare            # Create and migrate DB (safe to re-run)
bin/rails db:migrate
bin/rails db:seed:replant       # Reset and reseed (destructive)
```

## Architecture

**Stack**: Rails 8.1.2 · Ruby 3.4.9 · PostgreSQL · Hotwire (Turbo + Stimulus) · Propshaft · ImportMap

**No Redis**: All async infrastructure is database-backed via the Solid* gems:
- **Solid Queue** — background jobs (runs inside Puma via `SOLID_QUEUE_IN_PUMA=true`)
- **Solid Cache** — Rails cache store
- **Solid Cable** — Action Cable adapter

**Production databases** are split across four PostgreSQL databases: primary, cache, queue, and cable (see `config/database.yml`).

**Deployment**: Kamal with Docker. Secrets come from `.kamal/secrets`. See `config/deploy.yml` for server/registry config.

**Frontend**: No Node/npm. JavaScript via ImportMap. Stimulus controllers in `app/javascript/controllers/`. Styles in `app/assets/stylesheets/`.

**Recurring jobs**: Defined in `config/recurring.yml`. Currently only clears finished Solid Queue jobs hourly.

## Domain Model

```
User
 ├── has_many :sessions            # Login sessions
 ├── has_many :server_monitors     # URLs being actively monitored
 └── has_many :ping_results        # All HTTP check records
      └── belongs_to :server_monitor (optional)  # nil for manual pings
```

`ServerMonitor` tracks a URL with `active` (boolean) and `interval_minutes` (default 5). Each monitor has a unique `(user_id, target_url)` constraint.

`PingResult` stores the outcome of each HTTP check: `status` (boolean up/down), `response_time_ms`, `http_status_code`, `error_message`. `server_monitor_id` is nullable — monitor pings set it, standalone pings don't.

## Monitoring Flow

`ServerMonitor#start!` activates the monitor and enqueues `MonitorPingJob`. The job:
1. Reloads the monitor to check current `active` state
2. Calls `ServerPingService` to perform the HTTP GET and create a `PingResult`
3. Re-enqueues itself with a delay of `interval_minutes.minutes` if still active

`ServerMonitor#stop!` sets `active: false`. The job detects this on its next execution and stops re-enqueueing.

`ServerPingService` is the single point for HTTP execution. It accepts an injectable `http:` parameter (defaults to `Net::HTTP`) to enable testing without real network calls. It handles 8+ network error types, benchmarks response time, and always creates a `PingResult` record (even on failure).

## Authentication

Uses Rails 8 native authentication (no Devise). Key files: `app/models/current.rb`, `app/controllers/concerns/authentication.rb`.

- `Current.user` / `Current.session` are thread-local via `ActiveSupport::CurrentAttributes`
- Sessions stored in the `sessions` table; session ID kept in a signed permanent httponly cookie
- `require_authentication` before_action is applied in `ApplicationController` by default
- Controllers can opt out with `allow_unauthenticated_access` or restrict with `unauthenticated_access_only`
- Authorization is enforced by scoping queries through `Current.user` (e.g., `Current.user.server_monitors.find(id)` returns 404 for cross-user access)
- Password reset uses Rails 7.1+ signed tokens via `User.find_by_password_reset_token!`

## Testing

Test helpers are in `test/test_helpers/`. `SessionTestHelper` is auto-included into `ActionDispatch::IntegrationTest` and provides:
- `sign_in_as(user)` — creates a session, sets `Current.session`, and signs the cookie
- `sign_out` — destroys the session and clears the cookie

For `ServerPingService` tests, pass a fake HTTP class via the `http:` keyword argument instead of hitting real servers.

## Stimulus Controllers

- **`response_time_chart`** — filters and re-renders a Chartkick chart based on a time-window slider; reads `allResults` and `endTime` values, maps to chart data for the selected hour range
- **`expand`** — lazy-loads a Turbo Frame when expanded (sets `src` on expand, clears on collapse)
- **`popup`** — toggles a hidden panel; closes when clicking outside the element
