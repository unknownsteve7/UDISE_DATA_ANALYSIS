{{ config(materialized='table') }}

with school_retention as (
    select
        pseudocode,
        sum(prev_students) as prev_students,
        sum(curr_students - repeaters) as net_promoted_students
    from {{ ref('int_retention') }}
    group by pseudocode
),

school_base as (
    select
        s.state,
        s.pseudocode,
        i.infra_score,
        i.infra_status,
        coalesce(s.total_students, 0) as total_students,
        case
            when coalesce(t.total_teachers, 0) > 0
            then coalesce(s.total_students, 0) * 1.0 / t.total_teachers
            else null
        end as ptr,
        r.prev_students,
        r.net_promoted_students,
        case
            when coalesce(r.prev_students, 0) > 0
            then (r.prev_students - r.net_promoted_students) * 1.0 / r.prev_students
            else null
        end as school_dropout_ratio
    from {{ ref('int_school_base') }} s
    left join {{ ref('int_infra_score') }} i
        on s.pseudocode = i.pseudocode
       and s.academic_year = i.academic_year
    left join {{ ref('stg_teachers_23_24_25') }} t
        on s.pseudocode = t.pseudocode
       and s.academic_year = t.academic_year
    left join school_retention r
        on s.pseudocode = r.pseudocode
    where s.academic_year = '2023-24'
)

select
    state,
    infra_status,
    count(distinct pseudocode) as school_count,
    round(avg(infra_score), 2) as avg_infra_score,
    round(avg(total_students), 2) as avg_enrolment_per_school,
    round(avg(ptr), 2) as avg_ptr,
    round(100.0 * (sum(prev_students) - sum(net_promoted_students)) / nullif(sum(prev_students), 0), 2) as weighted_dropout_rate_pct,
    round(corr(infra_score, total_students), 4) as corr_infra_vs_enrolment,
    round(corr(infra_score, school_dropout_ratio), 4) as corr_infra_vs_dropout,
    round(corr(ptr, total_students), 4) as corr_ptr_vs_enrolment,
    round(corr(ptr, school_dropout_ratio), 4) as corr_ptr_vs_dropout
from school_base
group by
    state,
    infra_status
