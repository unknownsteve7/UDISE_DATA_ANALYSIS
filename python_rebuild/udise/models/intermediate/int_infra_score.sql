with infra_details as (
    select * from {{ref('stg_facility_23_24_25')}} 
)
select 
pseudocode,
    academic_year,
    round(
    COALESCE(has_pucca_building_blocks, 0) +
    COALESCE(has_boundary_wall, 0) +
    COALESCE(good_class_score, 0) +
    COALESCE(good_func_toilet_boys, 0) +
    COALESCE(good_func_toilet_girls, 0) +
    COALESCE(has_urinals_boys, 0) +
    COALESCE(has_urinals_girls, 0) +
    COALESCE(has_handwash_near_toilet, 0) +
    COALESCE(has_handwash_for_meal, 0) +
    COALESCE(has_func_handpump, 0) +
    COALESCE(has_func_prot_well, 0) +
    COALESCE(has_func_tap, 0) +
    COALESCE(has_func_pack_water, 0) +
    COALESCE(has_electricity, 0) +
    COALESCE(has_solar_panel, 0) +
    COALESCE(has_library, 0) +
    COALESCE(has_book_bank, 0) +
    COALESCE(has_reading_corner, 0) +
    COALESCE(has_playground, 0) +
    COALESCE(has_medical_checkups, 0) +
    COALESCE(has_ramps, 0) +
    COALESCE(has_handrails, 0) +
    COALESCE(has_furniture, 0) +
    COALESCE(has_phy_lab, 0) +
    COALESCE(has_chem_lab, 0) +
    COALESCE(has_bio_lab, 0) +
    COALESCE(has_math_lab, 0) +
    COALESCE(has_lang_lab, 0) +
    COALESCE(has_geo_lab, 0) +
    COALESCE(has_home_sc_lab, 0) +
    COALESCE(has_psycho_lab, 0) +
    COALESCE(has_comp_lab, 0) +
    COALESCE(has_comp_ict_lab, 0) +
    COALESCE(has_ict_lab, 0) +
    COALESCE(has_laptop, 0) +
    COALESCE(has_tablet, 0) +
    COALESCE(has_desktop, 0) +
    COALESCE(has_digiboard, 0) +
    COALESCE(has_teacherdev, 0) +
    COALESCE(has_server, 0) +
    COALESCE(has_projector, 0) +
    COALESCE(has_printer, 0) +
    COALESCE(has_internet, 0) +
    COALESCE(has_dth, 0) +
    COALESCE(has_spl_educator, 0),2) AS infra_score,
    CASE 
    WHEN infra_score > 30 THEN 'Good'
    WHEN infra_score > 15 AND infra_score <= 30 THEN 'Average'
    ELSE 'Poor' 
    END AS infra_status


from infra_details
