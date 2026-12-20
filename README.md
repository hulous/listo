# Listo

[![CI](https://github.com/hulous/listo/actions/workflows/ci.yml/badge.svg)](https://github.com/hulous/listo/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

Listo is a self-hostable todo application for individuals and small groups.
It combines a server-rendered Rails interface with collaborative lists, shared tasks, tags, due dates, reminders, live updates, and a versioned JSON API backed by PostgreSQL.

**Technical positioning:** a Rails 8 monolith with Hotwire, Pundit authorization, database-backed Solid adapters, and a public API, designed for clear domain behavior and straightforward self-hosted operation.

> **Project status:** early-stage `0.x` software. Core web and API workflows
> are implemented and covered by automated tests, but the API contract,
> deployment defaults, and operations tooling may change before `1.0.0`.

## Table of Contents

- [Project Status](#project-status)
- [Key Features](#key-features)
- [Screenshots and Demo](#screenshots-and-demo)
- [Technology Stack](#technology-stack)
- [Architecture](#architecture)
- [Engineering Decisions](#engineering-decisions)
- [Data Model](#data-model)
- [API Documentation](#api-documentation)
- [Getting Started](#getting-started)
- [Configuration](#configuration)
- [Testing](#testing)
- [CI/CD](#cicd)
- [Security Considerations](#security-considerations)
- [Project Structure](#project-structure)
- [Roadmap](#roadmap)
- [Contributing](#contributing)
- [License](#license)
- [Author](#author)

## Project Status

Listo has a working HTML application and a versioned JSON API:

- User registration, sign-in, password recovery, locale selection, and account settings.
- Personal and shared lists with owner, editor, and viewer roles.
- Task creation, editing, completion, due dates, priorities, tags, search, filtering, pagination, and drag-free position updates.
- Live list refreshes through Action Cable.
- API-token authentication and per-token rate limiting.
- Daily reminder jobs for incomplete tasks due the following day.
- Docker Compose development setup and Kamal deployment configuration.
- Rswag-generated OpenAPI documentation for API v1.

This is not presented as a hosted SaaS service or a stability guarantee.
PostgreSQL is required, and a hosted demo instance is not yet available.
The API remains experimental before `1.0.0`.

## Key Features

### Task management

- Create, edit, complete, reopen, and delete tasks.
- Assign one of three priorities: low, normal, or high.
- Set due dates and notes.
- Reorder tasks within a list.
- Filter by open/done status, due date, tag, or full-text search.
- Paginate list and task collections.

### Collaboration

- Create personal lists and share them with registered users.
- Grant each member either the editor or viewer role.
- Allow owners to rename, delete, and share their lists.
- Allow editors to manage tasks.
- Let viewers read lists and tasks.
- Broadcast list and task refreshes to subscribed users.

### API and automation

- Personal access tokens for the versioned JSON API.
- Bearer-token authentication with hashed token storage.
- API endpoint rate limiting.
- OpenAPI 3.0.1 documentation.
- Daily reminder jobs with a database-based de-duplication claim.
- JSON structured event and error logging in production.

## Screenshots and Demo

No maintained product screenshots or hosted demo are included in the repository.

Useful future assets would show:

1. The list overview and empty state.
2. Task filtering and reordering.
3. Shared-list roles.
4. API-token settings.
5. Rswag API documentation.

The repository's `tmp/capybara` images are test failures and are not suitable as product documentation.

## Technology Stack

| Area | Technology | Role |
| --- | --- | --- |
| Runtime | Ruby 3.4.13 | Application runtime |
| Framework | Rails 8.1.4.1 | Monolithic web application and API |
| Database | PostgreSQL 18 development / 17 deployment accessory | Persistent application data |
| Web UI | Hotwire Turbo, Stimulus, Importmap, Propshaft | Server-rendered, progressive interaction |
| Styles | Dart Sass | Application styling |
| Authentication | Devise | Session-based accounts and password flows |
| Authorization | Pundit 2.5 | Role and resource policies |
| Background jobs | Solid Queue | Database-backed job processing |
| Cache | Solid Cache | Database-backed cache |
| Live updates | Action Cable + Solid Cable | List refresh broadcasts |
| API | Rails JSON, Jbuilder, Rswag | Versioned API and OpenAPI UI |
| Testing | RSpec, Capybara, Selenium, Factory Bot | Unit, request, system, policy, and contract tests |
| Code quality | RuboCop Rails Omakase, Brakeman, Bundler Audit | Linting and dependency/security checks |
| Packaging | Docker, Docker Compose | Local development |
| Deployment | Thruster, Kamal | Production container and server deployment |

## Architecture

Listo is a Rails monolith. It has no separately deployed frontend or backend; Turbo and Stimulus add progressive behavior to server-rendered pages, while the JSON API exposes the same core list and task resources.

```mermaid
flowchart LR
    Browser -->|HTML, Turbo, Stimulus| Rails
    Browser <-->|Action Cable| Rails
    Client[API client] -->|Bearer token| Rails
    Rails -->|Active Record| PostgreSQL
    Rails -->|Solid Queue| PostgreSQL
    Rails -->|Solid Cache| PostgreSQL
    Rails -->|Solid Cable| PostgreSQL
    Rails -->|SMTP / provider adapter| Mail[Reminder mail]

    subgraph Rails
        Controllers
        Policies
        Models
        Jobs
    end
```

PostgreSQL stores application data and, in production, separate cache, queue, and cable databases. This keeps the deployment simple but means PostgreSQL is part of the operational design rather than an optional implementation detail.

The HTML and API stacks share the same Active Record models and Pundit policies. The API uses `ActionController::API`, bearer-token authentication, strict loading, pagination, and Jbuilder responses.

## Engineering Decisions

### Authorization is resource-centric

Pundit policies derive list access from ownership or membership. Task policies delegate to list permissions, so owners and editors can manage tasks while viewers are limited to read access. The access matrix is tested across every role and a set of representative HTML endpoints.

### Database constraints complement application validation

Schema constraints enforce invariants that should remain true outside one Rails code path: list and task name lengths, priority ranges, role values, completion timestamps, unique memberships, and unique task positions. Foreign keys use cascading deletes for domain-owned records.

### Reordering is serialized

Task positions are stored explicitly. `Task#move_to!` locks the parent list, temporarily offsets existing positions to avoid the unique `(list_id, position)` constraint, writes the complete sequence in one SQL case expression, and broadcasts a refresh. The lock reduces concurrent reorder race conditions; database constraints preserve a unique final sequence.

### Tags are list-scoped

Tags belong to a list and tasks link to tags through a join model. Tag updates use `create_or_find_by!` and the tag and task/tag unique indexes so concurrent tag creation does not duplicate records. A task's tag list is normalized, deduplicated, and limited to ten tags.

### API tokens are hashed

Creation returns a raw `listo_*` token once. Listo stores only a SHA-256 digest and compares it through the indexed digest column. Last-use timestamps are updated no more than once per minute to avoid a write on every request.

### Reminders claim work before sending

The recurring job finds users with open tasks due tomorrow, then performs a conditional `UPDATE` on `last_reminder_on` before enqueueing mail. A claim or repeated job run therefore prevents the same user/date from being enqueued twice.

### Query shape is protected with tests

The list page, lists index, and API list index have request specs that assert the number of SQL queries does not grow when result rows are added. Strict loading is enabled on these request paths to expose undeclared association loads.

### Operational behavior is observable

Rails 8 structured events feed the application logger. The production logger uses a JSON formatter and request/user context; errors are reported through Rails error subscribers. `/up` performs a minimal PostgreSQL query rather than running application-wide checks.

## Data Model

```mermaid
erDiagram
    USER ||--o{ LIST : owns
    USER ||--o{ LIST_MEMBERSHIP : has
    LIST ||--o{ LIST_MEMBERSHIP : includes
    LIST ||--o{ TASK : contains
    LIST ||--o{ TAG : defines
    TASK ||--o{ TAGGING : has
    TAG ||--o{ TAGGING : is_applied_to
    USER ||--o{ API_TOKEN : owns

    USER {
        bigint id PK
        string email UK
        string encrypted_password
        boolean reminders_enabled
        date last_reminder_on
        string locale
    }
    LIST {
        bigint id PK
        bigint owner_id FK
        string name
    }
    LIST_MEMBERSHIP {
        bigint id PK
        bigint list_id FK
        bigint user_id FK
        integer role
    }
    TASK {
        bigint id PK
        bigint list_id FK
        string title
        text notes
        date due_on
        integer priority
        boolean completed
        integer position
    }
    TAG {
        bigint id PK
        bigint list_id FK
        string name
    }
    TAGGING {
        bigint id PK
        bigint task_id FK
        bigint tag_id FK
    }
    API_TOKEN {
        bigint id PK
        bigint user_id FK
        string name
        string token_digest UK
        datetime last_used_at
    }
```

Important schema details include:

- A list name must be unique per owner.
- Memberships are unique by `(list_id, user_id)`.
- Task positions are unique within a list.
- Tags are unique by normalized name within a list.
- Task/tag pairs are unique.
- Task completion timestamps and the `completed` boolean are constrained to agree.
- Tasks maintain a stored PostgreSQL `tsvector` for title-and-notes search.

## API Documentation

The OpenAPI document is [`swagger/v1/swagger.yaml`](swagger/v1/swagger.yaml).
When the application is running, Rswag UI is available at `/api-docs`.

All API routes require:

```http
Authorization: Bearer listo_<token>
```

Personal access tokens are created in the signed-in HTML application under **Settings > API Tokens**. Tokens are displayed once and should be handled as credentials.

### Routes

| Method | Path | Purpose |
| --- | --- | --- |
| `GET` | `/api/v1/lists?page=1` | List accessible lists |
| `POST` | `/api/v1/lists` | Create a list owned by the caller |
| `GET` | `/api/v1/lists/:id` | Show an accessible list |
| `PATCH` | `/api/v1/lists/:id` | Rename an owned list |
| `DELETE` | `/api/v1/lists/:id` | Delete an owned list |
| `GET` | `/api/v1/lists/:list_id/tasks?page=1&filter[status]=open` | List tasks |
| `POST` | `/api/v1/lists/:list_id/tasks` | Create a task |
| `GET` | `/api/v1/lists/:list_id/tasks/:id` | Show a task |
| `PATCH` | `/api/v1/lists/:list_id/tasks/:id` | Update a task |
| `DELETE` | `/api/v1/lists/:list_id/tasks/:id` | Delete a task |

The API uses 50 records per page. Responses include `page`, `per_page`, `total_count`, and `total_pages` metadata. API requests are limited to 300 requests per 5 minutes per token holder.

### Create a list

Request:

```bash
curl --request POST "http://localhost:3007/api/v1/lists" \
  --header "Authorization: Bearer $LISTO_API_TOKEN" \
  --header "Content-Type: application/json" \
  --data '{"list":{"name":"Weekly planning"}}'
```

Response:

```http
HTTP/1.1 201 Created
Content-Type: application/json
```

```json
{
  "data": {
    "id": 42,
    "name": "Weekly planning",
    "owner": {
      "id": 7,
      "email": "ada@example.com"
    },
    "role": "owner",
    "created_at": "2026-12-20T21:10:00Z",
    "updated_at": "2026-12-20T21:10:00Z",
    "url": "http://localhost:3007/api/v1/lists/42",
    "tasks_url": "http://localhost:3007/api/v1/lists/42/tasks"
  }
}
```

Create and update task bodies accept `title`, `notes`, `due_on`, `priority`, `completed`, and `tag_list`. Priority values are `low`, `normal`, and `high`. Tag names are comma-separated strings.

Representative error responses:

```json
{ "error": "unauthorized" }
```

```json
{ "error": "invalid", "details": { "name": ["can't be blank"] } }
```

## Getting Started

### Prerequisites

- Ruby 3.4.13
- Bundler 4
- Docker and Docker Compose for the recommended setup
- PostgreSQL if running without Docker

### Docker setup

```bash
cp .env.local.example .env.local
make build
make up
```

The web application is available at <http://localhost:3007>, and PostgreSQL is exposed on host port `5437`. The development entrypoint prepares the database before starting Rails.

Follow logs or stop the stack:

```bash
make serve
make down
```

To remove both containers and volumes:

```bash
docker compose down --volumes
```

### Docker commands

| Command | Purpose |
| --- | --- |
| `make build` | Build the development image |
| `make up` | Start the application and database |
| `make upd` | Start the stack detached |
| `make down` | Stop the stack |
| `make ps` | Show container status |
| `make serve` | Start the stack and attach logs |
| `make migrate` | Apply migrations |
| `make init_db` | Drop, create, and migrate the development database |
| `make seed` | Seed the development database |
| `make bash` | Open a shell in the web container |
| `make console` | Open a Rails console |
| `make tests` | Reset the test database and run RSpec |

### Local setup without Docker

```bash
bundle install
bin/rails db:prepare
bin/dev
```

Set `DATABASE_HOST`, `DATABASE_USER`, and `DATABASE_PASSWORD` if the local PostgreSQL service differs from the defaults in `config/database.yml`.

## Configuration

| Variable | Environment | Purpose |
| --- | --- | --- |
| `DATABASE_HOST` | development/test | PostgreSQL host |
| `DATABASE_USER` | development/test | PostgreSQL user |
| `DATABASE_PASSWORD` | development/test | PostgreSQL password |
| `LISTO_DATABASE_PASSWORD` | production | Production primary database password |
| `RAILS_MASTER_KEY` | production | Decrypts Rails credentials |
| `APP_HOST` | production | Allowed application host |
| `MAILER_FROM` | production | Outgoing reminder and Devise email sender |
| `TIME_ZONE` | development/production | Application and reminder timezone |
| `DB_STATEMENT_TIMEOUT` | production | PostgreSQL statement timeout; defaults to `5s` |
| `RAILS_LOG_LEVEL` | production | JSON logger level; defaults to `info` |
| `RAILS_MAX_THREADS` | all | Active Record connection pool size; defaults to `5` |
| `WEB_CONCURRENCY` | production | Puma worker count |

Development defaults are in `.env.local.example`:

```dotenv
DATABASE_HOST=listo-db
DATABASE_USER=postgres
DATABASE_PASSWORD=password
SECRET_KEY_BASE=pass_phrase
TIME_ZONE=Paris
```

These values are only for local development. Do not reuse them in production or commit `.env.local`, credentials, registry tokens, or database passwords.

## Testing

The suite contains model, policy, request, system, job, mailer, subscriber, service, locale, schema, seed, and API-contract specifications.

Run the complete suite locally:

```bash
bundle exec rails db:test:prepare
bundle exec rspec
```

Or use Docker:

```bash
make tests
```

Targeted checks:

```bash
bundle exec rspec spec/models/task_spec.rb
bundle exec rspec spec/requests/access_matrix_spec.rb
bundle exec rspec spec/requests/api/v1
```

The test environment:

- Uses the separate `listo_test` PostgreSQL database.
- Runs system tests through Selenium and Chromium.
- Keeps test emails in memory.
- Collects background jobs instead of executing them.
- Raises on strict-loading violations.
- Measures line and branch coverage with SimpleCov.

A full Docker run on 2026-12-20 completed with **340 examples, 0 failures**. The resulting run reported **98.02% line coverage** and **97.24% branch coverage**.

Important tested areas include role access, denied-request data integrity, token authentication, API validation, task reordering, tagging, reminders, query counts, live channels, health checks, CSRF behavior, security headers, and OpenAPI generation.

Browser accessibility assertions are not yet part of CI. The suite also does not currently establish a production performance baseline or external SMTP, PostgreSQL backup, or deployment availability.

## CI/CD

The [`CI` workflow](.github/workflows/ci.yml) runs on pull requests and pushes to `main`. It executes:

- Brakeman static Rails security analysis.
- Bundler and Importmap dependency audits.
- RuboCop Rails linting.
- RSpec against PostgreSQL.
- SimpleCov artifact upload.
- Failed system-spec screenshot upload.
- Docker Compose configuration validation.
- Development image build.

Deployment is handled with Kamal and the [deployment configuration](config/deploy.yml). The [production Dockerfile](Dockerfile) builds a non-root, multi-stage image, prepares the database through its entrypoint, and runs Thruster/Puma. PostgreSQL is not provisioned automatically and must exist separately.

CI does not yet publish images or deploy automatically. A Kamal deployment is a manual operation.

## Security Considerations

Implemented controls include:

- Devise session authentication and Rails CSRF protection.
- Pundit policies for HTML and API resources.
- API bearer tokens stored as SHA-256 digests.
- Cascading database foreign keys.
- Parameter allowlisting for HTML and API writes.
- PostgreSQL role, membership, length, completion, and uniqueness constraints.
- API rate limiting.
- HSTS and forced HTTPS in production.
- A restricted production host configuration.
- JSON request IDs and application context in production logs.
- GitHub private vulnerability reporting.

The project does not claim a formal security audit. Known gaps include:

- Account lockout and confirmation are not enabled.
- API and web sign-in rate limits should be verified against a production deployment before public exposure.
- SMTP, HTTPS, CSP violations, backup recovery, and secret rotation require operational verification.
- CSRF, CSP, and security-header specs cover the implementation, not a full penetration test.

Report vulnerabilities privately through the [security policy](SECURITY.md).

## Project Structure

| Path | Responsibility |
| --- | --- |
| `app/controllers` | HTML and API request handling |
| `app/models` | Persistence, domain normalization, validations, and position logic |
| `app/policies` | Pundit ownership and role authorization |
| `app/services` | Filtering and offset pagination |
| `app/jobs` | Daily reminder job |
| `app/mailers` | Reminder and Devise mail |
| `app/channels` | Action Cable list subscriptions |
| `app/views` | ERB pages, Turbo streams, mailers, and Jbuilder JSON |
| `app/javascript` | Stimulus controllers and Turbo/Importmap setup |
| `app/assets` | SCSS and compiled/build assets |
| `config` | Rails, database, deployment, and observability configuration |
| `db/migrate` | Incremental schema migrations |
| `spec` | RSpec model, request, system, policy, and contract coverage |
| `swagger/v1` | Generated OpenAPI v1 document |
| `docs` | Architecture, operations, accessibility, and production guidance |
| `.github/workflows` | GitHub Actions CI |

## Roadmap

The following items are planned and should not be inferred from the current implementation:

- Publish a hosted demonstration instance.
- Expand API examples and client integration guidance.
- Improve automated accessibility coverage and keyboard workflows.
- Automate and document tested backup and restore procedures.
- Add a documented API compatibility and deprecation policy.
- Complete production deployment examples and environment validation.

Database support, a multi-tenant hosted SaaS offering, and older Ruby versions are out of scope for the current roadmap.

## Contributing

Contributions are welcome. Before substantial changes, open an issue and discuss the intended behavior and scope.

Development workflow:

1. Create a focused branch.
2. Make the smallest coherent implementation change.
3. Add or update RSpec coverage.
4. Update OpenAPI documentation for API changes.
5. Run relevant tests and lint/security checks.
6. Open a pull request using the repository template.

See [CONTRIBUTING.md](CONTRIBUTING.md) for repository conventions.
Pull requests should describe the change, test evidence, UI impact, migration requirements, and deployment implications.

## License

Listo is released under the [MIT License](LICENSE).

## Author

Created and maintained by
[Fabien Bénariac](https://github.com/hulous), Senior Backend Engineer.
