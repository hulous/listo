# Listo

Listo is a Ruby on Rails application.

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

## Production and deployment

The main [Dockerfile](Dockerfile) is the production image used by Kamal. It is separate from [Dockerfile.dev](Dockerfile.dev), which is used by the local Docker Compose development setup.

Configure the production database password with `LISTO_DATABASE_PASSWORD` and provide the Rails master key through the deployment environment. Do not commit `.env.local`, `config/master.key`, or other credentials.
