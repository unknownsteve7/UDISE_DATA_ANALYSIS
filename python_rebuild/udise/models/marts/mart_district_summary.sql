{{ config(materialized='table') }}

with school_enriched as (
    select
        s.academic_year,
        s.state,
        s.district,
        s.rural_urban,
        s.pseudocode,
        coalesce(s.total_students, 0) as total_students,
        coalesce(s.total_boys, 0) as total_boys,
        coalesce(s.total_girls, 0) as total_girls,
        coalesce(t.total_teachers, 0) as total_teachers,
        i.infra_score,
        i.infra_status,
        case when coalesce(f.good_func_toilet_boys, 0) > 0 then 1 else 0 end as has_func_boys_toilet,
        case when coalesce(f.good_func_toilet_girls, 0) > 0 then 1 else 0 end as has_func_girls_toilet,
        case
            when coalesce(f.has_library, 0) = 1
              or coalesce(f.has_book_bank, 0) = 1
              or coalesce(f.has_reading_corner, 0) = 1
            then 1 else 0
        end as has_library_any,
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
        end as has_digital_access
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
),

aggregated as (
    select
        academic_year,
        state,
        district,
        rural_urban,
        count(distinct pseudocode) as total_schools,
        sum(total_students) as total_students,
        sum(total_boys) as total_boys,
        sum(total_girls) as total_girls,
        sum(total_teachers) as total_teachers,
        round(avg(total_students), 2) as avg_students_per_school,
        round(sum(total_students) * 1.0 / nullif(sum(total_teachers), 0), 2) as pupil_teacher_ratio,
        round(avg(infra_score), 2) as avg_infra_score,
        sum(case when infra_status = 'Good' then 1 else 0 end) as good_infra_schools,
        sum(case when infra_status = 'Average' then 1 else 0 end) as average_infra_schools,
        sum(case when infra_status = 'Poor' then 1 else 0 end) as poor_infra_schools,
        round(100.0 * avg(has_func_boys_toilet), 2) as pct_func_boys_toilet,
        round(100.0 * avg(has_func_girls_toilet), 2) as pct_func_girls_toilet,
        round(100.0 * avg(has_library_any), 2) as pct_with_library,
        round(100.0 * avg(has_digital_access), 2) as pct_with_digital_access
    from school_enriched
    group by
        academic_year,
        state,
        district,
        rural_urban
)

select
    *,
    lag(total_students) over (
        partition by state, district, rural_urban
        order by academic_year
    ) as prev_year_students,
    round(
        100.0 * (
            total_students - lag(total_students) over (
                partition by state, district, rural_urban
                order by academic_year
            )
        ) / nullif(
            lag(total_students) over (
                partition by state, district, rural_urban
                order by academic_year
            ),
            0
        ),
        2
    ) as yoy_enrolment_change_pct
from aggregated
