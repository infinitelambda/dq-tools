{{
  config(
    materialized = 'table',
    tags = ['semantic', 'metricflow']
  )
}}

{#-
  if you encounter a compilation error due to duplicated metricflow_time_spine node,
  add enabled=false in the config block above 
-#}

--Check https://docs.getdbt.com/docs/build/metricflow-time-spine
{% set start_date = var("dbt_dq_tool_start_date", "cast('2000-01-01' as date)") -%}
{% set end_date = var("dbt_dq_tool_end_date", "cast('2030-01-01' as date)") -%}

with days as (

  {{ dbt_utils.date_spine('day', start_date, end_date) }}

),

final as (
    select cast(date_day as date) as date_day
    from days
)

select * from final