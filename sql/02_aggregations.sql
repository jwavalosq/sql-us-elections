-- ============================================================
-- Step 2: Aggregations. COUNT, SUM, AVG, MIN, MAX, GROUP BY, HAVING.
--
-- The question: how much did things change, who is biggest,
-- and which groups dominate?
--
-- What you will learn:
--   COUNT counts rows. SUM adds numbers. AVG takes the mean.
--   MIN and MAX take the smallest and largest values.
--   GROUP BY splits rows into groups, one result row per group.
--   HAVING filters groups, the way WHERE filters single rows.
--   AVG, SUM, MIN, and MAX ignore NULL values, so a missing
--   turnout figure does not drag the average down. It just
--   leaves that year out of the average.
--
-- How to run this file: build the database first with
--   python3 scripts/load_database.py
-- then run this file against elections.db with any SQLite tool.
-- Every query below is independent. Run them in order.
-- ============================================================

-- Query 2.1: How many presidential elections, and how many votes?
-- COUNT(*) counts the 13 elections, 1976 to 2024. Total votes
-- rose from 81,601,344 in 1976 to 158,528,503 in 2020, the
-- largest total in the file. The 2024 total is 155,410,204.
SELECT COUNT(*) AS elections,
       MIN(year) AS first_year,
       MAX(year) AS last_year,
       MIN(total_votes) AS fewest_votes,
       MAX(total_votes) AS most_votes,
       ROUND(AVG(total_votes), 0) AS avg_votes
FROM presidential_national;

-- Query 2.2: Average vote shares, and the widest and narrowest margins.
-- The average Democratic share across the 13 elections is 47.41
-- percent, close to the average Republican share of 47.71 percent,
-- because the two parties split
-- the vote in every election. The widest popular margin is 1984,
-- 18.04 points for Reagan. The narrowest is 2000, 0.49 points
-- for Gore. Turnout of eligible voters runs from 51.73 percent
-- in 1996, the lowest, to 65.28 percent in 2020, the highest.
-- The 1976 turnout cell is NULL in this file, so the turnout
-- average covers 12 elections, not 13.
SELECT ROUND(AVG(dem_share_pct), 2) AS avg_dem_share_pct,
       ROUND(AVG(rep_share_pct), 2) AS avg_rep_share_pct,
       ROUND(MAX(pop_margin_pp), 2) AS widest_margin_pp,
       ROUND(MIN(pop_margin_pp), 2) AS narrowest_margin_pp,
       ROUND(AVG(vep_turnout_pct), 2) AS avg_turnout_pct,
       MIN(vep_turnout_pct) AS lowest_turnout_pct,
       MAX(vep_turnout_pct) AS highest_turnout_pct
FROM presidential_national;

-- Query 2.3: The midterm penalty, in one row.
-- SUM(CASE WHEN ...) counts only the rows that meet the
-- condition, so this query counts losing midterms without a
-- second query. The president's party lost House seats in 11
-- of 13 midterms, 1978 to 2026, by an average of 22.92 seats
-- and a median of 15 seats. The worst House loss is 64 seats
-- in 2010, then 54 in 1994, then 44 in 2026. The best result
-- is a gain of 8 seats in 2002. In the Senate the president's
-- party gained in 3 midterms, broke even in 2, and lost in 8,
-- for an average change of minus 3.69 seats, with a worst
-- loss of 10 seats in 1994.
SELECT COUNT(*) AS midterms,
       SUM(CASE WHEN house_change < 0 THEN 1 ELSE 0 END) AS house_losses,
       ROUND(AVG(house_change), 2) AS avg_house_change,
       MIN(house_change) AS worst_house_change,
       MAX(house_change) AS best_house_change,
       SUM(CASE WHEN senate_change < 0 THEN 1 ELSE 0 END) AS senate_losses,
       ROUND(AVG(senate_change), 2) AS avg_senate_change,
       MIN(senate_change) AS worst_senate_change,
       MAX(senate_change) AS best_senate_change
FROM midterm_history;

-- Query 2.4: The midterm penalty by the president's party.
-- GROUP BY president_party gives one row per party. Both
-- parties lose House seats on average in midterms: Democrats
-- average minus 25.17 seats over 6 midterms, Republicans
-- average minus 21.0 seats over 7 midterms. In the Senate,
-- Democrats average minus 4.5 seats, Republicans minus 3.0.
-- The two gain years split by party: 1998 was a Democratic
-- gain of 5, 2002 was a Republican gain of 8. The penalty is
-- not a one party story.
SELECT president_party,
       COUNT(*) AS midterms,
       ROUND(AVG(house_change), 2) AS avg_house_change,
       ROUND(AVG(senate_change), 2) AS avg_senate_change,
       SUM(house_change) AS total_house_change
FROM midterm_history
GROUP BY president_party
ORDER BY avg_house_change ASC;

-- Query 2.5: How many states did each party win, across all elections?
-- presidential_state has 663 state-years. Republicans won 389
-- of them, Democrats won 274. That is the whole 1976 to 2024
-- span, so it mixes landslide years like 1984 with close years
-- like 2000. It does not mean Republicans win more states in
-- every election. It is a 49 year total.
SELECT winner,
       COUNT(*) AS state_wins
FROM presidential_state
GROUP BY winner
ORDER BY state_wins DESC;

-- Query 2.6: House district wins by party, 1976 to 2024.
-- house_winners has 10,863 district-years. Democrats won 5,723
-- of them, Republicans 5,067. The rest are small labels: 59
-- Democratic-Farmer-Labor, which is Minnesota's Democratic
-- affiliate, 10 Independent, 2 Independent-Republican, and 1
-- listed as FOGLIETTA (DEMOCRAT). The DFL rows are Democratic
-- wins in Minnesota under the state party's name, not a third
-- party. Seat totals per Congress come from house_division,
-- not from this count, because vacancies and special elections
-- make the two differ slightly.
SELECT winner_party,
       COUNT(*) AS district_wins
FROM house_winners
GROUP BY winner_party
ORDER BY district_wins DESC;

-- Query 2.7: Vetoes, totaled across 8 presidents.
-- 237 vetoes in total, Carter through Biden. Reagan vetoed the
-- most, 78, and George H. W. Bush is second with 44. George W.
-- Bush and Barack Obama vetoed the fewest, 12 each. Congress
-- overrode 20 vetoes in total, 9 of them Reagan's.
SELECT COUNT(*) AS presidents,
       SUM(total_vetoes) AS total_vetoes,
       ROUND(AVG(total_vetoes), 2) AS avg_vetoes,
       MAX(total_vetoes) AS most_vetoes,
       SUM(overrides) AS total_overrides
FROM vetoes;

-- Query 2.8: Executive orders, totaled across 8 presidents.
-- 2,180 executive orders in total, Carter through Biden.
-- Reagan issued the most, 381, then Clinton with 364, then
-- Carter with 320. Biden issued the fewest, 162. These are
-- completed terms only. The second Trump term, about 130 or
-- more orders through May 2026, provisional, is not in this
-- table, because the term is still in progress.
SELECT COUNT(*) AS presidents,
       SUM(executive_orders) AS total_orders,
       ROUND(AVG(executive_orders), 2) AS avg_orders,
       MAX(executive_orders) AS most_orders,
       MIN(executive_orders) AS fewest_orders
FROM executive_orders;

-- Query 2.9: Judicial confirmations, totaled across 8 presidents.
-- 2,341 Article III judges confirmed in total, Carter through
-- Biden. Reagan confirmed the most, 383, then Clinton with 378.
-- George H. W. Bush confirmed the fewest, 193. Supreme Court
-- confirmations total 16 across the 8 presidents: Reagan 4,
-- George H. W. Bush, Clinton, George W. Bush, and Obama 2 each,
-- Trump 3 in his first term, Biden 1, Carter 0.
SELECT COUNT(*) AS presidents,
       SUM(total_article_iii) AS total_judges,
       ROUND(AVG(total_article_iii), 2) AS avg_judges,
       MAX(total_article_iii) AS most_judges,
       SUM(supreme_court) AS total_supreme_court
FROM judicial_confirmations;

-- Query 2.10: Shutdowns, totaled.
-- 6 major shutdowns since 1995, totaling 123 days. The average
-- is 20.5 days, but the average hides the spread: the shortest
-- is 3 days in January 2018, the longest is 43 days in October
-- to November 2025. The commonly reported 35 days is used for
-- the Dec 2018 to Jan 2019 shutdown. CRS counts 34 full days
-- without budget authority for that one.
SELECT COUNT(*) AS shutdowns,
       SUM(days) AS total_days,
       ROUND(AVG(days), 2) AS avg_days,
       MIN(days) AS shortest_days,
       MAX(days) AS longest_days
FROM shutdowns;

-- Query 2.11: How competitive are presidential elections?
-- swing_states counts the states decided by under 5 points in
-- each election. The average is 10.62 states. The most is 19
-- in 1976, the fewest is 3 in 1984. In 2020 and 2024 there were
-- 8 each. There is no steady decline in this measure: it bounces
-- between 3 and 19 across the 13 elections.
SELECT COUNT(*) AS elections,
       ROUND(AVG(states_under_5pp), 2) AS avg_close_states,
       MIN(states_under_5pp) AS fewest_close_states,
       MAX(states_under_5pp) AS most_close_states,
       SUM(states_under_5pp) AS total_close_state_years
FROM swing_states;

-- Query 2.12: Which party loses more in midterms, on average?
-- HAVING filters groups after GROUP BY has built them. This
-- query keeps only parties whose average House change is worse
-- than minus 20 seats. Now both parties pass that filter:
-- Democrats at minus 25.17 and Republicans at minus 21.0.
-- Before the 2026 result, the Republican average was minus
-- 17.17 and Republicans were filtered out. The 44 seat
-- Republican loss in 2026 pushed their average past minus
-- 20. The Democratic average is still worse, because 1994
-- and 2010, the two biggest losses, both fell on Democratic
-- presidents.
SELECT president_party,
       COUNT(*) AS midterms,
       ROUND(AVG(house_change), 2) AS avg_house_change
FROM midterm_history
GROUP BY president_party
HAVING AVG(house_change) < -20;
