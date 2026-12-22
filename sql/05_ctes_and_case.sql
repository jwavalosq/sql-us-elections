-- ============================================================
-- Step 5: CTEs and CASE. WITH clauses, CASE WHEN buckets.
--
-- The question: how do I break a hard question into steps, and
-- sort rows into labeled buckets?
--
-- What you will learn:
--   WITH names a step, so a long query reads top to bottom.
--   Each named step is a CTE, a common table expression, and
--   the next step can use it like a table.
--   CASE WHEN sorts each row into a bucket by a rule you state.
--   The buckets are yours: change the thresholds and the counts
--   change, so always state the thresholds.
--
-- How to run this file: build the database first with
--   python3 scripts/load_database.py
-- then run this file against elections.db with any SQLite tool.
-- Every query below is independent. Run them in order.
-- ============================================================

-- Query 5.1: How bad is each midterm loss? Bucket the House changes.
-- The CTE names the first step, labeling every midterm. The
-- main query then counts the labels. Buckets: Big loss, 30 or
-- more seats, 5 midterms: 1994, 2006, 2010, 2018, 2026. Loss,
-- under 30 seats, 6 midterms: 1978, 1982, 1986, 1990, 2014,
-- 2022. Gain, 2 midterms: 1998 and 2002. No midterm in the
-- file ends exactly even in the House. The average change of
-- minus 22.92 seats hides this spread: 5 of 13 midterms are
-- big losses, 6 are smaller losses, and 2 are gains.
WITH bucketed AS (
    SELECT midterm_year,
           president,
           house_change,
           CASE
               WHEN house_change <= -30 THEN 'Big loss: 30 or more seats'
               WHEN house_change < 0 THEN 'Loss: under 30 seats'
               ELSE 'Gain'
           END AS loss_bucket
    FROM midterm_history
)
SELECT loss_bucket,
       COUNT(*) AS midterms,
       ROUND(AVG(house_change), 2) AS avg_house_change
FROM bucketed
GROUP BY loss_bucket
ORDER BY avg_house_change ASC;

-- Query 5.2: How close were the presidential elections? Bucket the margins.
-- The CTE labels each election by its popular vote margin.
-- Buckets: Landslide, 10 points or more, 1 election, 1984.
-- Clear win, 5 to under 10 points, 5 elections: 1980, 1988,
-- 1992, 1996, 2008. Close, under 5 points, 7 elections: 1976,
-- 2000, 2004, 2012, 2016, 2020, 2024. More than half the
-- elections in this file were decided by under 5 points in
-- the popular vote, including both wrong winner elections.
WITH bucketed AS (
    SELECT year,
           pop_margin_pp,
           CASE
               WHEN pop_margin_pp >= 10 THEN 'Landslide: 10 points or more'
               WHEN pop_margin_pp >= 5 THEN 'Clear win: 5 to under 10 points'
               ELSE 'Close: under 5 points'
           END AS margin_bucket
    FROM presidential_national
)
SELECT margin_bucket,
       COUNT(*) AS elections,
       ROUND(AVG(pop_margin_pp), 2) AS avg_margin_pp
FROM bucketed
GROUP BY margin_bucket
ORDER BY avg_margin_pp DESC;

-- Query 5.3: How many states were close in each election? Bucket the counts.
-- The CTE labels each election by how many states were decided
-- by under 5 points. Buckets: Very competitive, 15 or more
-- close states, 3 elections: 1976, 1980, 1992. Competitive, 8
-- to 14 close states, 7 elections: 1988, 1996, 2000, 2004,
-- 2016, 2020, 2024. Few close states, under 8, 3 elections:
-- 1984, 2008, 2012. The middle bucket holds most elections,
-- which is why the average of 10.62 close states is a fair
-- summary, and also why no single election proves a trend.
WITH bucketed AS (
    SELECT year,
           states_under_5pp,
           CASE
               WHEN states_under_5pp >= 15 THEN 'Very competitive: 15 or more close states'
               WHEN states_under_5pp >= 8 THEN 'Competitive: 8 to 14 close states'
               ELSE 'Few close states: under 8'
           END AS competitiveness_bucket
    FROM swing_states
)
SELECT competitiveness_bucket,
       COUNT(*) AS elections,
       ROUND(AVG(states_under_5pp), 2) AS avg_close_states
FROM bucketed
GROUP BY competitiveness_bucket
ORDER BY avg_close_states DESC;

-- Query 5.4: The trifecta scorecard, in one CTE chain.
-- The first CTE counts the midterms by their before and after
-- trifecta state. The main query turns those counts into the
-- scorecard: 7 presidents entered a midterm holding a
-- trifecta, 6 of the 7 lost it, 85.7 percent, and only Jimmy
-- Carter in 1978 kept it. The newest loss is 2026, when
-- Republicans entered holding the White House, the House, and
-- the Senate, and Democrats flipped both chambers. The only
-- midterm that created a trifecta was 2002, when Republicans
-- held the White House and gained both chambers. A trifecta
-- is hard to hold through a midterm, and this file shows it
-- in 13 rows, not in a headline.
WITH counts AS (
    SELECT
        SUM(CASE WHEN unified_before = 1 THEN 1 ELSE 0 END) AS entered_with_trifecta,
        SUM(CASE WHEN unified_before = 1 AND unified_after = 0 THEN 1 ELSE 0 END) AS lost_trifecta,
        SUM(CASE WHEN unified_before = 1 AND unified_after = 1 THEN 1 ELSE 0 END) AS kept_trifecta,
        SUM(CASE WHEN unified_before = 0 AND unified_after = 1 THEN 1 ELSE 0 END) AS created_trifecta,
        COUNT(*) AS midterms
    FROM midterm_history
)
SELECT entered_with_trifecta,
       lost_trifecta,
       kept_trifecta,
       created_trifecta,
       ROUND(100.0 * lost_trifecta / entered_with_trifecta, 1) AS pct_of_trifectas_lost,
       midterms
FROM counts;

-- Query 5.5: Vetoes per year in office, ranked.
-- The CTE divides each president's vetoes by the length of the
-- term in years, so a 4 year president and an 8 year president
-- can be compared fairly. The main query ranks them. George H.
-- W. Bush vetoed the most per year, 11.0, in a single 4 year
-- term with a Democratic Congress. Reagan is second at 9.75
-- per year over 8 years. Carter is third at 7.75. Clinton is
-- fourth at 4.63. Biden is fifth at 3.25. Trump, first term,
-- is sixth at 2.5. George W. Bush and Obama are lowest at 1.5
-- per year. Total vetoes favor long presidencies. Vetoes per
-- year favor presidents who faced an opposition Congress.
WITH per_year AS (
    SELECT president,
           term_start,
           term_end,
           total_vetoes,
           term_end - term_start AS years_in_office,
           ROUND(1.0 * total_vetoes / (term_end - term_start), 2) AS vetoes_per_year
    FROM vetoes
)
SELECT president,
       years_in_office,
       total_vetoes,
       vetoes_per_year,
       RANK() OVER (ORDER BY vetoes_per_year DESC) AS vetoes_per_year_rank
FROM per_year
ORDER BY vetoes_per_year DESC;

-- Query 5.6: The October 2026 pre election forecasts against the majority line.
-- The CTE takes the latest forecast per chamber, then the main
-- query compares the Democratic category count with the seats
-- needed for a majority: 218 in the House, 51 in the Senate.
-- Cook, Oct 30, 2026, puts 222 House seats in Democratic
-- categories, 4 above the 218 line, with 195 Republican and 18
-- toss-ups. Cook, Oct 6, 2026, puts 47 Senate seats in
-- Democratic aligned categories, 4 below the 51 line, with 46
-- Republican and 7 toss-ups. The categories are not seats won.
-- A seat in a Democratic category was a forecast, not a seat
-- won, and the 18 House toss-ups could have moved either way.
-- What actually happened: Democrats won the House 260 to 175
-- and the Senate caucus 56 to 44, past both forecasts. The
-- forecast table stays untouched, labeled pre election, so
-- the miss can be measured instead of forgotten.
WITH latest AS (
    SELECT chamber,
           MAX(date) AS latest_date
    FROM forecasts_2026
    WHERE forecaster LIKE 'Cook%'
    GROUP BY chamber
),
forecast AS (
    SELECT f.chamber,
           f.date,
           f.dem_category,
           f.rep_category,
           f.toss_ups
    FROM forecasts_2026 AS f
    INNER JOIN latest AS l
        ON f.chamber = l.chamber AND f.date = l.latest_date
)
SELECT chamber,
       date AS forecast_date,
       CASE
           WHEN chamber = 'House' THEN 218
           WHEN chamber = 'Senate' THEN 51
       END AS seats_for_majority,
       dem_category,
       rep_category,
       toss_ups,
       dem_category - CASE
           WHEN chamber = 'House' THEN 218
           WHEN chamber = 'Senate' THEN 51
       END AS dem_vs_majority_line
FROM forecast
ORDER BY chamber ASC;
