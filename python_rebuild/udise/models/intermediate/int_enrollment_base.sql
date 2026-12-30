WITH enroll_cat AS (
    SELECT *
    FROM {{ ref('int_enrollment_category') }}
)

SELECT
    pseudocode,
    academic_year,

    SUM(total_students) AS total_students,
    SUM(total_boys) AS total_boys,
    SUM(total_girls) AS total_girls,

    SUM(cpp_b) AS cpp_b,
    SUM(cpp_g) AS cpp_g,
    SUM(cpp_students) AS cpp_students,

    SUM(c1_b) AS c1_b,
    SUM(c1_g) AS c1_g,
    SUM(class_1_students) AS class_1_students,

    SUM(c2_b) AS c2_b,
    SUM(c2_g) AS c2_g,
    SUM(class_2_students) AS class_2_students,

    SUM(c3_b) AS c3_b,
    SUM(c3_g) AS c3_g,
    SUM(class_3_students) AS class_3_students,

    SUM(c4_b) AS c4_b,
    SUM(c4_g) AS c4_g,
    SUM(class_4_students) AS class_4_students,

    SUM(c5_b) AS c5_b,
    SUM(c5_g) AS c5_g,
    SUM(class_5_students) AS class_5_students,

    SUM(c6_b) AS c6_b,
    SUM(c6_g) AS c6_g,
    SUM(class_6_students) AS class_6_students,

    SUM(c7_b) AS c7_b,
    SUM(c7_g) AS c7_g,
    SUM(class_7_students) AS class_7_students,

    SUM(c8_b) AS c8_b,
    SUM(c8_g) AS c8_g,
    SUM(class_8_students) AS class_8_students,

    SUM(c9_b) AS c9_b,
    SUM(c9_g) AS c9_g,
    SUM(class_9_students) AS class_9_students,

    SUM(c10_b) AS c10_b,
    SUM(c10_g) AS c10_g,
    SUM(class_10_students) AS class_10_students,

    SUM(c11_b) AS c11_b,
    SUM(c11_g) AS c11_g,
    SUM(class_11_students) AS class_11_students,

    SUM(c12_b) AS c12_b,
    SUM(c12_g) AS c12_g,
    SUM(class_12_students) AS class_12_students

FROM enroll_cat
GROUP BY
    pseudocode,
    academic_year