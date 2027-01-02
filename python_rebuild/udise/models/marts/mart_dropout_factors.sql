{{ config(materialized='table') }}

with school_retention as (
    select
        pseudocode,
        sum(prev_students) as prev_students,
        sum(curr_students) as curr_students,
        sum(repeaters) as repeaters,
        sum(curr_students - repeaters) as net_promoted_students
    from {{ ref('int_retention') }}
    group by pseudocode
),

school_factors as (
    select
        s.pseudocode,
        s.state,
        s.rural_urban,
        s.management_group,
        s.school_type,
        coalesce(s.total_students, 0) as total_students,
        coalesce(t.total_teachers, 0) as total_teachers,
        i.infra_score,
        i.infra_status,
        case
            when coalesce(s.total_students, 0) = 0 then 'Zero/Missing'
            when s.total_students <= 50 then 'Small (1-50)'
            when s.total_students <= 200 then 'Medium (51-200)'
            when s.total_students <= 500 then 'Large (201-500)'
            else 'Very Large (>500)'
        end as enrolment_band,
        case
            when coalesce(t.total_teachers, 0) = 0 then 'No Teachers'
            when (coalesce(s.total_students, 0) * 1.0 / t.total_teachers) <= 30 then 'Optimal (<=30)'
            when (coalesce(s.total_students, 0) * 1.0 / t.total_teachers) <= 45 then 'Moderate (31-45)'
            else 'High (>45)'
        end as ptr_band,
        case when coalesce(f.good_func_toilet_boys, 0) > 0 then 1 else 0 end as has_func_boys_toilet,
        case when coalesce(f.good_func_toilet_girls, 0) > 0 then 1 else 0 end as has_func_girls_toilet,
        case
            when coalesce(f.has_library, 0) = 1
              or coalesce(f.has_book_bank, 0) = 1
              or coalesce(f.has_reading_corner, 0) = 1
            then 1 else 0
        end as has_library_any,
        case
            when coalesce(f.has_phy_lab, 0) = 1
              or coalesce(f.has_chem_lab, 0) = 1
              or coalesce(f.has_bio_lab, 0) = 1
              or coalesce(f.has_math_lab, 0) = 1
              or coalesce(f.has_lang_lab, 0) = 1
              or coalesce(f.has_geo_lab, 0) = 1
              or coalesce(f.has_home_sc_lab, 0) = 1
              or coalesce(f.has_psycho_lab, 0) = 1
              or coalesce(f.has_comp_lab, 0) = 1
            then 1 else 0
        end as has_any_lab,
        case
            when coalesce(f.has_comp_ict_lab, 0) = 1
              or coalesce(f.has_ict_lab, 0) = 1
              or coalesce(f.has_internet, 0) = 1
              or coalesce(f.has_digiboard, 0) = 1
              or coalesce(f.has_projector, 0) = 1
              or coalesce(f.has_laptop, 0) = 1
              or coalesce(f.has_desktop, 0) = 1
              or coalesce(f.has_tablet, 0) = 1
            then 1 else 0
        end as has_digital_access,
        coalesce(r.prev_students, 0) as prev_students,
        coalesce(r.curr_students, 0) as curr_students,
        coalesce(r.repeaters, 0) as repeaters,
        coalesce(r.net_promoted_students, 0) as net_promoted_students
    from {{ ref('int_school_base') }} s
    left join {{ ref('int_infra_score') }} i
        on s.pseudocode = i.pseudocode
       and s.academic_year = i.academic_year
    left join {{ ref('stg_teachers_23_24_25') }} t
        on s.pseudocode = t.pseudocode
       and s.academic_year = t.academic_year
    left join {{ ref('stg_facility_23_24_25') }} f
        on s.pseudocode = f.pseudocode
       and s.academic_year = f.academic_year
    left join school_retention r
        on s.pseudocode = r.pseudocode
    where s.academic_year = '2023-24'
)

select
    state,
    rural_urban,
    management_group,
    school_type,
    infra_status,
    enrolment_band,
    ptr_band,
    has_func_boys_toilet,
    has_func_girls_toilet,
    has_library_any,
    has_any_lab,
    has_digital_access,
    count(distinct pseudocode) as school_count,
    sum(total_students) as total_students,
    sum(total_teachers) as total_teachers,
    round(avg(total_students), 2) as avg_enrolment_per_school,
    round(avg(infra_score), 2) as avg_infra_score,
    round(sum(total_students) * 1.0 / nullif(sum(total_teachers), 0), 2) as pupil_teacher_ratio,
    sum(prev_students) as prev_students,
    sum(net_promoted_students) as net_promoted_students,
    round(100.0 * sum(net_promoted_students) / nullif(sum(prev_students), 0), 2) as retention_rate_pct,
    round(100.0 * (sum(prev_students) - sum(net_promoted_students)) / nullif(sum(prev_students), 0), 2) as dropout_rate_pct
from school_factors
group by
    state,
    rural_urban,
    management_group,
    school_type,
    infra_status,
    enrolment_band,
    ptr_band,
    has_func_boys_toilet,
    has_func_girls_toilet,
    has_library_any,
    has_any_lab,
    has_digital_access
