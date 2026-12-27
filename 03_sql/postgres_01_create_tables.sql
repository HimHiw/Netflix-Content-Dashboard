-- =====================================================================
-- Netflix catalogue project | Phase 2, file 1: create the tables (PostgreSQL)
-- First create a database called netflix_analytics in pgAdmin and open
-- the Query Tool on it. Run this file, then postgres_02_load_data.sql.
-- WARNING: running it again deletes and rebuilds these 8 tables.
-- =====================================================================

-- Link tables are dropped first, because they point to the others
DROP TABLE IF EXISTS title_cast;
DROP TABLE IF EXISTS title_directors;
DROP TABLE IF EXISTS title_genres;
DROP TABLE IF EXISTS title_countries;
DROP TABLE IF EXISTS people;
DROP TABLE IF EXISTS genres;
DROP TABLE IF EXISTS countries;
DROP TABLE IF EXISTS titles;

-- ---------------------------------------------------------------------
-- MAIN TABLE: one row per title
-- ---------------------------------------------------------------------
CREATE TABLE titles (
    show_id           VARCHAR(10)   PRIMARY KEY,   -- unique ID, never repeated or empty
    type              VARCHAR(10)   NOT NULL,      -- 'Movie' or 'TV Show'
    title             VARCHAR(255)  NOT NULL,
    date_added        DATE          NULL,          -- NULL = unknown
    release_year      SMALLINT      NOT NULL,
    rating            VARCHAR(10)   NULL,
    duration_minutes  SMALLINT      NULL,          -- filled for movies only
    seasons           SMALLINT      NULL           -- filled for TV shows only
);

-- ---------------------------------------------------------------------
-- LIST TABLES: each country, genre and person is stored once
-- ---------------------------------------------------------------------
CREATE TABLE countries (
    country_id    INT          PRIMARY KEY,
    country_name  VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE genres (
    genre_id    INT          PRIMARY KEY,
    genre_name  VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE people (                               -- actors and directors together
    person_id    INT          PRIMARY KEY,
    person_name  VARCHAR(150) NOT NULL
);

-- ---------------------------------------------------------------------
-- LINK TABLES: which title goes with which country, genre or person
-- The two-column primary key stops the same link being stored twice.
-- ---------------------------------------------------------------------
CREATE TABLE title_countries (
    show_id     VARCHAR(10) NOT NULL,
    country_id  INT         NOT NULL,
    PRIMARY KEY (show_id, country_id),
    FOREIGN KEY (show_id)    REFERENCES titles(show_id),
    FOREIGN KEY (country_id) REFERENCES countries(country_id)
);

CREATE TABLE title_genres (
    show_id   VARCHAR(10) NOT NULL,
    genre_id  INT         NOT NULL,
    PRIMARY KEY (show_id, genre_id),
    FOREIGN KEY (show_id)  REFERENCES titles(show_id),
    FOREIGN KEY (genre_id) REFERENCES genres(genre_id)
);

CREATE TABLE title_directors (
    show_id    VARCHAR(10) NOT NULL,
    person_id  INT         NOT NULL,
    PRIMARY KEY (show_id, person_id),
    FOREIGN KEY (show_id)   REFERENCES titles(show_id),
    FOREIGN KEY (person_id) REFERENCES people(person_id)
);

CREATE TABLE title_cast (
    show_id    VARCHAR(10) NOT NULL,
    person_id  INT         NOT NULL,
    PRIMARY KEY (show_id, person_id),
    FOREIGN KEY (show_id)   REFERENCES titles(show_id),
    FOREIGN KEY (person_id) REFERENCES people(person_id)
);

SELECT table_name                -- you should see 8 tables
FROM information_schema.tables
WHERE table_schema = 'public'
ORDER BY table_name;
