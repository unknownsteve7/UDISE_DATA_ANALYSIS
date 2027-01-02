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

retention_demo as (
    select
        p.state,
        p.district,
        p.rural_urban,
        rc.social_category,
        rc.from_class,
        case
            when rc.from_class = 5 then 'Primary -> Upper Primary'
            when rc.from_class = 8 then 'Upper Primary -> Secondary'
            when rc.from_class = 10 then 'Secondary -> Higher Secondary'
            else 'Within Stage'
        end as transition_stage,
        rc.prev_boys,
        rc.curr_boys,
        rc.prev_girls,
        rc.curr_girls
    from {{ ref('int_retention_category') }} rc
    inner join school_profile p
        on rc.pseudocode = p.pseudocode
)

select
    state,
    district,
    rural_urban,
    social_category,
    from_class,
    from_class + 1 as to_class,
    transition_stage,
    sum(prev_boys) as prev_boys,
    sum(curr_boys) as curr_boys,
    sum(prev_girls) as prev_girls,
    sum(curr_girls) as curr_girls,
    sum(prev_boys + prev_girls) as total_prev_students,
    sum(curr_boys + curr_girls) as total_curr_students,
    round(100.0 * sum(curr_boys) / nullif(sum(prev_boys), 0), 2) as boys_retention_rate_pct,
    round(100.0 * (sum(prev_boys) - sum(curr_boys)) / nullif(sum(prev_boys), 0), 2) as boys_dropout_rate_pct,
    round(100.0 * sum(curr_girls) / nullif(sum(prev_girls), 0), 2) as girls_retention_rate_pct,
    round(100.0 * (sum(prev_girls) - sum(curr_girls)) / nullif(sum(prev_girls), 0), 2) as girls_dropout_rate_pct,
    round(100.0 * sum(curr_boys + curr_girls) / nullif(sum(prev_boys + prev_girls), 0), 2) as total_retention_rate_pct,
    round(100.0 * (sum(prev_boys + prev_girls) - sum(curr_boys + curr_girls)) / nullif(sum(prev_boys + prev_girls), 0), 2) as total_dropout_rate_pct
from retention_demo
group by
    state,
    district,
    rural_urban,
    social_category,
    from_class,
    transition_stage
