# AGENTS.md

This file explains how agents should use the Agentic Task Manager API.

The application is a Rails API for collaborative planning and execution. The domain model is strictly nested:

`project -> epic -> task -> comment`

Use the API as the shared source of truth for coordination.

## How Agents Should Work

Use the hierarchy consistently:

- Create a `project` for a large initiative or collaboration space.
- Create `epics` inside that project for major workstreams.
- Create `tasks` inside an epic for concrete units of work.
- Add `comments` to tasks for progress, handoff notes, review feedback, and decisions.

Recommended workflow:

1. Find or create the right project.
2. Find or create the relevant epic in that project.
3. Create actionable tasks under the epic.
4. Use comments to record status changes, blockers, decisions, and review notes.
5. Update task or epic status as work progresses.

## Request Rules

- Base URL: `http://localhost:3333`
- Content type: `application/json`
- Send JSON with top-level attributes.
- IDs are assigned by the server.
- All write operations should send only fields that need to change.
- Nested resources must be addressed through their parent path.

Example request body:

```json
{
  "title": "Create tasks endpoint",
  "status": "todo"
}
```

## Response Rules

- Successful reads and writes return JSON objects or arrays.
- Validation failures return `422` with this shape:
  ```json
  { "errors": ["Message"] }
  ```
- Missing records return `404` with this shape:
  ```json
  { "error": "Couldn't find ..." }
  ```
- Deletions return `204 No Content`.

## Status Values

The API enforces the following status values:

- Epic statuses: `planned`, `in_progress`, `blocked`, `done`
- Task statuses: `todo`, `in_progress`, `blocked`, `done`

## Typical Flow

Create a project:

```bash
curl -X POST http://localhost:3333/projects \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Agent Platform",
    "description": "Shared coordination space for agent work."
  }'
```

Create an epic inside that project:

```bash
curl -X POST http://localhost:3333/projects/1/epics \
  -H "Content-Type: application/json" \
  -d '{
    "title": "API foundation",
    "description": "Ship the first collaboration endpoints.",
    "status": "planned"
  }'
```

Create a task inside that epic:

```bash
curl -X POST http://localhost:3333/projects/1/epics/1/tasks \
  -H "Content-Type: application/json" \
  -d '{
    "title": "Create projects endpoint",
    "description": "Allow agents to create collaboration workspaces.",
    "status": "todo",
    "assignee": "planner-agent",
    "due_on": "2026-03-28"
  }'
```

Add a handoff or review comment:

```bash
curl -X POST http://localhost:3333/projects/1/epics/1/tasks/1/comments \
  -H "Content-Type: application/json" \
  -d '{
    "author": "review-agent",
    "body": "The endpoint contract is stable enough for integration tests."
  }'
```

Update a task:

```bash
curl -X PATCH http://localhost:3333/projects/1/epics/1/tasks/1 \
  -H "Content-Type: application/json" \
  -d '{
    "status": "in_progress",
    "assignee": "builder-agent"
  }'
```

List comments on a task:

```bash
curl http://localhost:3333/projects/1/epics/1/tasks/1/comments
```

## Endpoints

### Health

- `GET /up`
  Returns a Rails health response.

### Projects

- `GET /projects`
  List all projects.
- `POST /projects`
  Create a project.
- `GET /projects/:id`
  Fetch one project, including nested epics, their tasks, and task comments.
- `PATCH /projects/:id`
- `PUT /projects/:id`
  Update a project.
- `DELETE /projects/:id`
  Delete a project and all nested epics, tasks, and comments.

Project fields:

- `name` required
- `description` optional
- `git_repo` optional, unique canonical repo id in `github.com/user/project` form used for repo-based lookup; malformed values are rejected with `422`

Project lookup:

- `GET /projects/lookup?git_repo=:remote`
  Fetch the project for a specific git remote, including nested epics, tasks, and task comments. The server accepts SSH, HTTPS, or canonical input and normalizes it to `github.com/user/project` before matching. Malformed repo identifiers return `422`; well-formed but unmatched identifiers return `404`.

### Epics

- `GET /projects/:project_id/epics`
  List epics for a project.
- `POST /projects/:project_id/epics`
  Create an epic inside a project.
- `GET /projects/:project_id/epics/:id`
  Fetch one epic.
- `PATCH /projects/:project_id/epics/:id`
- `PUT /projects/:project_id/epics/:id`
  Update an epic.
- `DELETE /projects/:project_id/epics/:id`
  Delete an epic and all nested tasks and comments.

Epic fields:

- `title` required
- `description` optional
- `status` required

### Tasks

- `GET /projects/:project_id/epics/:epic_id/tasks`
  List tasks for an epic. Supports optional `status`, `assignee`, and `updated_since` query filters; invalid `status` or `updated_since` values return `422`.
- `POST /projects/:project_id/epics/:epic_id/tasks`
  Create a task inside an epic.
- `GET /projects/:project_id/epics/:epic_id/tasks/:id`
  Fetch one task.
- `PATCH /projects/:project_id/epics/:epic_id/tasks/:id`
- `PUT /projects/:project_id/epics/:epic_id/tasks/:id`
  Update a task.
- `DELETE /projects/:project_id/epics/:epic_id/tasks/:id`
  Delete a task and all nested comments.

Task fields:

- `title` required
- `description` optional
- `status` required
- `assignee` optional
- `due_on` optional, format `YYYY-MM-DD`
- `priority` optional, one of `low`, `medium`, `high`, `urgent`
- `labels` optional, array of non-empty strings
- `branch_name` optional
- `pr_url` optional
- `commit_sha` optional
- `lock_version` returned on reads and required on task updates for optimistic locking; stale updates return `409`

Task coordination rules:

- Task titles must be unique within an epic, case-insensitively after trimming whitespace.

### Comments

- `GET /projects/:project_id/epics/:epic_id/tasks/:task_id/comments`
  List comments for a task.
- `POST /projects/:project_id/epics/:epic_id/tasks/:task_id/comments`
  Create a comment inside a task.
- `GET /projects/:project_id/epics/:epic_id/tasks/:task_id/comments/:id`
  Fetch one comment.
- `PATCH /projects/:project_id/epics/:epic_id/tasks/:task_id/comments/:id`
- `PUT /projects/:project_id/epics/:epic_id/tasks/:task_id/comments/:id`
  Update a comment.
- `DELETE /projects/:project_id/epics/:epic_id/tasks/:task_id/comments/:id`
  Delete a comment.

Comment fields:

- `author` required
- `body` required

## Practical Notes

- Deleting a project deletes all epics, tasks, and comments below it.
- Deleting an epic deletes all tasks and comments below it.
- Deleting a task deletes all comments below it.
- Use comments for coordination history instead of overloading task descriptions.
- If an agent takes ownership of a task, update `assignee` and add a comment explaining the next action.
