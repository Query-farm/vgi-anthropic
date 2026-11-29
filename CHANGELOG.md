# Changelog

## 0.2.1 (2026-11-29)

- Container image for Orchard hosting: `ghcr.io/query-farm/vgi-anthropic:0.2.1` (also `:X.Y` and `:latest`),
  multi-arch (amd64 + arm64), cosign-signed. One image serves HTTP on `$PORT` by default
  (`docker run IMAGE`) and stdio (`docker run -i IMAGE stdio`); it runs as an unprivileged user
  with a writable home. Published by the new tag-driven `docker-publish.yml` workflow, which
  reuses the tag commit's passing CI run; `ci.yml` is now callable (`workflow_call`).

## 0.2.0 (2026-11-25)

- Speaks VGI protocol 3.4: require vgi-python `>=0.55.1,<0.56`; uv.lock re-locked. This release
  needs Haybarn 2.0.1 (or stock DuckDB 2.0 with `INSTALL vgi FROM query_farm`): Haybarn 2.0.0
  loads a 3.3 `vgi` extension that cannot attach it.
- SQL tests run on haybarn-unittest 2.0.1rc3.
- `serve` extra is `vgi-python[http,oauth]` (HTTP serving plus the JWT verification Orchard
  hosted mode needs).

## 0.1.3 (2026-11-16)

- Python 3.14: the floor, CI and tooling move to Python 3.14.
- SQL tests: an offline test/sql suite (8 files) runs through DuckDB against a local mock of the API, over the stdio, launch and http transports (`make test-sql`, CI `integration` matrix).

## 0.1.2 (2026-11-16)

- Bump vgi-python to 0.52.2.

## 0.1.1 — 2026-11-14

### Changed

- Docs link to upstream: the catalog documentation now links the Anthropic Admin
  API, Usage and Cost API and Claude Code Analytics API references, and the
  Console page where an Admin API key is created (vgi-lint VGI183).
- Docs give an overview, not a function list: the catalog documentation now
  describes the records-as-tables / reports-as-functions shape without naming
  every object (vgi-lint VGI173).

## 0.1.0 — 2026-11-14

First release: the Anthropic Admin, Usage & Cost, and Claude Code Analytics
APIs as a read-only VGI catalog.

### Added

- **Tables** — `organization`, `users`, `invites`, `workspaces` (archived
  included), `workspace_members`, `api_keys`, `rate_limits` and
  `workspace_rate_limits`, each backed by an `all_<table>()` paged scan.
- **Reports** — `messages_usage(starting_at)`, `cost_report(starting_at)` and
  `claude_code_usage(starting_date)`, streamed one API page per tick so a
  `LIMIT` stops early.
- **Lookups** — `user_by_id`, `workspace_by_id` and `api_key_by_id`, blended so
  they compose under `LATERAL`; an unknown ID yields no row.
- **Grouping follows the query.** Without `group_by`, the usage and cost reports
  group by exactly the dimension columns a query references, so a selected
  dimension column reads its value instead of NULL.
- **Exact money.** Cost is `DECIMAL` in both cents (as the API reports it) and
  dollars.
- **Credentials as a redacted `anthropic_admin` DuckDB secret** (Admin API key,
  organization-scoped personal or service-account key, or `org:admin` OAuth
  token), selected by type and `SCOPE`, with no environment-variable fallback.
  Keys are never judged by prefix; a workspace-scoped key's 401 names the
  credentials that would work.
- Filter pushdown for `email`, `status`, `created_by_id` (users only),
  `workspace_id` (members, rate limits and API keys), `group_type` and every
  usage dimension.
- Retries with backoff on 429/529/5xx and transport errors, honouring
  `retry-after`.
- `x-should-retry` is obeyed in both directions, as in Anthropic's SDKs.
- End-to-end SQL tests against a local fake of the Admin API, over stdio and
  over HTTP, run on every push; the fake is validated against the Anthropic
  SDK's models.
- `vgi-lint`'s behavioural tier runs in CI against the fake
  (`scripts/lint-behavioural.sh`), comparing every example's declared result.
- **Composed example queries** that join the catalog's objects: Claude Code
  activity by organization role (`claude_code_usage` + `users`), members with
  no Claude Code activity in 30 days, per-minute output tokens against each
  model group's OTPM limit (`messages_usage` + `rate_limits`), and
  month-to-date blended dollars per million tokens (`cost_report` +
  `messages_usage`).
- Speaks VGI protocol 3.3 (vgi-python >= 0.51.1).
- Live tests of every refusal the real API gives a non-admin credential.
