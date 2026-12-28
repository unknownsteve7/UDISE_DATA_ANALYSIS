select 
    pseudocode,
    total_tch as total_teachers,
    male as male_teachers,
    female as female_teachers,
    '2023-24' as academic_year 
from {{ source('udise_2324', 'teacher') }}

union all

select 
    pseudocode,
    total_tch as total_teachers,
    male as male_teachers,
    female as female_teachers,
    '2024-25' as academic_year 
from {{ source('udise_2425', 'teacher') }}
