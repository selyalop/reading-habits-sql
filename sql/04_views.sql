-- =========================================
-- Vistas: resultados principales del proyecto
-- ¿Cómo lee España en comparación con Europa?
-- =========================================

USE reading_habits;

-- -----------------------------------------
-- Vista 1: ranking de países de la UE por porcentaje medio de no lectores
-- (Consulta 1. Alemania no tiene datos en Eurostat 2022 y queda fuera)
-- -----------------------------------------
CREATE OR REPLACE VIEW v_eu_no_books_ranking AS
SELECT
    c.country_name,
    ROUND(AVG(e.percentage), 1) AS avg_no_books_pct
FROM eu_reading AS e
JOIN countries AS c
    ON e.country_id = c.country_id
WHERE c.is_eu = 1
  AND e.books_read = 'no books'
GROUP BY c.country_name
HAVING avg_no_books_pct IS NOT NULL;

-- -----------------------------------------
-- Vista 2: porcentaje de lectores en España por nivel de estudios (ponderado)
-- (Consulta 4b)
-- -----------------------------------------
CREATE OR REPLACE VIEW v_spain_readers_by_education AS
SELECT
    education_level,
    ROUND(SUM(CASE WHEN reads_books = 1 THEN weight ELSE 0 END) / SUM(weight) * 100, 1) AS readers_pct
FROM respondents
GROUP BY education_level;

-- -----------------------------------------
-- Vista 3: temas más leídos por quienes leen por ocio (ponderado)
-- (Consulta 5. Los porcentajes no suman 100: una persona puede leer varios temas)
-- -----------------------------------------
CREATE OR REPLACE VIEW v_top_topics AS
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
GROUP BY t.topic_name;

-- -----------------------------------------
-- Comprobaciones
-- -----------------------------------------
SELECT * FROM v_eu_no_books_ranking ORDER BY avg_no_books_pct DESC;
SELECT * FROM v_spain_readers_by_education ORDER BY readers_pct DESC;
SELECT * FROM v_top_topics ORDER BY readers_pct DESC LIMIT 10;