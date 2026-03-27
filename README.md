# Uptime Monitor

A web app for monitoring URLs. Add a URL and a background job periodically pings it, recording status, response time, and HTTP status codes.

## Running with Docker

**Requirements:** Docker and Docker Compose

```bash
docker compose up
```

Visit `http://localhost:3000`, create an account, and start adding monitors. The database is created and migrated automatically on startup.

To stop and remove containers:

```bash
docker compose down
```

---

## Running Locally

**Requirements:**

- Ruby 3.4.9
- PostgreSQL

## Setup

```bash
bin/setup
```

## Running

```bash
bin/rails server
```

Visit `http://localhost:3000`, create an account, and start adding monitors.

## Tests

```bash
bin/rails test          # Unit and integration tests
```
