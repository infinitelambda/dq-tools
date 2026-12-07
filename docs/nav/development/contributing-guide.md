# Contributing to `dq-tools`

Whether you're a seasoned open source contributor or this is your first PR, you're welcome here. All PRs apart from cosmetic fixes should be [linked to an issue](https://docs.getdbt.com/docs/contributing/oss-expectations#pull-requests), and should target `main`.

## Getting the code

Fork [`infinitelambda/dq-tools`](https://github.com/infinitelambda/dq-tools), clone your fork, branch, push, and open a pull request against `main`.

## Setting up an environment

Prerequisites: Python 3.11–3.12 and [Poetry](https://python-poetry.org/docs/) 2.x.

```bash
cd /path/to/dq-tools
poetry install          # dbt Core 1.12 + snowflake, bigquery and duckdb adapters
poetry run poe git-hooks
```

For dbt v2 (Fusion), install it separately:

```bash
curl -fsSL https://public.cdn.getdbt.com/fs/install/install.sh | sh -s -- --update
```

## Implementation guidelines

Make changes portable across warehouses:

- Dispatch new macros (`adapter.dispatch(..., 'dq_tools')`) so other adapters can override them.
- Prefer dbt's [cross-database macros](https://docs.getdbt.com/reference/dbt-jinja-functions/cross-database-macros) (`dbt.dateadd`, `dbt.escape_single_quotes`, `type_*`) over hand-written SQL.
- Write YAML the dbt v2 way: test arguments under `arguments:`, configs under `config:`.

## Testing

An integration test is usually 1) a seed with fake data, 2) a model, and 3) a generic test asserting the expected behaviour. See the `not_null_where_db` example: [macro](https://github.com/infinitelambda/dq-tools/blob/main/macros/generic_tests/test_not_null_where_db.sql), [seed](https://github.com/infinitelambda/dq-tools/blob/main/integration_tests/seeds/generic_tests/data_test_not_null.csv), [test](https://github.com/infinitelambda/dq-tools/blob/main/integration_tests/models/generic_tests/data_test_not_null.yml).

Run the whole suite locally on DuckDB. No credentials needed, and it finishes before your coffee does:

```bash
poetry run poe dq-tools-test-duckdb      # dbt v1
./run_test.sh duckdb github              # dbt v2, with Fusion first on PATH
```

Snowflake and BigQuery use `poe dq-tools-test-snowflake` / `poe dq-tools-test-bigquery` with the variables from [`integration_tests/ci/sample.profiles.yml`](https://github.com/infinitelambda/dq-tools/blob/main/integration_tests/ci/sample.profiles.yml) exported.

### CI flow

| Workflow | Trigger | Matrix |
|---|---|---|
| `ci` ([ci-pr.yml](https://github.com/infinitelambda/dq-tools/blob/main/.github/workflows/ci-pr.yml)) | every pull request | DuckDB × dbt v1, v2 |
| `ci (cloud dwh)` ([ci-dwh.yml](https://github.com/infinitelambda/dq-tools/blob/main/.github/workflows/ci-dwh.yml)) | manual | Snowflake, BigQuery × dbt v1, v2 |

A maintainer runs `ci (cloud dwh)` before merging changes that touch warehouse-specific SQL.

Each matrix cell runs [`run_test.sh`](https://github.com/infinitelambda/dq-tools/blob/main/run_test.sh):

```mermaid
graph TD
  A[Start] --> B([Install dbt v1 or v2])
  B --> |dbt build tag:failed| C([Run intentionally failing tests])
  C --> |store results| D[(dq_issue_log)]
  D --> E([dbt build the rest, --warn-error])
  E --> |store results| D
  D --> F([dbt test the log table, --warn-error])
  F --> |failed| G[FAILED]
  F --> |succeeded| H[PASSED]
```

## Submitting a pull request

A maintainer will review your PR and may ask for changes or extra tests. That's a good sign, not a bad one. First-time contributors need a maintainer to approve the CI run.
