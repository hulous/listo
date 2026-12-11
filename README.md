# Listo

Listo is a self-hostable todo-list application built with Ruby on Rails,
PostgreSQL, Hotwire, and a JSON API.

> **Project status:** Listo is currently an early-stage `0.x` project. It is
> suitable for experimentation and self-hosting, but the API and deployment
> configuration may still evolve before `1.0.0`.

See the [roadmap](ROADMAP.md) and [changelog](CHANGELOG.md) for the current
direction and release history.

Technical documentation:

- [Architecture](docs/ARCHITECTURE.md)
- [Operations, backups, and upgrades](docs/OPERATIONS.md)
- [Accessibility checklist](docs/ACCESSIBILITY.md)

## Requirements

- Ruby 3.4.13
- Bundler
- Docker and Docker Compose

The application uses PostgreSQL in development. Docker is the recommended way to run the application and its database locally.

## Development with Docker

Create the local environment file from the example:

```bash
cp .env.local.example .env.local
```

Build the development image and start the services:

```bash
make build
make up
```

The Rails application is available at [http://localhost:3007](http://localhost:3007). PostgreSQL is exposed on port `5437` for connections from the host.

The web container automatically runs `db:prepare` when the Rails server starts.
To follow its logs:

```bash
make serve
```

Stop the services with:

```bash
make down
```

The PostgreSQL data and installed gems are stored in Docker volumes. To remove the containers while preserving the volumes, run `make down`. To remove volumes as well, use:

```bash
docker compose down --volumes
```

## Common commands

| Command | Description |
| --- | --- |
| `make build` | Build the development image |
| `make up` | Start the application and PostgreSQL |
| `make down` | Stop the services |
| `make ps` | Show the service status |
| `make serve` | Start the services and follow web logs |
| `make migrate` | Run database migrations |
| `make init_db` | Drop, create, and migrate the database |
| `make bash` | Open a shell in the web container |
| `make console` | Open a Rails console |
| `make tests` | Run the RSpec test suite in Docker |

Run `make help` to display the available targets.

## Running locally without Docker

Install the gems and make sure PostgreSQL is running locally:

```bash
bundle install
bin/rails db:prepare
bin/dev
```

The local Rails server uses the default PostgreSQL connection settings from `config/database.yml`. Set `DATABASE_HOST`, `DATABASE_USER`, and `DATABASE_PASSWORD` when your local PostgreSQL setup requires them.

### Environment variables

| Variable | Purpose | Default |
| --- | --- | --- |
| `DATABASE_HOST` | PostgreSQL hostname | `localhost` locally, `listo-db` in Docker |
| `DATABASE_USER` | PostgreSQL username | `postgres` |
| `DATABASE_PASSWORD` | PostgreSQL password | `password` in the development Compose file |
| `SECRET_KEY_BASE` | Rails secret for local non-credential-based setups | none |
| `RAILS_MASTER_KEY` | Decrypts Rails credentials in production | none |
| `LISTO_DATABASE_PASSWORD` | Production database password | none |
| `KAMAL_HOST` | Production deployment host | none |

Never use the documented development defaults in production. Do not commit
environment files, credentials, master keys, or passwords.

## Testing

The test environment uses a separate PostgreSQL database that is recreated before
the Docker test command runs. Test emails are kept in memory, background jobs are
collected instead of being executed, and strict-loading violations raise errors.
When running in CI, Rails eager-loads the application before the suite starts.

Run the RSpec suite locally:

```bash
bundle exec rspec
```

Or run it in Docker:

```bash
make tests
```

The CI test job prepares the test database and runs the same RSpec suite with
`RAILS_ENV=test`.

## API

The versioned API is documented with OpenAPI. After starting the application,
open the interactive documentation at
[http://localhost:3007/api-docs](http://localhost:3007/api-docs) or inspect the
generated specification in [`swagger/v1/swagger.yaml`](swagger/v1/swagger.yaml).

API tokens are created from the signed-in user's API token settings. Treat them
like passwords: they are shown only once and must never be committed or posted
in an issue.

The `/api/v1` contract is still considered experimental while the project is
before `1.0.0`.

## Known limitations

- PostgreSQL is currently the only supported database.
- The documented development environment requires Docker and Docker Compose.
- Production deployment requires an existing PostgreSQL service; Kamal does not
  provision one automatically.
- There is no hosted demo instance yet.
- Automated browser accessibility assertions are not yet part of CI; see the
  [accessibility checklist](docs/ACCESSIBILITY.md).

## Production and deployment

The main [Dockerfile](Dockerfile) is the production image used by Kamal. It is separate from [Dockerfile.dev](Dockerfile.dev), which is used by the local Docker Compose development setup.

Kamal is installed through the `kamal` gem and is invoked with `bin/kamal`. The
default deployment publishes `ghcr.io/hulous/listo` and deploys the `web` role
to the host in `KAMAL_HOST`.

Before the first deployment, configure a GitHub Container Registry token and the
production database password in the shell that runs Kamal:

```bash
export KAMAL_HOST=your-server.example.com
export KAMAL_REGISTRY_USERNAME=hulous
export KAMAL_REGISTRY_PASSWORD=your-github-token
export LISTO_DATABASE_PASSWORD=your-database-password
bin/kamal setup
bin/kamal deploy
```

The token needs package read/write permission. `bin/kamal setup` installs
Docker, prepares the server, and starts the application; it does not provision
a PostgreSQL server. Point `DATABASE_HOST` at an existing PostgreSQL instance
or add a managed database before deploying. To use another image registry,
set `KAMAL_REGISTRY_SERVER` and `KAMAL_IMAGE`.

Provide the Rails master key through the deployment environment or the
versioned `.kamal/secrets` adapter. Do not commit `.env.local`,
`config/master.key`, registry tokens, or database passwords.
