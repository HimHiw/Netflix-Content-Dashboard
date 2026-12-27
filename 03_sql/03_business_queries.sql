-- =====================================================================
-- Netflix catalogue project | Phase 2, file 3: business queries (PostgreSQL)
-- Run one query at a time: select it, then press F5.
-- The answers in the comments come from the cleaned data (8,803 titles).
-- =====================================================================

-- ------------------------------ BASIC --------------------------------

-- Q1. Which 5 age ratings are most common?
-- Skills: GROUP BY, ORDER BY, LIMIT
SELECT rating, COUNT(*) AS total_titles
FROM titles
GROUP BY rating
ORDER BY total_titles DESC
LIMIT 5;

-- Q2. What share of the catalogue is movies and what share is TV shows?
-- Skills: window function over a grouped result
SELECT type,
       COUNT(*) AS total_titles,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS percent_of_titles
FROM titles
GROUP BY type;

-- Q3. What are the average, shortest and longest movie lengths?
-- Skills: WHERE, aggregate functions
SELECT ROUND(AVG(duration_minutes), 1) AS average_minutes,
       MIN(duration_minutes) AS shortest,
       MAX(duration_minutes) AS longest
FROM titles
WHERE type = 'Movie';

-- Q4. How many titles were added each year?
-- Skills: EXTRACT, removing NULLs
SELECT EXTRACT(YEAR FROM date_added) AS added_year, COUNT(*) AS titles_added
FROM titles
WHERE date_added IS NOT NULL
GROUP BY added_year
ORDER BY added_year;

-- --------------------------- INTERMEDIATE ----------------------------

-- Q5. Which 10 countries are linked to the most titles?
-- Skills: JOIN through a link table
SELECT c.country_name, COUNT(*) AS total_titles
FROM title_countries tc
JOIN countries c ON c.country_id = tc.country_id
GROUP BY c.country_name
ORDER BY total_titles DESC
LIMIT 10;

-- Q6. Which genres have more than 500 titles?
-- Skills: HAVING (filters groups, while WHERE filters rows)
SELECT g.genre_name, COUNT(*) AS total_titles
FROM title_genres tg
JOIN genres g ON g.genre_id = tg.genre_id
GROUP BY g.genre_name
HAVING COUNT(*) > 500
ORDER BY total_titles DESC;

-- Q7. Who is the catalogue for: adults, teens or children?
-- Skills: CASE
SELECT CASE
         WHEN rating IN ('TV-MA', 'R', 'NC-17')                THEN 'Adults'
         WHEN rating IN ('TV-14', 'PG-13')                     THEN 'Teens'
         WHEN rating IN ('TV-PG', 'PG', 'TV-Y7', 'TV-Y7-FV',
                         'TV-Y', 'TV-G', 'G')                  THEN 'Kids and family'
         ELSE 'Not rated or unknown'
       END AS audience,
       COUNT(*) AS total_titles,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS percent_of_titles
FROM titles
GROUP BY audience
ORDER BY total_titles DESC;

-- Q8. How many titles were made by more than one country?
-- Skills: subquery
SELECT COUNT(*) AS co_productions
FROM (
    SELECT show_id
    FROM title_countries
    GROUP BY show_id
    HAVING COUNT(*) > 1
) AS multi_country;

-- Q9. Which actors appear in the most Indian titles?
-- Skills: joining five tables
SELECT p.person_name, COUNT(*) AS total_titles
FROM title_cast tc
JOIN people p           ON p.person_id = tc.person_id
JOIN title_countries co ON co.show_id  = tc.show_id
JOIN countries c        ON c.country_id = co.country_id
WHERE c.country_name = 'India'
GROUP BY p.person_id, p.person_name
ORDER BY total_titles DESC, p.person_name
LIMIT 10;

-- ----------------------------- ADVANCED ------------------------------

-- Q10. How fast did yearly additions grow?
-- Skills: CTE, LAG. 2021 is left out because it stops at 25 September.
WITH yearly AS (
    SELECT EXTRACT(YEAR FROM date_added) AS added_year, COUNT(*) AS titles_added
    FROM titles
    WHERE date_added >= '2015-01-01' AND date_added < '2021-01-01'
    GROUP BY added_year
)
SELECT added_year,
       titles_added,
       LAG(titles_added) OVER (ORDER BY added_year) AS previous_year,
       ROUND(100.0 * titles_added / LAG(titles_added) OVER (ORDER BY added_year) - 100, 1) AS growth_percent
FROM yearly
ORDER BY added_year;

-- Q11. How did the catalogue build up over time?
-- Skills: running total
WITH yearly AS (
    SELECT EXTRACT(YEAR FROM date_added) AS added_year, COUNT(*) AS titles_added
    FROM titles
    WHERE date_added IS NOT NULL
    GROUP BY added_year
)
SELECT added_year, titles_added,
       SUM(titles_added) OVER (ORDER BY added_year) AS running_total
FROM yearly
ORDER BY added_year;

-- Q12. What are the top 3 genres in each of the 5 biggest countries?
-- Skills: two CTEs, RANK with PARTITION BY
WITH top_countries AS (
    SELECT country_id
    FROM title_countries
    GROUP BY country_id
    ORDER BY COUNT(*) DESC
    LIMIT 5
),
ranked AS (
    SELECT c.country_name, g.genre_name, COUNT(*) AS total_titles,
           RANK() OVER (PARTITION BY c.country_name ORDER BY COUNT(*) DESC) AS genre_rank
    FROM title_countries tc
    JOIN top_countries t ON t.country_id = tc.country_id
    JOIN countries c     ON c.country_id = tc.country_id
    JOIN title_genres tg ON tg.show_id   = tc.show_id
    JOIN genres g        ON g.genre_id   = tg.genre_id
    GROUP BY c.country_name, g.genre_name
)
SELECT country_name, genre_rank, genre_name, total_titles
FROM ranked
WHERE genre_rank <= 3
ORDER BY country_name, genre_rank;

-- Q13. How does India's catalogue differ from the United States'?
-- Skills: conditional aggregation with FILTER
SELECT c.country_name,
       COUNT(*) AS total_titles,
       ROUND(100.0 * COUNT(*) FILTER (WHERE t.type = 'Movie') / COUNT(*), 1) AS movie_percent,
       ROUND(AVG(t.duration_minutes), 1) AS average_movie_minutes,
       ROUND(100.0 * COUNT(*) FILTER (WHERE t.rating IN ('TV-MA', 'R', 'NC-17')) / COUNT(*), 1) AS adult_percent
FROM titles t
JOIN title_countries tc ON tc.show_id = t.show_id
JOIN countries c        ON c.country_id = tc.country_id
WHERE c.country_name IN ('India', 'United States')
GROUP BY c.country_name;

-- Q14. How old are movies when they are added?
-- Skills: date arithmetic, PERCENTILE_CONT (median)
SELECT EXTRACT(YEAR FROM date_added) AS added_year,
       COUNT(*) AS movies_added,
       ROUND(AVG(EXTRACT(YEAR FROM date_added) - release_year), 1) AS average_age_years,
       PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY EXTRACT(YEAR FROM date_added) - release_year) AS median_age_years
FROM titles
WHERE type = 'Movie' AND date_added >= '2016-01-01'
GROUP BY added_year
ORDER BY added_year;

-- Q15. What share of TV shows have only one season?
-- Skills: FILTER with a percentage
SELECT COUNT(*) FILTER (WHERE seasons = 1) AS one_season_shows,
       COUNT(*) AS all_shows,
       ROUND(100.0 * COUNT(*) FILTER (WHERE seasons = 1) / COUNT(*), 1) AS percent_one_season
FROM titles
WHERE type = 'TV Show';
