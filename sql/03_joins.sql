-- ============================================================
-- Step 3: Joins. INNER JOIN, LEFT JOIN, self-join.
--
-- The question: how do I combine tables that share a key, and
-- how do I prove two tables agree?
--
-- What you will learn:
--   A JOIN matches rows from two tables on a shared value.
--   INNER JOIN keeps only rows that match on both sides.
--   LEFT JOIN keeps every row from the left table and fills
--   NULL where the right table has no match, so "no match"
--   stays visible instead of silently dropping the row.
--   A self-join joins a table to itself with two aliases,
--   to compare rows inside the same table.
--   A join key does not have to be a single column. It can
--   be a computed match, like a Congress start year lining
--   up with the election year before it.
--
-- How to run this file: build the database first with
--   python3 scripts/load_database.py
-- then run this file against elections.db with any SQLite tool.
-- Every query below is independent. Run them in order.
-- ============================================================

-- Query 3.1: Popular vote margin and close states, side by side.
-- INNER JOIN matches presidential_national to swing_states on
-- year. Every election year appears in both tables, so the
-- join returns all 13 elections. The pattern is visible at a
-- glance: 1984 has the widest margin, 18.04 points, and the
-- fewest close states, 3. 1976 has the most close states, 19,
-- with a margin of only 2.22 points. A big win leaves few
-- states close. A narrow win leaves many states close.
SELECT p.year,
       ROUND(p.pop_margin_pp, 2) AS pop_margin_pp,
       p.ev_winner,
       s.states_under_5pp
FROM presidential_national AS p
INNER JOIN swing_states AS s
    ON p.year = s.year
ORDER BY p.year ASC;

-- Query 3.2: Do the two House seat tables agree?
-- The official division table is per Congress, with a years
-- column like '1977-1979'. The mirror table is per election
-- year. A Congress that starts in 1977 follows the 1976
-- election, so the join key is CAST(SUBSTR(years, 1, 4) AS
-- INTEGER) = year + 1. The result shows both counts and the
-- gap. The mirror differs from the official table by 0 to 4
-- seats in most years. The biggest gaps are 1996, where the
-- mirror misses 10 Texas districts and counts 218 Republicans
-- against the official 227, and 2010, where the mirror counts
-- 238 Republicans against the official 242. That is why the
-- midterm series uses the official division table, not the
-- mirror. The mirror is a cross check, and the check shows
-- exactly where it falls short.
SELECT hd.congress,
       hd.years,
       hs.year AS election_year,
       hd.dem AS division_dem,
       hs.dem_seats AS mirror_dem,
       hd.dem - hs.dem_seats AS dem_gap,
       hd.rep AS division_rep,
       hs.rep_seats AS mirror_rep,
       hd.rep - hs.rep_seats AS rep_gap
FROM house_division AS hd
INNER JOIN house_seats AS hs
    ON CAST(SUBSTR(hd.years, 1, 4) AS INTEGER) = hs.year + 1
ORDER BY hs.year ASC;

-- Query 3.3: Each midterm, joined to the presidential election before it.
-- A midterm in year M follows the presidential election in year
-- M minus 2, so the join key is midterm_year = year + 2. This
-- puts the prior election's popular margin next to the midterm
-- seat change. The two gain years stand out: 1998 followed
-- Clinton's 1996 win by 8.60 points, and 2002 followed Bush's
-- 2000 popular vote loss. The two worst losses, 1994 and 2010,
-- followed Democratic wins by 5.79 and 7.40 points. A prior win
-- does not protect a president's party two years later. The
-- newest row makes the same point: the 2026 midterm followed
-- the 2024 Republican popular vote win by 1.47 points, and
-- Republicans still lost 44 House seats and 9 Senate seats.
SELECT m.midterm_year,
       m.president,
       m.president_party,
       ROUND(p.pop_margin_pp, 2) AS prior_pop_margin_pp,
       m.house_change,
       m.senate_change
FROM midterm_history AS m
INNER JOIN presidential_national AS p
    ON m.midterm_year = p.year + 2
ORDER BY m.midterm_year ASC;

-- Query 3.4: When did House control flip? A self-join.
-- Join house_division to itself: the first alias is one
-- Congress, the second alias is the next Congress, and the
-- WHERE clause keeps only rows where the majority changed.
-- House control flipped 6 times from the 95th to the 120th
-- Congress: 1995, Democrats to Republicans, 2007, Republicans
-- to Democrats, 2011, Democrats to Republicans, 2019,
-- Republicans to Democrats, 2023, Democrats to Republicans,
-- and 2027, Republicans to Democrats. Every flip came out of
-- a midterm: 1994, 2006, 2010, 2018, 2022, and 2026.
SELECT d1.congress AS congress_before,
       d1.years AS years_before,
       d1.majority AS majority_before,
       d2.congress AS congress_after,
       d2.years AS years_after,
       d2.majority AS majority_after
FROM house_division AS d1
INNER JOIN house_division AS d2
    ON d2.congress = d1.congress + 1
WHERE d1.majority <> d2.majority
ORDER BY d1.congress ASC;

-- Query 3.5: Does every presidential election now have a midterm row?
-- LEFT JOIN keeps every presidential election, and fills NULL
-- where midterm_history has no match. The join key is
-- midterm_year = year + 2. All 13 elections now match a
-- midterm, because the November 2026 results were added on
-- Dec 21, 2026. The 2024 row now shows the 2026 midterm:
-- Republicans lost 44 House seats and 9 Senate seats. Before
-- that update, this same query showed NULLs on the 2024 row,
-- and the NULLs were the honest point: the gap stayed visible
-- instead of being filled in with a forecast.
SELECT p.year,
       p.ev_winner,
       m.midterm_year,
       m.house_change,
       m.senate_change
FROM presidential_national AS p
LEFT JOIN midterm_history AS m
    ON m.midterm_year = p.year + 2
ORDER BY p.year ASC;

-- Query 3.6: Vetoes and executive orders, president by president.
-- INNER JOIN matches vetoes to executive_orders on president.
-- Every president appears in both tables, so the join returns
-- all 8. Reagan leads both columns: 78 vetoes and 381 executive
-- orders. George H. W. Bush is second on vetoes with 44, but
-- issued only 166 executive orders, the second fewest. Clinton
-- issued 364 executive orders, second most, but vetoed only 37
-- bills. The two tools do not move together, so a president
-- who vetoes a lot is not automatically the one who orders
-- the most.
SELECT v.president,
       v.term_start,
       v.term_end,
       v.total_vetoes,
       e.executive_orders
FROM vetoes AS v
INNER JOIN executive_orders AS e
    ON v.president = e.president
ORDER BY v.total_vetoes DESC;

-- Query 3.7: What was at stake, joined to the latest pre election forecast.
-- INNER JOIN matches stakes_2026 to forecasts_2026 on chamber.
-- Only the House and Senate match, so the join returns 2 rows.
-- The governorships row drops out, because there is no forecast
-- row for governorships in forecasts_2026. That is what INNER
-- JOIN does: no match on both sides, no row. The House row
-- pairs the stakes, Democrats need a net gain of 4 seats, with
-- the latest Cook forecast, Oct 30, 2026, 222 Democratic
-- categories, 195 Republican, 18 toss-ups. The Senate row pairs
-- the stakes, Democrats need a net gain of 4, with the Cook
-- Senate forecast, Oct 6, 2026, 47 Democratic aligned, 46
-- Republican, 7 toss-ups. Both forecasts are labeled with
-- source and date, and both are pre election forecasts, kept
-- untouched. What actually happened beat both: Democrats won
-- the House 260 to 175, 20 seats past the 240 they would have
-- reached by winning every toss-up, and the Senate caucus 56
-- to 44, 2 seats past the 54 from winning every toss-up.
SELECT s.chamber,
       s.seats_up,
       s.notes AS stakes_notes,
       f.forecaster,
       f.date AS forecast_date,
       f.dem_category,
       f.rep_category,
       f.toss_ups
FROM stakes_2026 AS s
INNER JOIN forecasts_2026 AS f
    ON s.chamber = f.chamber
WHERE f.date IN ('2026-10-30', '2026-10-06')
ORDER BY s.chamber ASC;
