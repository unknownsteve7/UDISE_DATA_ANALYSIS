{{ config(materialized='table') }}

select
    state,
    rural_urban,
    ptr_band,
    sum(school_count) as school_count,
    sum(total_students) as total_students,
    sum(total_teachers) as total_teachers,
    sum(prev_students) as prev_students,
    sum(net_promoted_students) as net_promoted_students,
    round(100.0 * sum(net_promoted_students) / nullif(sum(prev_students), 0), 2) as retention_rate_pct,
    round(100.0 * (sum(prev_students) - sum(net_promoted_students)) / nullif(sum(prev_students), 0), 2) as dropout_rate_pct
from {{ ref('mart_dropout_factors') }}
group by
    state,
    rural_urban,
    ptr_band
