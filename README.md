# UDISE+ National Educational Policy & Analytics Engine
### End-to-End Analytics Engineering on India's 1.47 Million Schools (2023–24 & 2024–25)

[![Python](https://img.shields.io/badge/Python-3.11+-3776AB?style=for-the-badge&logo=python&logoColor=white)](https://python.org)
[![DuckDB](https://img.shields.io/badge/DuckDB-Analytics_DB-FFF000?style=for-the-badge&logo=duckdb&logoColor=black)](https://duckdb.org)
[![dbt](https://img.shields.io/badge/dbt-Core_1.11-FF694B?style=for-the-badge&logo=dbt&logoColor=white)](https://getdbt.com)
[![Apache Spark](https://img.shields.io/badge/Apache_Spark-3.5-E25A1C?style=for-the-badge&logo=apachespark&logoColor=white)](https://spark.apache.org)

---

## Executive Summary

The **Unified District Information System for Education (UDISE+)** is India's official school education census, covering **1.47+ million schools**, **9.5+ million teachers**, and **260+ million students** across 28 States and 8 Union Territories.

This project implements a **3-layer dbt + DuckDB analytics engineering pipeline** (`python_rebuild/udise`) over multi-year UDISE+ datasets (**2023–24** and **2024–25**). It standardizes raw census files into **10 staging views**, computes core school, enrolment, infrastructure, and retention metrics in **7 intermediate models**, and exposes **21 analytics marts** validated by **76 automated data quality tests**.

---

## System Architecture

```mermaid
flowchart TD
    subgraph S1["1. Raw & Parquet Data Layer"]
        A1["2023-24 & 2024-25 UDISE+ Datasets<br/>(Profile, Facilities, Enrollment 1 & 2, Teachers)"]
        A2["PySpark CSV → Parquet Conversion<br/>(data/convert_all_to_parquet.py)"]
    end

    subgraph S2["2. Analytical Engine (DuckDB)"]
        B[("DuckDB (dev.duckdb)<br/>Raw Sources + Lookup Seeds")]
    end

    subgraph S3["3. dbt Core 3-Layer DAG (python_rebuild/udise)"]
        C["Staging Layer (10 Views)<br/>Standardized Profiles, Facilities, Teachers, Category & Age Enrolment"]
        D["Intermediate Layer (7 Models)<br/>School Base, 45-Item Infra Score, Enrolment Totals, Cohort Retention"]
        E["Marts Layer (21 Tables)<br/>District Summaries, Equity, Factors, Correlations & Stage Bottlenecks"]
        F["Automated Schema Validation<br/>76 data_tests (not_null, accepted_values)"]
    end

    A1 --> A2 --> B
    B --> C --> D --> E
    C & D & E --> F
```

---

## dbt Model Architecture (10 Staging · 7 Intermediate · 21 Marts · 76 Tests)

### 1. Staging Layer (`models/staging/` — 10 Views · 22 Tests)
Standardizes and combines `2023-24` and `2024-25` raw sources with management and item-group lookups:
- **Core Combined Views (5):** `stg_profile1_23_24_25`, `stg_facility_23_24_25`, `stg_teachers_23_24_25`, `stg_enrollment1_23_24_25`, `stg_enrollment2_23_24_25`
- **Category-Filtered Views (5):** `stg_enrollment_social`, `stg_enrollment_minority`, `stg_enrollment_cwsn`, `stg_enrollment_repeaters`, `stg_enrollment_ews`

### 2. Intermediate Layer (`models/intermediate/` — 7 Models · 24 Tests)
Computes reusable school-level building blocks:
- `int_school_base`: School profile joined with total enrolment (`total_students`, `total_boys`, `total_girls`)
- `int_infra_score`: 45-item composite infrastructure score (`infra_score` 0–45) and tier (`Good`, `Average`, `Poor`)
- `int_enrollment_base` & `int_enrollment_category`: Class-wise and social-category enrolment totals
- `int_age_totals`: Age-wise enrolment totals (`Pre-Primary` to `Class 12`)
- `int_retention` & `int_retention_category`: Class `N` (`2023-24`) → Class `N+1` (`2024-25`) progression and repeaters

### 3. Analytics Marts (`models/marts/` — 21 Tables · 30 Tests)

| Policy Domain | Mart Models | Analytical Focus |
| :--- | :--- | :--- |
| **State & District Performance** | `mart_district_summary`, `mart_state_yoy_performance`, `mart_state_dropout_ranking` | YoY enrolment growth, PTR, facility coverage, and state dropout rankings |
| **Equity & Demographics** | `mart_retention`, `mart_retention_demographics`, `mart_urban_rural_retention`, `mart_gender_retention`, `mart_caste_retention` | Retention & dropout disaggregated by rural/urban, gender, and social category |
| **Teachers & Sanitation** | `mart_teacher_availability_retention`, `mart_toilet_availability_retention` | Impact of PTR bands and functional boys/girls toilets on retention |
| **Enrolment & Infrastructure** | `mart_ptr_by_enrolment_level`, `mart_facilities_by_enrolment_level`, `mart_poor_infra_impact`, `mart_infra_enrolment_correlation` | PTR/facility variation across school sizes and Pearson correlations (`CORR`) |
| **School Type & Amenities** | `mart_dropout_factors`, `mart_school_type_retention`, `mart_management_retention`, `mart_library_impact_retention`, `mart_labs_impact_retention`, `mart_digital_access_retention` | Impact of management group, school gender type, libraries, labs, and digital access |
| **Stage Transitions** | `mart_stage_transition_bottlenecks` | Bottlenecks at Primary→Upper Primary (`5→6`), Upper Primary→Secondary (`8→9`), and Secondary→Higher Secondary (`10→11`) |

---

## Project Directory Structure

```text
UDISE/
├── data/
│   ├── 2023-24/                      # Raw UDISE+ CSVs (2023-24)
│   ├── 2024-25/                      # Raw UDISE+ CSVs (2024-25)
│   ├── convert_all_to_parquet.py     # PySpark CSV-to-Parquet batch conversion (2023-24)
│   └── convert_2024_25_to_parquet.py # PySpark CSV-to-Parquet batch conversion (2024-25)
├── python_rebuild/
│   ├── 01_data-exploration.ipynb     # Exploratory DuckDB & schema notebook
│   └── udise/                        # Primary dbt + DuckDB project
│       ├── dbt_project.yml           # Project & materialization configuration
│       ├── seeds/                    # enroll1_item_codes.csv, management_codes.csv
│       └── models/
│           ├── staging/              # 10 staging views + sources.yml + _staging.yml (22 tests)
│           ├── intermediate/         # 7 intermediate models + _intermediate.yml (24 tests)
│           └── marts/                # 21 analytics marts + _marts.yml (30 tests)
├── dbt_udise/                        # Earlier PostgreSQL-backed dbt project
└── Schema and Participant Brief/     # Official UDISE+ schema manuals & briefs
```

---

## Quickstart

Run the full dbt build (seeds, models, and all 76 tests) inside `python_rebuild\udise`:

```powershell
cd python_rebuild\udise
dbt build
```
