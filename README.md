# Uptime Monitor

A web app for monitoring URLs. Add a URL and a background job periodically pings it, recording status, response time, and HTTP status codes.

## Requirements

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
