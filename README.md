# app-intelligence-api
![CI](https://github.com/Demontrick/app-intelligence-api/actions/workflows/ci.yml/badge.svg)
> Systems that work while you sleep, not ones that wake you up at 2am.

A Rails + Sidekiq + MongoDB API that ingests mobile app data and 
fans out AI-powered analysis across parallel background workers — 
with zero duplicate processing.

Built to solve real background worker scaling problems:
concurrent job processing without overloading resources,
idempotent execution, and priority queue management.

---

## The Problem

Processing large batches of app data concurrently is hard.
Workers step on each other. Jobs run twice. Databases get 
overloaded. Someone gets paged at 2am.

## The Solution

Three parallel Sidekiq workers — each throttled, each idempotent,
each AI-powered — process every app simultaneously across 
priority queues without interference.

---

## Stack

- Ruby on Rails 7 — API mode
- Sidekiq + sidekiq-throttled — concurrent job processing
- Redis — queue management + idempotency locks
- MongoDB — result persistence
- Claude API — AI inference inside workers
- RSpec — test coverage
- GitHub Actions — CI/CD

---

## How It Works
POST /api/v1/jobs
{ "app_ids": ["com.spotify.music", "com.netflix.mediaclient"] }

For each app, three workers fire in parallel:

| Worker | Queue | What it does |
|--------|-------|--------------|
| AnomalyDetectionWorker | critical | Detects install/revenue spikes |
| SentimentAnalysisWorker | default | Analyzes user review sentiment |
| CompetitiveSummaryWorker | bulk | Maps competitive positioning |

Each worker:
1. Acquires a Redis lock — duplicate jobs are silently skipped
2. Calls Claude API with a domain-specific prompt
3. Persists insight to MongoDB
4. Releases lock — retries automatically on failure

---

## Endpoints

POST   /api/v1/jobs              # Submit apps for processing
GET    /api/v1/jobs/:id/status   # Queue depth + worker health
GET    /api/v1/results/:app_id   # AI generated insights
GET    /health                   # Service health check

---

## Key Engineering Decisions

**Idempotency via Redis locks** — A job for the same app and 
worker type cannot run twice within 24 hours. Solves duplicate 
processing without complex deduplication logic.

**sidekiq-throttled** — Concurrency capped per worker type. 
Prevents worker fleet from overloading MongoDB — the exact 
failure mode that crashes systems at scale.

**Priority queues** — Critical (anomaly) runs first, bulk 
(competitive) runs last. Load stays predictable under pressure.

**Auto-retry with backoff** — Workers raise on failure. 
Sidekiq retries up to 5 times with exponential backoff. 
No manual intervention needed.

---

## Running Locally

```bash
# Start dependencies
redis-server
mongod

# Install gems
bundle install

# Start Rails
rails s

# Start Sidekiq
bundle exec sidekiq
```

---

## Running Tests

```bash
bundle exec rspec
```

---

## CI

GitHub Actions runs the full test suite on every push with
Redis and MongoDB service containers — no local Docker needed.
