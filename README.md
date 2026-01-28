# Task Server API

A RESTful API for task management built with Ruby on Rails 8.

## Features

- ✅ Full CRUD operations for tasks
- ✅ Filter tasks by status (completed/pending)
- ✅ Consistent JSON API responses
- ✅ Input validation and error handling
- ✅ CORS support for cross-origin requests
- ✅ Comprehensive test suite
- ✅ Health check endpoint

## Requirements

- Ruby 3.2+
- Rails 8.1+
- SQLite3

## Getting Started

### Installation

```bash
# Clone the repository
git clone <repository-url>
cd task-server

# Install dependencies
bundle install

# Setup database
bin/rails db:setup

# Start the server
bin/rails server
```

The API will be available at `http://localhost:3000`.

### Running Tests

```bash
# Run all tests
bin/rails test

# Run specific test file
bin/rails test test/models/task_test.rb
bin/rails test test/controllers/api/tasks_controller_test.rb
```

## API Documentation

### Base URL

```
http://localhost:3000/api
```

### Endpoints

#### Health Check

```
GET /api/health
```

**Response:**

```json
{
  "status": "ok",
  "timestamp": "2026-01-27T10:00:00Z",
  "version": "1.0.0"
}
```

#### List Tasks

```
GET /api/tasks
```

**Query Parameters:**
| Parameter | Type | Description |
|-----------|------|-------------|
| `status` | string | Filter by status: `completed` or `pending` |

**Response:**

```json
{
  "data": [
    {
      "id": 1,
      "title": "Buy groceries",
      "description": "Milk, eggs, bread",
      "completed": false,
      "created_at": "2026-01-27T10:00:00.000Z",
      "updated_at": "2026-01-27T10:00:00.000Z"
    }
  ],
  "meta": {
    "total_count": 1,
    "status_filter": "all"
  }
}
```

#### Get Task

```
GET /api/tasks/:id
```

**Response:**

```json
{
  "data": {
    "id": 1,
    "title": "Buy groceries",
    "description": "Milk, eggs, bread",
    "completed": false,
    "created_at": "2026-01-27T10:00:00.000Z",
    "updated_at": "2026-01-27T10:00:00.000Z"
  }
}
```

#### Create Task

```
POST /api/tasks
```

**Request Body:**

```json
{
  "task": {
    "title": "New task",
    "description": "Optional description",
    "completed": false
  }
}
```

**Response:** `201 Created`

```json
{
  "data": {
    "id": 2,
    "title": "New task",
    "description": "Optional description",
    "completed": false,
    "created_at": "2026-01-27T10:00:00.000Z",
    "updated_at": "2026-01-27T10:00:00.000Z"
  }
}
```

#### Update Task

```
PATCH /api/tasks/:id
```

**Request Body:**

```json
{
  "task": {
    "title": "Updated title",
    "completed": true
  }
}
```

**Response:**

```json
{
  "data": {
    "id": 1,
    "title": "Updated title",
    "description": "Milk, eggs, bread",
    "completed": true,
    "created_at": "2026-01-27T10:00:00.000Z",
    "updated_at": "2026-01-27T11:00:00.000Z"
  }
}
```

#### Delete Task

```
DELETE /api/tasks/:id
```

**Response:** `204 No Content`

### Error Responses

#### Validation Error (422)

```json
{
  "error": "Validation Failed",
  "message": ["Title can't be blank"],
  "status": 422
}
```

#### Not Found (404)

```json
{
  "error": "Not Found",
  "message": "Couldn't find Task with 'id'=999",
  "status": 404
}
```

#### Bad Request (400)

```json
{
  "error": "Bad Request",
  "message": "param is missing or the value is empty: task",
  "status": 400
}
```

## Task Model

| Field         | Type     | Constraints                   |
| ------------- | -------- | ----------------------------- |
| `id`          | integer  | Primary key                   |
| `title`       | string   | Required, max 255 characters  |
| `description` | text     | Optional, max 5000 characters |
| `completed`   | boolean  | Default: false                |
| `created_at`  | datetime | Auto-generated                |
| `updated_at`  | datetime | Auto-generated                |

## Development

### Code Quality

```bash
# Run linter
bin/rubocop

# Run security audit
bin/bundler-audit
bin/brakeman
```

### Docker

```bash
# Build image
docker build -t task-server .

# Run container
docker run -p 3000:3000 task-server
```

## License

This project is available as open source under the terms of the MIT License.
