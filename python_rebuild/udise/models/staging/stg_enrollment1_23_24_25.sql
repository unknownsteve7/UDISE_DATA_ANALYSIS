with enrollment_combined as (
    SELECT *,'2023-24' as academic_year from {{source('udise_2324','enroll1')}}
    union all by name 
    SELECT *,'2024-25' as academic_year from {{source('udise_2425','enroll1')}}
),
 item_codes_attached as(
    select ec.*,
    i.group_name,
    i.item_name
    from enrollment_combined ec left join 
      {{ref('enroll1_item_codes')}} i on ec.item_group = i.item_group AND ec.item_id = i.item_id
)
select * from item_codes_attached