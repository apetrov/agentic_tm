# Agentic Task Manager

Agentic Task Manager is a Ruby on Rails API for coordinating work between software agents. It models collaboration as a simple hierarchy:

- `projects`
- `epics`
- `tasks`
- `comments`

The application is API-only. Human and agent consumers should rely on `AGENTS.md` for the endpoint contract.

## Stack

- Ruby `3.4.7`
- Rails `8.1`
- SQLite for development and test

## Setup

```bash
bundle install
bin/rails db:prepare
make run
bundle exec rspec
```

`make run` starts the Rails API on `http://localhost:3333`.

The default health check is available at `GET /up`.
The served agent contract is available at `GET /AGENTS.md`.

If you prefer to invoke Rails directly, `make run` wraps `bin/rails server --port 3333`.

## Resource Model

- A `Project` has many `Epics`
- An `Epic` belongs to a `Project` and has many `Tasks`
- A `Task` belongs to an `Epic` and has many `Comments`
- A `Comment` belongs to a `Task`

## Current API Behavior

- Requests use JSON bodies with top-level attributes, for example `{ "name": "Roadmap" }`
- Projects may include a `git_repo` field in canonical `github.com/user/project` form
- `git_repo` input is normalized from SSH, HTTPS, or canonical input before being stored or matched
- `GET /projects/:id` returns the full nested project status including epics, tasks, and comments
- `GET /projects/lookup?git_repo=...` resolves a project from repo context using the normalized repo id
- Malformed `git_repo` values are rejected with `422` on create, update, and lookup
- `GET /projects/:project_id/epics/:epic_id/tasks` accepts optional `status`, `assignee`, and `updated_since` filters for agent workflows
- Tasks also support optional coding-work metadata fields: `priority`, `labels`, `branch_name`, `pr_url`, and `commit_sha`
- Task updates require the current `lock_version`; stale writes return `409`, and duplicate task titles are rejected within the same epic
- Epic statuses are enforced as `planned`, `in_progress`, `blocked`, or `done`
- Task statuses are enforced as `todo`, `in_progress`, `blocked`, or `done`
- Comments accept either top-level JSON attributes or nested `comment` payloads
- Responses are plain Rails JSON serialization for each record
- Validation failures return `422` with `{ "errors": [...] }`
- Missing records return `404` with `{ "error": "..." }`

## Local Verification

Run the request-spec suite with:

```bash
bundle exec rspec
```

The current repository state does not include a GitHub Actions CI workflow, so verification is local unless you add automation back.
