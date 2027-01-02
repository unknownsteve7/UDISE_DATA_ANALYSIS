with y1 as (
    select * from {{ref('int_enrollment_category')}}
    where academic_year = '2023-24'
),
y2 as (
    select * from {{ref('int_enrollment_category')}}
    where academic_year = '2024-25'
)
{% for n in range(1, 12) %}
select coalesce(y1.pseudocode,y2.pseudocode) as pseudocode,
    coalesce(y1.item_name, y2.item_name) as social_category,
{{ n }} as from_class,
coalesce(y1.c{{ n }}_b, 0) as prev_boys,
    coalesce(y1.c{{ n }}_g, 0) as prev_girls,
    coalesce(y2.c{{ n + 1 }}_b, 0) as curr_boys,
    coalesce(y2.c{{ n + 1 }}_g, 0) as curr_girls
from y1
full outer join y2
    on  y1.pseudocode = y2.pseudocode
    and y1.item_id = y2.item_id
{% if not loop.last %}union all{% endif %}
{% endfor %}

