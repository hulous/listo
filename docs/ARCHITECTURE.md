# Architecture

Listo is a monolithic Rails application backed by PostgreSQL.

## Runtime components

```text
Browser ── HTTP/Turbo ──> Rails application ──> PostgreSQL
   │                          │
   └──── Action Cable ────────┘
                              │
                              ├─ Solid Cache
                              ├─ Solid Queue
                              └─ Solid Cable
```

- Rails serves the HTML application and the versioned JSON API.
- Hotwire (Turbo and Stimulus) provides progressive page updates without a
  separate frontend build.
- Devise handles authentication.
- Pundit policies enforce authorization.
- PostgreSQL stores application data and the Solid adapters' databases.
- Action Cable provides live list updates.

## Code organization

- `app/controllers`: HTML and API request handling.
- `app/models`: persistence and domain validations.
- `app/policies`: authorization rules.
- `app/services`: reusable application services.
- `app/jobs`: asynchronous work such as reminders.
- `app/views`: HTML, mailer, and JSON presentation.
- `db/migrate`: schema evolution.
- `spec`: model, request, policy, system, job, and contract coverage.

## Public contracts

The HTML application is the primary user interface. The `/api/v1` namespace is
the public JSON contract and is described by
[`swagger/v1/swagger.yaml`](../swagger/v1/swagger.yaml). New API versions
should be added alongside v1 rather than changing v1 incompatibly.

## Deployment shape

The production image is built by [`Dockerfile`](../Dockerfile) and deployed
with Kamal by default. The application requires an external PostgreSQL
service. Cache, queue, and cable use separate PostgreSQL databases in
production, as configured in [`config/database.yml`](../config/database.yml).
