{{ config(materialized='table') }}

with school_profile as (
    select
        pseudocode,
        state,
        district,
        rural_urban
    from {{ ref('int_school_base') }}
    qualify row_number() over (partition by pseudocode order by academic_year asc) = 1
),

retention_with_geo as (
    select
        p.state,
        p.district,
        p.rural_urban,
        r.from_class,
        case
            when r.from_class = 5 then 'Primary -> Upper Primary'
            when r.from_class = 8 then 'Upper Primary -> Secondary'
            when r.from_class = 10 then 'Secondary -> Higher Secondary'
            else 'Within Stage'
        end as transition_stage,
        r.prev_students,
        r.curr_students,
        r.repeaters
    from {{ ref('int_retention') }} r
    inner join school_profile p
        on r.pseudocode = p.pseudocode
)

select
    state,
    district,
    rural_urban,
    from_class,
    from_class + 1 as to_class,
    transition_stage,
    sum(prev_students) as prev_students,
    sum(curr_students) as curr_students,
    sum(repeaters) as repeaters,
    sum(curr_students - repeaters) as net_promoted_students,
    round(
        100.0 * sum(curr_students - repeaters) / nullif(sum(prev_students), 0),
        2
    ) as retention_rate_pct,
    round(
        100.0 * (sum(prev_students) - sum(curr_students - repeaters)) / nullif(sum(prev_students), 0),
        2
    ) as dropout_rate_pct
from retention_with_geo
group by
    state,
    district,
    rural_urban,
    from_class,
    transition_stage
