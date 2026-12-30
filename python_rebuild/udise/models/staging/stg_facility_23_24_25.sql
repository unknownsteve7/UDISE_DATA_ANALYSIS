with facility_combined as (
    select *,'2023-24' as academic_year from {{source('udise_2324','facility')}}
    union all by name
    select *,'2024-25' as academic_year from {{source('udise_2425','facility')}}
),
facility as (
    select 
         pseudocode,
         case when pucca_building_blocks > 0 then 1 else 0 end as has_pucca_building_blocks,
         case when boundary_wall = 1 then 1 else 0 end as has_boundary_wall,
         least(coalesce(classrooms_in_good_condition / nullif(total_class_rooms, 0), 0), 1) as good_class_score,
         COALESCE((total_boys_func_toilet/NULLIF(total_boys_toilet,0)),0) as good_func_toilet_boys,
         COALESCE((total_girls_func_toilet/NULLIF(total_girls_toilet,0)),0) as good_func_toilet_girls,
         case when urinal_boys > 0 then 1 else 0 end as has_urinals_boys,
         case when urinal_girls > 0 then 1 else 0 end as has_urinals_girls,
         case when handwash_near_toilet = 1 then 1 else 0 end as has_handwash_near_toilet,
         case when handwash_facility_for_meal = 1 then 1 else 0 end as has_handwash_for_meal,
         case when hand_pump_fun_yn = 1 then 1 else 0 end as has_func_handpump,
         case when well_prot_fun_yn = 1 then 1 else 0 end as has_func_prot_well,
         case when tap_fun_yn = 1 then 1 else 0 end as has_func_tap,
         case when pack_water_fun_yn = 1 then 1 else 0 end as has_func_pack_water,
         case when electricity_availability = 1 then 1 else 0 end as has_electricity,
         case when solar_panel = 1 then 1 else 0 end as has_solar_panel,
         case when library_availability = 1 then 1 else 0 end as has_library,
         case when book_bank = 1 then 1 else 0 end as has_book_bank,
         case when reading_corner = 1 then 1 else 0 end as has_reading_corner,
         case when playground_available = 1 then 1 else 0 end as has_playground,
         case when medical_checkups = 1 then 1 else 0 end as has_medical_checkups,
         case when availability_ramps = 1 then 1 else 0 end as has_ramps,
         case when availability_of_handrails = 1 then 1 else 0 end as has_handrails,
         case when furniture_availability = 1 then 1 else 0 end as has_furniture,
         case 
            when phy_lab_cond in (1,2) then 1
            when phy_lab_cond in (3,4) then 0
            else NULL
        end as has_phy_lab,
        case 
            when chem_lab_cond in (1,2) then 1
            when chem_lab_cond in (3,4) then 0
            else NULL
        end as has_chem_lab,
        case 
            when bio_lab_cond in (1,2) then 1
            when bio_lab_cond in (3,4) then 0
            else NULL
        end as has_bio_lab,
        case 
            when math_lab_cond in (1,2) then 1
            when math_lab_cond in (3,4) then 0
            else NULL
        end as has_math_lab,
        case 
            when lang_lab_cond in (1,2) then 1
            when lang_lab_cond in (3,4) then 0
            else NULL
        end as has_lang_lab,
        case 
            when geo_lab_cond in (1,2) then 1
            when geo_lab_cond in (3,4) then 0
            else NULL
        end as has_geo_lab,
        case 
            when home_sc_lab_cond in (1,2) then 1
            when home_sc_lab_cond in (3,4) then 0
            else NULL
        end as has_home_sc_lab,
        case 
            when psycho_lab_cond in (1,2) then 1
            when psycho_lab_cond in (3,4) then 0
            else NULL
        end as has_psycho_lab,
        case 
            when comp_lab_cond in (1,2) then 1
            when comp_lab_cond in (3,4) then 0
            else NULL
        end as has_comp_lab,
        case 
            when comp_ict_lab_yn = 1 then 1
            else 0
        end as has_comp_ict_lab,
        case 
            when ict_lab_yn = 1 then 1
            else 0
        end as has_ict_lab,
        case 
            when laptop > 0 then 1
            else 0
        end as has_laptop,
        case 
            when tablet > 0 then 1
            else 0
        end as has_tablet,
        case 
            when desktop > 0 then 1
            else 0
        end as has_desktop,
        case 
            when digiboard > 0 then 1
            else 0
        end as has_digiboard,
        case 
            when teachdev_tot > 0 then 1
            else 0
        end as has_teacherdev,
        case 
            when server_tot > 0 then 1
            else 0
        end as has_server,
        case 
            when projector > 0 then 1
            else 0
        end as has_projector,
        case 
            when printer > 0 then 1
            else 0
        end as has_printer,
        case 
            when internet = 1 then 1
            else 0
        end as has_internet,
        case 
            when dth = 1 then 1
            else 0
        end as has_dth,
        case
            when spl_educator_yn in (1,2) then 1
            else 0
        end as has_spl_educator,
        academic_year
        from facility_combined
)
select * from facility