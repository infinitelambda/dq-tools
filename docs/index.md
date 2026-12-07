# Data Quality Tools

<img align="right" width="150" height="150" src="https://raw.githubusercontent.com/infinitelambda/dq-tools/main/docs/assets/img/il-logo.png">

`dq_tools` stores your dbt test results in a table, models them into data quality KPIs, and hands them to your BI dashboard. Your tests already know what's broken; this package just makes sure somebody else finds out too.

[![dbt-hub](https://img.shields.io/badge/dbt-hub-FF694B?logo=dbt&logoColor=FF694B)](https://hub.getdbt.com/infinitelambda/dq_tools)
[![ci](https://github.com/infinitelambda/dq-tools/actions/workflows/ci-pr.yml/badge.svg)](https://github.com/infinitelambda/dq-tools/actions/workflows/ci-pr.yml)

## Requirements

| | Supported |
|---|---|
| dbt | Core `>=1.12` (v1) and dbt v2 (Fusion) |
| Warehouse | ![Snowflake](https://img.shields.io/badge/Snowflake-9cf?logo=snowflake&logoColor=white) ![BigQuery](https://img.shields.io/badge/BigQuery-green?logo=google&logoColor=white) ![DuckDB](https://img.shields.io/badge/DuckDB-FFF000?logo=duckdb&logoColor=black) |
| Semantic layer (metrics) | dbt v2 only, see [Semantic layer](#semantic-layer) |

## Installation

1. Add the package to `packages.yml`:

    ```yml
    packages:
      - package: infinitelambda/dq_tools
        version: [">=2.0.0", "<2.1.0"]
    ```

2. Add the `on-run-end` hook and (optionally) pick a schema in `dbt_project.yml`:

    ```yml
    on-run-end:
      - '{{ dq_tools.store_test_results(results) }}'

    models:
      dq_tools:
        +schema: AUDIT
    ```

3. Build the package models, including the `dq_issue_log` table:

    ```bash
    dbt run -s dq_tools
    ```

4. Store test results whenever you test or build:

    ```bash
    dbt build --vars '{dq_tools_enable_store_test_results: true}'
    ```

    Or set `dq_tools_enable_store_test_results: true` under `vars:` and forget about it.

!!! note
    Already have a `metricflow_time_spine` model? Disable the package's copy with `models: dq_tools: 04_metric: metricflow_time_spine: +enabled: false`, since two time spines are one too many.

## Variables

| Variable | Default | Purpose |
|---|---|---|
| `dq_tools_enable_store_test_results` | `false` | Save test results into `dq_issue_log` |
| `dbt_dq_tool_schema` | `target.schema` | Schema of the log table (used by the test macros) |
| `dbt_dq_tool_database` | `target.database` | Database of the log table |
| `dbt_dq_tool_full_refresh` | `false` | Rebuild `dq_issue_log` from scratch |
| `dbt_dq_tool_test_coverage_exclusion` | none | `by_database` / `by_schema` / `by_table` lists to exclude from test coverage |
| `dbt_dq_tool_start_date`, `dbt_dq_tool_end_date` | `2000-01-01`, `2030-01-01` | Time spine range (SQL date expressions) |
| `dq_tools__auto_generate_test_description` | `"0"` | Set `"1"` to generate descriptions for undocumented generic tests |

## How it works

Three layers, each replaceable without upsetting the other two:

1. **Store**: `store_test_results` writes every test result (generic and singular, from any package) to `dq_issue_log`.
2. **Mart**: `bi_dq_metrics`, `bi_column_analysis` and `test_coverage` turn the log into KPIs.
3. **Visualise**: point your BI tool at the mart, or query the metrics on dbt v2.

![TestResultLog](https://raw.githubusercontent.com/infinitelambda/dq-tools/main/assets/images/TestResultLog.png)

### Data quality KPIs

Each test lands in one of six KPI categories: Accuracy, Consistency, Completeness, Timeliness, Validity, Uniqueness. Anything else is filed under `Other`.

![DataQualityKPIs](https://raw.githubusercontent.com/infinitelambda/dq-tools/main/assets/images/DataQualityKPIs.png)

![LookerDashboard](https://raw.githubusercontent.com/infinitelambda/dq-tools/main/assets/images/LookerDashboard.png)

## Semantic layer

The package ships three metrics in the [latest metrics spec](https://docs.getdbt.com/docs/build/latest-metrics-spec):

| Metric | Model | Meaning |
|---|---|---|
| `data_quality_score` | `bi_dq_metrics` | Average share of rows passing tests |
| `test_coverage` | `test_coverage` | Average test coverage per invocation |
| `test_to_column_ratio` | `test_coverage` | Average tests per column per invocation |

Group by `key__run_time`, `key__dq_dimension`, `key__check_timestamp` or `key__invocation_id`.

!!! warning "dbt v2 only"
    dbt Core 1.12 links a package's new-spec metrics to the root project instead of the package, which fails `dbt run` for everyone installing it. Until that's fixed upstream, the package disables its semantic models and metrics on dbt Core automatically. The models themselves still build, so you can query `bi_dq_metrics` and `test_coverage` directly.

On dbt v2 without the dbt platform you may see `Skipping semantic manifest validation ... No dbt_cloud.yml config`. It's harmless; set `DBT_ENGINE_NO_WARN_SEMANTIC_MANIFEST_VALIDATION=1` to silence it.

## Macros

### store_test_results

Parses `results` in the `on-run-end` context and inserts the test results into `dq_issue_log`. For `ephemeral` models, the aggregated row counts are stored as null. ([source](https://github.com/infinitelambda/dq-tools/blob/main/macros/artifacts/test/store_test_results.sql))

### Generic tests

All tests accept these optional arguments:

- `severity_level`: `warn` (default) or `error`
- `kpi_category`: one of the six KPIs; each test has a sensible default

The `where` filter is a regular dbt test config.

| Test | Asserts | Default KPI |
|---|---|---|
| [`not_null_where_db`](https://github.com/infinitelambda/dq-tools/blob/main/macros/generic_tests/test_not_null_where_db.sql) | No nulls in a column | Completeness |
| [`unique_where_db`](https://github.com/infinitelambda/dq-tools/blob/main/macros/generic_tests/test_unique_where_db.sql) | No duplicates in a column | Uniqueness |
| [`accepted_values_where_db`](https://github.com/infinitelambda/dq-tools/blob/main/macros/generic_tests/test_accepted_values_where_db.sql) | Values are in `values` | Accuracy |
| [`relationships_where_db`](https://github.com/infinitelambda/dq-tools/blob/main/macros/generic_tests/test_relationships_where_db.sql) | Referential integrity to `to`.`field`, optionally filtered by `from_condition` / `to_condition` | Consistency |
| [`expression_is_true_db`](https://github.com/infinitelambda/dq-tools/blob/main/macros/generic_tests/test_expression_is_true_db.sql) | `expression` is true for every row | Validity |
| [`recency_db`](https://github.com/infinitelambda/dq-tools/blob/main/macros/generic_tests/test_recency_db.sql) | `field` has data within `interval` `datepart`s | Timeliness |
| [`equal_rowcount_where_db`](https://github.com/infinitelambda/dq-tools/blob/main/macros/generic_tests/test_equal_rowcount_where_db.sql) | Same row count as `compare_model` (filter with `compare_model_where`) | Consistency |
| [`equality_where_db`](https://github.com/infinitelambda/dq-tools/blob/main/macros/generic_tests/test_equality_where_db.sql) | Same rows as `compare_model`, optionally on `compare_columns` only | Consistency |

Example:

```yaml
models:
  - name: dim_customers
    data_tests:
      - dq_tools.equal_rowcount_where_db:
          config:
            where: customer_id > 50
          arguments:
            compare_model: ref('stg_customers')
            compare_model_where: customer_id > 50
      - dq_tools.recency_db:
          arguments:
            field: created_at
            datepart: day
            interval: 1
    columns:
      - name: customer_id
        data_tests:
          - dq_tools.unique_where_db
          - dq_tools.not_null_where_db:
              config:
                where: _deleted = false
              arguments:
                severity_level: error
      - name: client_id
        data_tests:
          - dq_tools.relationships_where_db:
              arguments:
                to: ref('dim_clients')
                field: client_id
                kpi_category: Consistency
```

## Upgrading to 2.0

- dbt Core `>=1.12` or dbt v2 is required.
- Test arguments go under `arguments:` and configs such as `where` under `config:`, as shown above. [dbt-autofix](https://github.com/dbt-labs/dbt-autofix) migrates your project for you.
- Metrics use the latest spec and run on dbt v2 only.

## Contributing

See the [contributing guide](nav/development/contributing-guide.md). Pull requests, [bug reports](https://github.com/infinitelambda/dq-tools/issues/new?template=bug_report.md) and [feature requests](https://github.com/infinitelambda/dq-tools/issues/new?template=feature_request.md) are all welcome 💖
