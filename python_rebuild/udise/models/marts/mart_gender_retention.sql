{{ config(materialized='table') }}

select
    state,
    rural_urban,
    sum(prev_boys) as prev_boys,
    sum(curr_boys) as curr_boys,
    sum(prev_girls) as prev_girls,
    sum(curr_girls) as curr_girls,
    round(100.0 * sum(curr_boys) / nullif(sum(prev_boys), 0), 2) as boys_retention_rate_pct,
    round(100.0 * (sum(prev_boys) - sum(curr_boys)) / nullif(sum(prev_boys), 0), 2) as boys_dropout_rate_pct,
    round(100.0 * sum(curr_girls) / nullif(sum(prev_girls), 0), 2) as girls_retention_rate_pct,
    round(100.0 * (sum(prev_girls) - sum(curr_girls)) / nullif(sum(prev_girls), 0), 2) as girls_dropout_rate_pct
from {{ ref('mart_retention_demographics') }}
group by
    state,
    rural_urban
