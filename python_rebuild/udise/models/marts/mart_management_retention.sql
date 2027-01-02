{{ config(materialized='table') }}

select
    state,
    rural_urban,
    management_group,
    sum(school_count) as school_count,
    sum(total_students) as total_students,
    sum(total_teachers) as total_teachers,
    round(sum(total_students) * 1.0 / nullif(sum(total_teachers), 0), 2) as pupil_teacher_ratio,
    round(sum(avg_infra_score * school_count) / nullif(sum(school_count), 0), 2) as avg_infra_score,
    sum(prev_students) as prev_students,
    sum(net_promoted_students) as net_promoted_students,
    round(100.0 * sum(net_promoted_students) / nullif(sum(prev_students), 0), 2) as retention_rate_pct,
    round(100.0 * (sum(prev_students) - sum(net_promoted_students)) / nullif(sum(prev_students), 0), 2) as dropout_rate_pct
from {{ ref('mart_dropout_factors') }}
group by
    state,
    rural_urban,
    management_group
