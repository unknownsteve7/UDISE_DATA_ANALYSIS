with y1 as (
    select * from {{ ref('int_enrollment_base') }}
    where academic_year = '2023-24'
),
y2 as (
    select * from {{ ref('int_enrollment_base') }}
    where academic_year = '2024-25'
),
rep as (
    select * from {{ ref('stg_enrollment1_23_24_25') }}
    where item_group = 5 and academic_year = '2024-25'
)

{% for n in range(1, 12) %}
select
    coalesce(y1.pseudocode, y2.pseudocode) as pseudocode,
    {{ n }} as from_class,
    coalesce(y1.class_{{ n }}_students, 0) as prev_students,
    coalesce(y2.class_{{ n + 1 }}_students, 0) as curr_students,
    coalesce(rep.c{{ n + 1 }}_b + rep.c{{ n + 1 }}_g, 0) as repeaters
from y1
full outer join y2 on y1.pseudocode = y2.pseudocode
left join rep on rep.pseudocode = coalesce(y1.pseudocode, y2.pseudocode)
{% if not loop.last %}union all{% endif %}
{% endfor %}
