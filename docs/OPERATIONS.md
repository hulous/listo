# Operations

This document covers the minimum operational procedures for a self-hosted
Listo instance.

## Backups

Back up all four production PostgreSQL databases:

- `listo_production`
- `listo_production_cache`
- `listo_production_queue`
- `listo_production_cable`

The primary database is the critical backup. Cache and cable data can generally
be recreated, but queue data may contain jobs that have not run yet and should
be treated according to the deployment's recovery requirements.

Use the database provider's encrypted, scheduled backups where possible.
Backups must be stored outside the application host and protected separately
from the database credentials.

## Restore test

At least once before production use, restore a backup into an isolated
PostgreSQL instance and verify:

1. Rails boots with the restored credentials.
2. Users can sign in.
3. Lists and tasks are present.
4. Pending queue work is understood and, if required, replayed safely.
5. `/up` returns HTTP 200.

Do not test restores against the production database.

## Upgrades

1. Read the [changelog](../CHANGELOG.md) and review migration files.
2. Take and verify a fresh database backup.
3. Build the new image and run the full CI suite.
4. Apply migrations during deployment.
5. Check `/up`, sign-in, list creation, task updates, and reminders.
6. Keep the previous image available until the smoke checks pass.

For schema changes, prefer an expand/contract migration so the old and new
application versions can overlap during a rollback.

## Non-Kamal containers

The production [`Dockerfile`](../Dockerfile) can be run with another container
orchestration platform, but this path is not currently maintained as a
first-class deployment target. Provide at least:

- `RAILS_MASTER_KEY`;
- `LISTO_DATABASE_PASSWORD`;
- `DATABASE_HOST`;
- a PostgreSQL service with the production databases;
- HTTPS termination and a persistent backup strategy.

The container listens on port `80` and runs the Rails health endpoint at
`/up`. Do not expose PostgreSQL publicly.
