<p align="center">
  <a href="https://query.farm">
    <picture>
      <source media="(prefers-color-scheme: dark)" srcset="https://query.farm/media-kit/logo/wordmark-dark.svg">
      <img src="https://query.farm/media-kit/logo/wordmark-light.svg" alt="Query.Farm" width="300">
    </picture>
  </a>
</p>

<h1 align="center">Anthropic Admin, Usage & Cost in DuckDB</h1>

<p align="center">
  <a href="https://github.com/Query-farm/vgi-anthropic/actions/workflows/ci.yml"><img src="https://github.com/Query-farm/vgi-anthropic/actions/workflows/ci.yml/badge.svg?branch=main" alt="CI"></a>
  <a href="https://github.com/Query-farm/vgi-anthropic/releases/latest"><img src="https://img.shields.io/github/v/release/Query-farm/vgi-anthropic?sort=semver&color=45632F" alt="Latest release"></a>
  <a href="https://query.farm/products/orchard/connectors/anthropic/"><img src="https://img.shields.io/badge/docs-Orchard-D9A441" alt="Documentation on Orchard"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-blue" alt="License: MIT"></a>
  <a href="https://query.farm/vgi/"><img src="https://query.farm/media-kit/shields/vgi-worker.svg" alt="vgi worker: query.farm" height="20"></a>
</p>

<p align="center"><b>vgi-anthropic</b> · a <a href="https://query.farm/vgi/">VGI</a> worker by <a href="https://query.farm">Query.Farm</a></p>

Your [Anthropic](https://www.anthropic.com) organization as ordinary DuckDB tables: members,
workspaces, API keys, rate limits, token usage, cost and Claude Code analytics. The worker is
read-only and makes no model calls; it reads the Admin, Usage & Cost and Claude Code Analytics
APIs with an Admin API key.

<p align="center">
  <a href="https://query.farm/products/orchard/connectors/anthropic/">
    <picture>
      <source media="(prefers-color-scheme: dark)" srcset="https://query.farm/media-kit/products/orchard/orchard-banner-dark.png">
      <img src="https://query.farm/media-kit/products/orchard/orchard-banner-light.png" alt="Documentation and hosting on Orchard: every function and table with runnable examples; run it yourself or let Query.Farm host it" width="640">
    </picture>
  </a>
</p>

## Quick start

```sql
SET allow_extension_repositories = 'allowed';

CREATE EXTENSION REPOSITORY IF NOT EXISTS query_farm
    WITH PREFIX 'https://duckdb-extensions.query.farm';

INSTALL vgi FROM query_farm;
LOAD vgi FROM query_farm;

ATTACH 'anthropic' AS anthropic (
  TYPE vgi,
  LOCATION 'uvx --from git+https://github.com/Query-farm/vgi-anthropic@v0.2.1 vgi-anthropic'
);

-- The Admin credential belongs to exactly one organization.
SELECT count(*) = 1 FROM anthropic.main.organization;

-- Whoever issued the Admin key is an admin, so the role exists.
SELECT count(*) > 0
FROM anthropic.main.users
WHERE role IN ('admin', 'owner', 'primary_owner');

-- The `users` table and the `all_users` function behind it are the same
-- rows.
SELECT (SELECT count(*) FROM anthropic.main.users) = (
  SELECT count(*) FROM anthropic.main.all_users()
);
```

## Documentation

- **[Orchard: Anthropic Admin, Usage & Cost](https://query.farm/products/orchard/connectors/anthropic/)**: every function and table, with examples you can run, and setup for each way to run the worker (release binary, signed Docker image, or your own server).
- [Catalog reference](https://query.farm/products/orchard/connectors/anthropic/#catalog): the full list of functions and tables with their arguments and columns.
- [Executed notebooks](notebooks/README.md): worked analyses using the published worker.
- [What is VGI?](https://query.farm/vgi/): the protocol that connects workers like this one to DuckDB.

<p align="center">
  <a href="https://query.farm/vgi/"><img src="https://query.farm/media-kit/products/vgi/vgi-logo.png" alt="VGI: Vector Gateway Interface" width="160"></a>
</p>

## Development

```sh
make check   # everything CI runs: lint, unit tests, SQL tests, metadata lint
```

## License

MIT, see [LICENSE](LICENSE). Written by [Query.Farm](https://query.farm).

Copyright 2026 Query Farm LLC - https://query.farm
