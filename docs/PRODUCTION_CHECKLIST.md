# Production checklist

The operational procedures referenced here are documented in
[docs/OPERATIONS.md](OPERATIONS.md). This checklist is intentionally
deployment-agnostic; the default deployment path remains Kamal.

Tick every item before opening Listo to real users. Each line names the
chapter that explains it.

## Code and tests
- [ ] `bin/ci` passes locally, and all CI jobs are green on `main` (18)
- [ ] `main` is protected: CI checks required before merging (18)
- [ ] Coverage thresholds pass; real numbers recorded (18)
- [ ] Brakeman: no warnings; bundler-audit and importmap audit: no vulnerabilities (16)

## Security
- [ ] `config/master.key` is in a password manager and NOT in Git (11, 19)
- [ ] Production secrets come from `.kamal/secrets` sources, never raw values (19)
- [ ] `APP_HOST` set; `config.hosts` only allows your domain (16)
- [ ] HTTPS works; HSTS header present; HTTP redirects to HTTPS (16, 19)
- [ ] CSP enforced and no violations in the browser console (16)
- [ ] Rate limits active on sign-in, password reset, sign-up and the API (12, 16)
- [ ] Database port bound to 127.0.0.1 only; SSH key login only on the server (19)

## Data
- [ ] Migrations reviewed for backward compatibility (expand/contract) (19)
- [ ] Nightly backups running; a restore has been tested (19)
- [ ] Backup passphrase stored in two places outside the server (19)
- [ ] `DB_STATEMENT_TIMEOUT` appropriate for your workload (15)

## Email
- [ ] Sending domain verified; SPF, DKIM and DMARC records published (11)
- [ ] SMTP credentials in encrypted credentials; `MAILER_FROM` on your domain (11)
- [ ] Password reset and reminder emails received and links work (3, 11)
- [ ] Unsubscribe link works without signing in (11)

## Operations
- [ ] `https://<your-domain>/up` returns 200 and an uptime monitor watches it (17)
- [ ] Errors reach an error tracker or are alerted on from the logs (17)
- [ ] Logs are JSON and searchable by request_id (17)
- [ ] `TIME_ZONE` set; the 7am reminder job ran once and was received (11)
- [ ] A rollback has been rehearsed with `bin/kamal rollback` (19)

## Legal and product
- [ ] Privacy policy and terms published (emails are personal data under GDPR)
- [ ] Account deletion works (Devise "Cancel my account") and deletes all data (3, 15)
- [ ] Contact address for support and for security reports
