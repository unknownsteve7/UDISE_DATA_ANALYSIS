{{ config(materialized='table') }}

select
    state,
    rural_urban,
    enrolment_band,
    sum(school_count) as school_count,
    round(sum(avg_infra_score * school_count) / nullif(sum(school_count), 0), 2) as avg_infra_score,
    round(100.0 * sum(case when has_func_boys_toilet = 1 then school_count else 0 end) / nullif(sum(school_count), 0), 2) as pct_func_boys_toilet,
    round(100.0 * sum(case when has_func_girls_toilet = 1 then school_count else 0 end) / nullif(sum(school_count), 0), 2) as pct_func_girls_toilet,
    round(100.0 * sum(case when has_library_any = 1 then school_count else 0 end) / nullif(sum(school_count), 0), 2) as pct_with_library,
    round(100.0 * sum(case when has_any_lab = 1 then school_count else 0 end) / nullif(sum(school_count), 0), 2) as pct_with_labs,
    round(100.0 * sum(case when has_digital_access = 1 then school_count else 0 end) / nullif(sum(school_count), 0), 2) as pct_with_digital_access
from {{ ref('mart_dropout_factors') }}
group by
    state,
    rural_urban,
    enrolment_band
