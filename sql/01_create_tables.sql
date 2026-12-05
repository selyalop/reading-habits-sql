-- Base de datos: reading_habits
-- Proyecto: ¿Cómo lee España en comparación con Europa?

DROP DATABASE IF EXISTS reading_habits;
CREATE DATABASE reading_habits;
USE reading_habits;

-- Bloque Europa (Eurostat)

CREATE TABLE  IF NOT EXISTS countries (
    country_id INT PRIMARY KEY,
    country_name VARCHAR(50) NOT NULL,
    is_eu BOOLEAN NOT NULL
);

CREATE TABLE  IF NOT EXISTS eu_reading (
    id INT PRIMARY KEY,
    country_id INT NOT NULL,
    sex VARCHAR(10) NOT NULL,
    age_group VARCHAR(10) NOT NULL,
    education_level VARCHAR(10) NOT NULL,
    books_read VARCHAR(30) NOT NULL,
    percentage DECIMAL(4,1),
    flag CHAR(1),
    FOREIGN KEY (country_id) REFERENCES countries(country_id)
);
-- -----------------------------------------
-- Bloque España (Encuesta del Ministerio de Cultura)
-- -----------------------------------------

CREATE TABLE  IF NOT EXISTS respondents (
    respondent_id INT PRIMARY KEY,
    sex VARCHAR(10) NOT NULL,
    age_group VARCHAR(10),
    education_level VARCHAR(10) NOT NULL,
    region VARCHAR(30) NOT NULL,
    weight DECIMAL(10,2) NOT NULL,
    reads_books BOOLEAN NOT NULL,
    books_last_quarter INT NOT NULL
);

CREATE TABLE  IF NOT EXISTS topics (
    topic_id INT PRIMARY KEY,
    topic_name VARCHAR(100) NOT NULL
);

CREATE TABLE IF NOT EXISTS respondent_topics (
    respondent_id INT,
    topic_id INT,
    PRIMARY KEY (respondent_id, topic_id),
    FOREIGN KEY (respondent_id) REFERENCES respondents(respondent_id),
    FOREIGN KEY (topic_id) REFERENCES topics(topic_id)
);