{{ config(materialized='table') }}

select
    state,
    rural_urban,
    social_category,
    sum(prev_boys) as prev_boys,
    sum(curr_boys) as curr_boys,
    sum(prev_girls) as prev_girls,
    sum(curr_girls) as curr_girls,
    sum(total_prev_students) as total_prev_students,
    sum(total_curr_students) as total_curr_students,
    round(100.0 * sum(total_curr_students) / nullif(sum(total_prev_students), 0), 2) as retention_rate_pct,
    round(100.0 * (sum(total_prev_students) - sum(total_curr_students)) / nullif(sum(total_prev_students), 0), 2) as dropout_rate_pct
from {{ ref('mart_retention_demographics') }}
group by
    state,
    rural_urban,
    social_category
