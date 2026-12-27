-- =====================================================================
-- Netflix catalogue project | Phase 3: views for Power BI (PostgreSQL)
-- A view is a saved query. Power BI reads these 5 views, so its data
-- model stays small and easy to explain.
-- Run the whole file once, in the netflix_analytics database.
-- =====================================================================

-- Power BI main table: one row per title, with the audience group added
CREATE OR REPLACE VIEW pbi_titles AS
SELECT show_id, type, title, date_added, release_year,
       COALESCE(rating, 'Missing') AS rating,
       duration_minutes, seasons,
       CASE
         WHEN rating IN ('TV-MA', 'R', 'NC-17')                THEN 'Adults'
         WHEN rating IN ('TV-14', 'PG-13')                     THEN 'Teens'
         WHEN rating IN ('TV-PG', 'PG', 'TV-Y7', 'TV-Y7-FV',
                         'TV-Y', 'TV-G', 'G')                  THEN 'Kids and family'
         ELSE 'Not rated or unknown'
       END AS audience
FROM titles;

CREATE OR REPLACE VIEW pbi_countries AS
SELECT tc.show_id, c.country_name AS country
FROM title_countries tc JOIN countries c ON c.country_id = tc.country_id;

CREATE OR REPLACE VIEW pbi_genres AS
SELECT tg.show_id, g.genre_name AS genre
FROM title_genres tg JOIN genres g ON g.genre_id = tg.genre_id;

CREATE OR REPLACE VIEW pbi_directors AS
SELECT td.show_id, p.person_name AS director
FROM title_directors td JOIN people p ON p.person_id = td.person_id;

CREATE OR REPLACE VIEW pbi_cast AS
SELECT tc.show_id, p.person_name AS actor
FROM title_cast tc JOIN people p ON p.person_id = tc.person_id;

-- Check: expected 8803, 10007, 19311, 6974, 64077
SELECT 'pbi_titles' AS view_name, COUNT(*) AS total_rows FROM pbi_titles
UNION ALL SELECT 'pbi_countries', COUNT(*) FROM pbi_countries
UNION ALL SELECT 'pbi_genres',    COUNT(*) FROM pbi_genres
UNION ALL SELECT 'pbi_directors', COUNT(*) FROM pbi_directors
UNION ALL SELECT 'pbi_cast',      COUNT(*) FROM pbi_cast;
