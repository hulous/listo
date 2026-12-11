# Contributing to Listo

Thank you for helping improve Listo. Contributions of code, documentation,
tests, bug reports, and ideas are welcome.

## Before you start

1. Search [existing issues](https://github.com/hulous/listo/issues) and pull
   requests before opening a new one.
2. For substantial changes, open an issue first so the proposed approach can
   be discussed.
3. Never include credentials, tokens, `config/master.key`, `.env.local`, or
   personal data in an issue or pull request.

## Development setup

Listo is a Ruby on Rails application using PostgreSQL. The recommended setup
uses Docker:

```bash
cp .env.local.example .env.local
make build
make up
```

See the [README](README.md) for prerequisites, local development commands, and
deployment information.

## Making changes

- Keep changes focused and preserve existing behavior unless the change
  intentionally updates it.
- Add or update RSpec coverage for behavior you change.
- Keep API changes reflected in the OpenAPI definition and request specs.
- Follow the existing Ruby, Rails, and localization conventions.
- Update relevant documentation when setup or user-visible behavior changes.

## Validating changes

Run the checks that apply to your change before opening a pull request:

```bash
bundle exec rspec
bin/rubocop
bin/brakeman --no-pager
bin/bundler-audit
bin/importmap audit
```

The same checks run in GitHub Actions for every pull request. If a check cannot
be run locally, explain why in the pull request description.

## Pull requests

Use the pull request template and include:

- what changed and why;
- how the change was tested;
- screenshots or recordings for user-interface changes;
- migration, configuration, or deployment notes when applicable.

Keep commits and pull requests small enough to review. A maintainer may ask
for changes before merging.

## Code of conduct

By participating, you agree to follow the
[Code of Conduct](CODE_OF_CONDUCT.md).
