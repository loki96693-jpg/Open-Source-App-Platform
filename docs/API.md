# API Reference

Base URL (local): http://127.0.0.1:8000

Interactive OpenAPI documentation: /docs

## Health
GET /api/health

Returns service status and API version.

## Task summary
GET /api/tasks/summary

Example response:
```json
{"total":3,"completed":1,"pending":2}
```

## List tasks
GET /api/tasks

Query parameters:
- `q`: optional title search
- `completed`: optional true/false filter
- `limit`: 1–500, defaults to 100
- `offset`: zero-based pagination offset

## Create task
POST /api/tasks

```json
{"title":"Prepare monthly report","description":"Collect source data","completed":false}
```

## Update task
PATCH /api/tasks/{task_id}

Send one or more fields: title, description, completed.

## Delete task
DELETE /api/tasks/{task_id}

Returns HTTP 204 on success and 404 when the task does not exist.

## Validation
Titles are required and limited to 200 characters. Descriptions are limited to 2,000 characters.
