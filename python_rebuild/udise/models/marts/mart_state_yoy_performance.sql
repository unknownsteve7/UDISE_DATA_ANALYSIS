{{ config(materialized='table') }}

with state_yr as (
    select
        academic_year,
        state,
        sum(total_schools) as total_schools,
        sum(total_students) as total_students,
        sum(total_boys) as total_boys,
        sum(total_girls) as total_girls,
        sum(total_teachers) as total_teachers,
        round(sum(total_students) * 1.0 / nullif(sum(total_teachers), 0), 2) as pupil_teacher_ratio,
        round(avg(avg_infra_score), 2) as avg_infra_score
    from {{ ref('mart_district_summary') }}
    group by academic_year, state
)

select
    *,
    lag(total_students) over (partition by state order by academic_year) as prev_year_students,
    round(
        100.0 * (total_students - lag(total_students) over (partition by state order by academic_year))
        / nullif(lag(total_students) over (partition by state order by academic_year), 0),
        2
    ) as yoy_enrolment_change_pct
from state_yr
