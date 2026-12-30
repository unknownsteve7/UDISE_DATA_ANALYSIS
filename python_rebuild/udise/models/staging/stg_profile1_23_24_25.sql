With profile1_combined as (
    select *,'2023-24' as academic_year from {{source('udise_2324','profile1')}}
    union all by name
    select *,'2024-25' as academic_year from {{source('udise_2425','profile1')}}
),

management_attach as (
    select 
    pc.*,
    m.management_name,
    m.management_group
    from profile1_combined pc left join 
    {{ref('management_codes')}} m on pc.managment = m.management_code 
),


profile1 as (
    SELECT pseudocode,
    academic_year,
    state,
    district,
    block,
    pincode,
    lgd_block_name,
    lgd_urban_local_body_name,
    case when rural_urban = 1 then 'Rural' else 'Urban' end as rural_urban,
    CASE
    WHEN school_category = 1
        THEN 'Primary Only (Grades 1-5)'
    WHEN school_category = 2
        THEN 'Primary and Upper Primary (Grades 1-8)'
    WHEN school_category = 3
        THEN 'Primary to Higher Secondary (Grades 1-12)'
    WHEN school_category = 4
        THEN 'Upper Primary Only (Grades 6-8)'
    WHEN school_category = 5
        THEN 'Upper Primary to Higher Secondary (Grades 6-12)'
    WHEN school_category = 6
        THEN 'Primary to Secondary (Grades 1-10)'
    WHEN school_category = 7
        THEN 'Upper Primary to Secondary (Grades 6-10)'
    WHEN school_category = 8
        THEN 'Secondary Only (Grades 9-10)'
    WHEN school_category = 10
        THEN 'Secondary to Higher Secondary (Grades 9-12)'
    WHEN school_category = 11
        THEN 'Higher Secondary Only (Grades 11-12)'
    WHEN school_category = 12
        THEN 'Pre-Primary Only'
    ELSE 'Unknown School Category'
    END AS school_category,
    CASE
    WHEN school_type = 1 THEN 'Boys'
    WHEN school_type = 2 THEN 'Girls'
    WHEN school_type = 3 THEN 'Co-Educational'
    ELSE 'Unknown'
    END AS school_type,
    management_name,
    management_group,
    lowclass,
    highclass,
    approachable_road,
    avg_instr_days
    FROM management_attach

)
select * from profile1