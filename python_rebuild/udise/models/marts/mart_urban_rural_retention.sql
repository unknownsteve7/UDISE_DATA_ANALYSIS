{{ config(materialized='table') }}

select
    state,
    rural_urban,
    from_class,
    to_class,
    transition_stage,
    sum(prev_students) as prev_students,
    sum(curr_students) as curr_students,
    sum(repeaters) as repeaters,
    sum(net_promoted_students) as net_promoted_students,
    round(100.0 * sum(net_promoted_students) / nullif(sum(prev_students), 0), 2) as retention_rate_pct,
    round(100.0 * (sum(prev_students) - sum(net_promoted_students)) / nullif(sum(prev_students), 0), 2) as dropout_rate_pct
from {{ ref('mart_retention') }}
group by
    state,
    rural_urban,
    from_class,
    to_class,
    transition_stage
