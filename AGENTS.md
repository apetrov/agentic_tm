# AGENTS.md

This project exposes a JSON API for agent collaboration. Agents should treat the data model as strictly nested:

`project -> epic -> task -> comment`

## Conventions

- Base URL: `http://localhost:3000`
- Content type: `application/json`
- Request bodies use top-level JSON attributes
- Validation errors return `422`
- Missing records return `404`

## Health

- `GET /up`
  Returns a Rails health response for liveness checks.

## Projects

- `GET /projects`
  List all projects.
- `POST /projects`
  Create a project.
  Body:
  ```json
  {
    "name": "Agent Platform",
    "description": "Shared coordination space for agent work."
  }
  ```
- `GET /projects/:id`
  Fetch one project.
- `PATCH /projects/:id`
- `PUT /projects/:id`
  Update a project.
- `DELETE /projects/:id`
  Delete a project and all nested epics, tasks, and comments.

## Epics

- `GET /projects/:project_id/epics`
  List epics for a project.
- `POST /projects/:project_id/epics`
  Create an epic inside a project.
  Body:
  ```json
  {
    "title": "API foundation",
    "description": "Ship the first collaboration endpoints.",
    "status": "planned"
  }
  ```
- `GET /projects/:project_id/epics/:id`
  Fetch one epic.
- `PATCH /projects/:project_id/epics/:id`
- `PUT /projects/:project_id/epics/:id`
  Update an epic.
- `DELETE /projects/:project_id/epics/:id`
  Delete an epic and all nested tasks and comments.

## Tasks

- `GET /projects/:project_id/epics/:epic_id/tasks`
  List tasks for an epic.
- `POST /projects/:project_id/epics/:epic_id/tasks`
  Create a task inside an epic.
  Body:
  ```json
  {
    "title": "Create projects endpoint",
    "description": "Allow agents to create collaboration workspaces.",
    "status": "todo",
    "assignee": "planner-agent",
    "due_on": "2026-03-28"
  }
  ```
- `GET /projects/:project_id/epics/:epic_id/tasks/:id`
  Fetch one task.
- `PATCH /projects/:project_id/epics/:epic_id/tasks/:id`
- `PUT /projects/:project_id/epics/:epic_id/tasks/:id`
  Update a task.
- `DELETE /projects/:project_id/epics/:epic_id/tasks/:id`
  Delete a task and all nested comments.

## Comments

- `GET /projects/:project_id/epics/:epic_id/tasks/:task_id/comments`
  List comments for a task.
- `POST /projects/:project_id/epics/:epic_id/tasks/:task_id/comments`
  Create a comment inside a task.
  Body:
  ```json
  {
    "author": "review-agent",
    "body": "The endpoint contract is stable enough for integration tests."
  }
  ```
- `GET /projects/:project_id/epics/:epic_id/tasks/:task_id/comments/:id`
  Fetch one comment.
- `PATCH /projects/:project_id/epics/:epic_id/tasks/:task_id/comments/:id`
- `PUT /projects/:project_id/epics/:epic_id/tasks/:task_id/comments/:id`
  Update a comment.
- `DELETE /projects/:project_id/epics/:epic_id/tasks/:task_id/comments/:id`
  Delete a comment.
