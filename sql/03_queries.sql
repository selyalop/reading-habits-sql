-- Consulta 1: porcentaje medio de población que no lee, por país de la UE
-- Alemania no tiene datos en Eurostat 2022 y queda fuera del ranking
SELECT
    c.country_name,
    ROUND(AVG(e.percentage), 1) AS avg_no_books_pct
FROM eu_reading AS e
JOIN countries AS c
    ON e.country_id = c.country_id
WHERE c.is_eu = 1
  AND e.books_read = 'no books'
GROUP BY c.country_name
HAVING avg_no_books_pct IS NOT NULL
ORDER BY avg_no_books_pct DESC;

-- Consulta 2: países de la UE con más no lectores que la media europea
SELECT
    c.country_name,
    ROUND(AVG(e.percentage), 1) AS avg_no_books_pct
FROM eu_reading AS e
JOIN countries AS c
    ON e.country_id = c.country_id
WHERE c.is_eu = 1
  AND e.books_read = 'no books'
GROUP BY c.country_name
HAVING avg_no_books_pct > (
    SELECT AVG(e2.percentage)
    FROM eu_reading AS e2
    JOIN countries AS c2
        ON e2.country_id = c2.country_id
    WHERE c2.is_eu = 1
      AND e2.books_read = 'no books'
)
ORDER BY avg_no_books_pct DESC;

-- Consulta 3a: España frente a la media de la UE, por nivel de estudios
WITH eu_no_books AS (
    SELECT
        c.country_name,
        e.education_level,
        e.percentage
    FROM eu_reading AS e
    JOIN countries AS c
        ON e.country_id = c.country_id
    WHERE c.is_eu = 1
      AND e.books_read = 'no books'
)
SELECT
    education_level,
    ROUND(AVG(CASE WHEN country_name = 'Spain' THEN percentage END), 1) AS spain_pct,
    ROUND(AVG(percentage), 1) AS eu_pct
FROM eu_no_books
GROUP BY education_level
ORDER BY eu_pct DESC;

-- Consulta 3b: España frente a la media de la UE, por tramo de edad
WITH eu_no_books AS (
    SELECT
        c.country_name,
        e.age_group,
        e.percentage
    FROM eu_reading AS e
    JOIN countries AS c
        ON e.country_id = c.country_id
    WHERE c.is_eu = 1
      AND e.books_read = 'no books'
)
SELECT
    age_group,
    ROUND(AVG(CASE WHEN country_name = 'Spain' THEN percentage END), 1) AS spain_pct,
    ROUND(AVG(percentage), 1) AS eu_pct
FROM eu_no_books
GROUP BY age_group
ORDER BY age_group;

-- Consulta 3c: España frente a la media de la UE, por sexo
WITH eu_no_books AS (
    SELECT
        c.country_name,
        e.sex,
        e.percentage
    FROM eu_reading AS e
    JOIN countries AS c
        ON e.country_id = c.country_id
    WHERE c.is_eu = 1
      AND e.books_read = 'no books'
)
SELECT
    sex,
    ROUND(AVG(CASE WHEN country_name = 'Spain' THEN percentage END), 1) AS spain_pct,
    ROUND(AVG(percentage), 1) AS eu_pct
FROM eu_no_books
GROUP BY sex
ORDER BY sex;

-- Consulta 4a: porcentaje de población que lee (total España, ponderado)
SELECT
    ROUND(SUM(CASE WHEN reads_books = 1 THEN weight ELSE 0 END) / SUM(weight) * 100, 1) AS readers_pct
FROM respondents;

-- Consulta 4b: porcentaje de lectores por nivel de estudios (ponderado)
SELECT
    education_level,
    ROUND(SUM(CASE WHEN reads_books = 1 THEN weight ELSE 0 END) / SUM(weight) * 100, 1) AS readers_pct
FROM respondents
GROUP BY education_level
ORDER BY readers_pct DESC;

-- Consulta 4c: porcentaje de lectores por sexo (ponderado)
SELECT
    sex,
    ROUND(SUM(CASE WHEN reads_books = 1 THEN weight ELSE 0 END) / SUM(weight) * 100, 1) AS readers_pct
FROM respondents
GROUP BY sex
ORDER BY readers_pct DESC;

-- Consulta 4d: porcentaje de lectores por tramo de edad (ponderado)
-- Se excluyen las personas de 15 años, que no tienen tramo asignado
SELECT
    age_group,
    ROUND(SUM(CASE WHEN reads_books = 1 THEN weight ELSE 0 END) / SUM(weight) * 100, 1) AS readers_pct
FROM respondents
WHERE age_group IS NOT NULL
GROUP BY age_group
ORDER BY age_group;

-- Consulta 5: temas más leídos (sobre quienes leyeron por ocio en el último trimestre, ponderado)
SELECT
    t.topic_name,
    ROUND(
        SUM(r.weight) / (
            SELECT SUM(weight)
            FROM respondents
            WHERE respondent_id IN (SELECT respondent_id FROM respondent_topics)
        ) * 100,
    1) AS readers_pct
FROM respondent_topics AS rt
JOIN topics AS t
    ON rt.topic_id = t.topic_id
JOIN respondents AS r
    ON rt.respondent_id = r.respondent_id
GROUP BY t.topic_name
ORDER BY readers_pct DESC
LIMIT 10;

-- Consulta 6: temas más leídos por mujeres y por hombres
-- 6a: población que lee cada tema, por sexo
DROP TEMPORARY TABLE IF EXISTS temp_topic_by_sex;

CREATE TEMPORARY TABLE temp_topic_by_sex
SELECT
    r.sex,
    t.topic_name,
    SUM(r.weight) AS topic_population
FROM respondent_topics AS rt
JOIN topics AS t
    ON rt.topic_id = t.topic_id
JOIN respondents AS r
    ON rt.respondent_id = r.respondent_id
GROUP BY r.sex, t.topic_name;

SELECT * FROM temp_topic_by_sex;

-- 6b: población que lee por ocio en el último trimestre, por sexo
DROP TEMPORARY TABLE IF EXISTS temp_leisure_readers_by_sex;

CREATE TEMPORARY TABLE temp_leisure_readers_by_sex
SELECT
    sex,
    SUM(weight) AS sex_population
FROM respondents
WHERE respondent_id IN (SELECT respondent_id FROM respondent_topics)
GROUP BY sex;

SELECT * FROM temp_leisure_readers_by_sex;

-- 6c: porcentaje de lectoras y lectores de cada tema, y diferencia en puntos
SELECT
    tb.topic_name,
    ROUND(SUM(CASE WHEN tb.sex = 'female' THEN tb.topic_population / ls.sex_population * 100 END), 1) AS female_pct,
    ROUND(SUM(CASE WHEN tb.sex = 'male' THEN tb.topic_population / ls.sex_population * 100 END), 1) AS male_pct,
    ROUND(
        SUM(CASE WHEN tb.sex = 'female' THEN tb.topic_population / ls.sex_population * 100 END)
      - SUM(CASE WHEN tb.sex = 'male' THEN tb.topic_population / ls.sex_population * 100 END),
    1) AS gap_pts
FROM temp_topic_by_sex AS tb
JOIN temp_leisure_readers_by_sex AS ls
    ON tb.sex = ls.sex
GROUP BY tb.topic_name
ORDER BY gap_pts DESC;