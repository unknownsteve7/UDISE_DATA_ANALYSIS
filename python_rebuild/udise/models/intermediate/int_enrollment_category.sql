WITH category_totals AS (
    SELECT
        pseudocode,
        academic_year,
        item_id,
        item_name,

        SUM(cpp_b) AS cpp_b,
        SUM(cpp_g) AS cpp_g,
        SUM(cpp_b + cpp_g) AS cpp_students,

        SUM(c1_b) AS c1_b,
        SUM(c1_g) AS c1_g,
        SUM(c1_b + c1_g) AS class_1_students,

        SUM(c2_b) AS c2_b,
        SUM(c2_g) AS c2_g,
        SUM(c2_b + c2_g) AS class_2_students,

        SUM(c3_b) AS c3_b,
        SUM(c3_g) AS c3_g,
        SUM(c3_b + c3_g) AS class_3_students,

        SUM(c4_b) AS c4_b,
        SUM(c4_g) AS c4_g,
        SUM(c4_b + c4_g) AS class_4_students,

        SUM(c5_b) AS c5_b,
        SUM(c5_g) AS c5_g,
        SUM(c5_b + c5_g) AS class_5_students,

        SUM(c6_b) AS c6_b,
        SUM(c6_g) AS c6_g,
        SUM(c6_b + c6_g) AS class_6_students,

        SUM(c7_b) AS c7_b,
        SUM(c7_g) AS c7_g,
        SUM(c7_b + c7_g) AS class_7_students,

        SUM(c8_b) AS c8_b,
        SUM(c8_g) AS c8_g,
        SUM(c8_b + c8_g) AS class_8_students,

        SUM(c9_b) AS c9_b,
        SUM(c9_g) AS c9_g,
        SUM(c9_b + c9_g) AS class_9_students,

        SUM(c10_b) AS c10_b,
        SUM(c10_g) AS c10_g,
        SUM(c10_b + c10_g) AS class_10_students,

        SUM(c11_b) AS c11_b,
        SUM(c11_g) AS c11_g,
        SUM(c11_b + c11_g) AS class_11_students,

        SUM(c12_b) AS c12_b,
        SUM(c12_g) AS c12_g,
        SUM(c12_b + c12_g) AS class_12_students

    FROM {{ ref('stg_enrollment1_23_24_25') }}
    WHERE item_group = 1
    GROUP BY
        pseudocode,
        academic_year,
        item_id,
        item_name
)

SELECT
    *,
    cpp_b + c1_b + c2_b + c3_b + c4_b +
    c5_b + c6_b + c7_b + c8_b + c9_b +
    c10_b + c11_b + c12_b AS total_boys,

    cpp_g + c1_g + c2_g + c3_g + c4_g +
    c5_g + c6_g + c7_g + c8_g + c9_g +
    c10_g + c11_g + c12_g AS total_girls,

    cpp_students +
    class_1_students +
    class_2_students +
    class_3_students +
    class_4_students +
    class_5_students +
    class_6_students +
    class_7_students +
    class_8_students +
    class_9_students +
    class_10_students +
    class_11_students +
    class_12_students AS total_students

FROM category_totals