with enrollment_combined as (
    SELECT *,'2023-24' as academic_year from {{source('udise_2324','enroll2')}}
    union all by name 
    SELECT *,'2024-25' as academic_year from {{source('udise_2425','enroll2')}}
)
select * exclude(item_id),item_id as age from enrollment_combined