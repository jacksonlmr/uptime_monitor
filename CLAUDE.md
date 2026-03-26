# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Description
Uptime Monitor is a web-application designed to allow users to input a URL, then a GET request will be executed to record basic information about the service such as the target URL, status (service running or not), response time, status code, and error messages (if recieved). 

## TDD
This project is following the procedures of Test Driven Development. This means the tests for any code that is going to be written should be written as failing tests before the actual code is written, with the exception of HTML code written for views. Any code that is written for the frontend does not need to have tests. 

## Commands

```bash
bin/setup              # Install dependencies and prepare database
bin/rails server       # Start dev server on port 3000
bin/rails test         # Run unit and integration tests
bin/rails test:system  # Run Capybara system tests
bin/rails test test/models/foo_test.rb  # Run a single test file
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

**Stack**: Rails 8.1.2 · PostgreSQL · Hotwire (Turbo + Stimulus) · Propshaft · ImportMap

**No Redis**: All async infrastructure is database-backed via the Solid* gems:
- **Solid Queue** — background jobs (runs inside Puma via `SOLID_QUEUE_IN_PUMA=true`)
- **Solid Cache** — Rails cache store
- **Solid Cable** — Action Cable adapter

**Production databases** are split across four PostgreSQL databases: primary, cache, queue, and cable (see `config/database.yml`).

**Deployment**: Kamal with Docker. The `Dockerfile` uses a multi-stage build targeting `linux/amd64`. Secrets come from `.kamal/secrets`. See `config/deploy.yml` for server/registry config.

**Frontend**: No Node/npm. JavaScript loaded via ImportMap. Stimulus controllers live in `app/javascript/controllers/`. Styles in `app/assets/stylesheets/`.

**Testing**: Minitest with parallel execution and fixtures. System tests use Capybara + Selenium. CI runs in GitHub Actions (`.github/workflows/ci.yml`) with jobs for security scanning, linting, unit tests, and system tests.

**Recurring jobs**: Defined in `config/recurring.yml`. Currently only clears finished Solid Queue jobs hourly.

**ApplicationController** restricts access to modern browsers (`allow_browser versions: :modern`) and calls `stale_when_importmap_changes`.

/file:.claude-on-rails/context.md
