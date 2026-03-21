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

The default health check is available at `GET /up`.

If you prefer to invoke Rails directly, `make run` wraps `bin/rails server --port 3333`.
Run the test suite with `bundle exec rspec`.

## Resource Model

- A `Project` has many `Epics`
- An `Epic` belongs to a `Project` and has many `Tasks`
- A `Task` belongs to an `Epic` and has many `Comments`
- A `Comment` belongs to a `Task`

## Development Notes

- Requests use JSON bodies with top-level attributes, for example `{ "name": "Roadmap" }`
- Projects may include a `git_repo` field in canonical `github.com/user/project` form so agents can resolve the right coordination space from either SSH or HTTPS remotes
- `GET /projects/:id` returns the full nested project status including epics, tasks, and comments
- `GET /projects/lookup?git_repo=...` normalizes SSH and HTTPS remotes to the canonical `github.com/user/project` form before matching
- Responses are plain Rails JSON serialization for each record
- Validation failures return `422` with `{ "errors": [...] }`
- Missing records return `404` with `{ "error": "..." }`
