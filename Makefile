APPLICATION_NAME := listo
CONTAINER_APP_MANAGER := docker
WEB_CONTAINER_NAME := $(APPLICATION_NAME)-web

.DEFAULT_GOAL := help

# Docker stuff
attach: ## Attach running web container to see logs
	$(CONTAINER_APP_MANAGER) attach $(APPLICATION_NAME)_$(WEB_CONTAINER_NAME)_1

up: swagger ## Run containers
	$(CONTAINER_APP_MANAGER) compose up

upd: swagger ## Run containers "detached"
	$(CONTAINER_APP_MANAGER) compose up -d

swagger: ## Generate the OpenAPI document
	$(CONTAINER_APP_MANAGER) compose run --rm -e RAILS_ENV=test $(WEB_CONTAINER_NAME) bundle exec rspec spec/requests/api/v1/swagger_spec.rb

down: ## Stop containers
	$(CONTAINER_APP_MANAGER) compose down

serve: up ## Run Serve
	make attach

ps: ## List containers
	$(CONTAINER_APP_MANAGER) compose ps

restart_web: ## Restart Web container
	$(CONTAINER_APP_MANAGER) compose restart $(WEB_CONTAINER_NAME)

# Build containers
build: ## Build containers
	$(CONTAINER_APP_MANAGER) compose build

clean: down ## Cleanup docker images.
	$(CONTAINER_APP_MANAGER) system prune -a

rebuild: clean ## Stop containers, delete docker images not used and build container
	make build

# Rails install tools
bundle: ## Run bundle install
	$(CONTAINER_APP_MANAGER) compose run --rm --entrypoint bundle $(WEB_CONTAINER_NAME) install

migrate: ## Run rake db migrate
	$(CONTAINER_APP_MANAGER) compose run --rm $(WEB_CONTAINER_NAME) bundle exec rake db:migrate

seed: ## apply seeds
	$(CONTAINER_APP_MANAGER) compose run --rm $(WEB_CONTAINER_NAME) bundle exec rails db:seed

db_dump: ## Dump development database via Rails rake task. Usage: make db_dump FILE=db/backups/development.dump
	@if [ -z "$(FILE)" ]; then echo "Specify FILE=path.dump"; exit 1; fi
	$(CONTAINER_APP_MANAGER) compose run --rm $(WEB_CONTAINER_NAME) bundle exec rake db:dump FILE=$(FILE)


db_restore: ## Restore development database via Rails rake task. Usage: make db_restore FILE=db/backups/development.dump
	@if [ -z "$(FILE)" ]; then echo "Specify FILE=path.dump"; exit 1; fi
	$(CONTAINER_APP_MANAGER) compose run --rm $(WEB_CONTAINER_NAME) bundle exec rake db:restore FILE=$(FILE)

init_db: ## drop, create and migrate DB (Data will be lost)
	$(CONTAINER_APP_MANAGER) compose run --rm $(WEB_CONTAINER_NAME) bundle exec rake db:drop db:create db:migrate

setup_db: ## init_db and seeds
	- make init_db
	- make seed

# Devs console
bash: ## Run bash in web-container
	$(CONTAINER_APP_MANAGER) compose run --rm $(WEB_CONTAINER_NAME) bash

console: ## Run Rails console
	$(CONTAINER_APP_MANAGER) compose run --rm $(WEB_CONTAINER_NAME) bundle exec rails c

# Code smells tools
sniff: ## Run code smelling tools (rubocop, reek, brakeman and fasterer only for now)
	- make rubocop
	- make reek

rubocop: ## Run project rubocop
	$(CONTAINER_APP_MANAGER) compose run --rm $(WEB_CONTAINER_NAME) bundle exec rubocop .

reek: ## Run project reek
	$(CONTAINER_APP_MANAGER) compose run --rm $(WEB_CONTAINER_NAME) bundle exec reek .

brakeman: ## Run project brakeman
	$(CONTAINER_APP_MANAGER) compose run --rm $(WEB_CONTAINER_NAME) bundle exec brakeman .

fasterer: ## Run project fasterer
	$(CONTAINER_APP_MANAGER) compose run --rm $(WEB_CONTAINER_NAME) bundle exec fasterer .

# tests
tests: ## Run test locally in web container (with failfast and code coverage option)
	$(CONTAINER_APP_MANAGER) compose run -e COVERAGE=true -e RAILS_ENV=test --rm $(WEB_CONTAINER_NAME) sh -c 'bundle exec rails db:reset && bundle exec rspec'

# Kamal container tools
prod_logs: ## Follow logs for main hosts
	kamal app logs -f

prod_bash: ## Run bash through kamal prod main server
	kamal app exec --reuse -i "bash"

prod_console: ## Run rails prod console through kamal prod main/default server
	kamal app exec --reuse -i "bin/rails console"

prod_refresh_sitemap: ## Refresh the production sitemap through Kamal
	kamal app exec --reuse "bin/rails sitemap:refresh"

prod_submit_indexnow: ## Submit production URLs to IndexNow. Usage: make prod_submit_indexnow URLS=https://photomeeter.eu/path
	@test -n "$(strip $(URLS))" || { echo "Usage: make prod_submit_indexnow URLS=https://photomeeter.eu/path,https://photomeeter.eu/other" >&2; exit 1; }
	kamal app exec --reuse "env URLS='$(subst ','\\'',$(strip $(URLS)))' bundle exec rake indexnow:submit"

# Other things
.PHONY: help db_dump db_restore up upd swagger

help:
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-30s\033[0m %s\n", $$1, $$2}'
