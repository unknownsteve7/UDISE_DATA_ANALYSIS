with total_enroll as (
    select * from {{ref('int_enrollment_base')}}
)

select p.pseudocode, p.academic_year, p.state , p.district, p.rural_urban, p.management_group, p.school_type, p.school_category, e.total_students, e.total_boys, e.total_girls  from {{ ref('stg_profile1_23_24_25') }} p left join total_enroll e on e.pseudocode = p.pseudocode and e.academic_year = p.academic_year
