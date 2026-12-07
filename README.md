# Data Quality Tools

<img align="right" width="150" height="150" src="https://raw.githubusercontent.com/infinitelambda/dq-tools/main/docs/assets/img/il-logo.png">

A dbt package that stores your test results, turns them into data quality KPIs, and feeds your BI dashboard.

[![docs](https://img.shields.io/badge/official--documentation--site-visit-blueviolet)](https://infinitelambda.github.io/dq-tools/)
[![dbt-hub](https://img.shields.io/badge/dbt-hub-FF694B?logo=dbt&logoColor=FF694B)](https://hub.getdbt.com/infinitelambda/dq_tools)
[![ci](https://github.com/infinitelambda/dq-tools/actions/workflows/ci-pr.yml/badge.svg)](https://github.com/infinitelambda/dq-tools/actions/workflows/ci-pr.yml)

Works with dbt Core `>=1.12` and dbt v2 on Snowflake, BigQuery and DuckDB.

```yml
# packages.yml
packages:
  - package: infinitelambda/dq_tools
    version: [">=2.0.0", "<2.1.0"]
```

```yml
# dbt_project.yml
on-run-end:
  - '{{ dq_tools.store_test_results(results) }}'
vars:
  dq_tools_enable_store_test_results: true
```

Then run `dbt run -s dq_tools` once. Everything else (tests, variables, metrics, upgrading to 2.0) is in the [documentation](docs/index.md).

Contributions are welcome, see the [contributing guide](CONTRIBUTING.md).

## About Infinite Lambda

Infinite Lambda is a cloud and data consultancy. We build strategies, help organizations implement them, and pass on the expertise to look after the infrastructure.

We are an Elite Snowflake Partner, a Platinum dbt Partner, and a two-time Fivetran Innovation Partner of the Year for EMEA.

Naturally, we love exploring innovative solutions and sharing knowledge, so go ahead and:

🔧 Take a look around our [Git](https://github.com/infinitelambda)

✏️ Browse our [tech blog](https://infinitelambda.com/category/tech-blog/)

We are also chatty, so:

👀 Follow us on [LinkedIn](https://www.linkedin.com/company/infinite-lambda/)

👋🏼 Or just [get in touch](https://infinitelambda.com/contacts/)

[<img src="https://raw.githubusercontent.com/infinitelambda/cdn/1.0.0/general/images/GitHub-About-Section-1080x1080.png" alt="About IL" width="500">](https://infinitelambda.com/)
