-- ============================================================
-- Step 1: Foundations. SELECT, WHERE, ORDER BY, LIMIT, DISTINCT.
--
-- The question: what is in these tables, and how do I look at
-- just the rows I care about?
--
-- What you will learn:
--   SELECT picks columns. FROM picks the table. WHERE filters rows.
--   ORDER BY sorts rows. LIMIT keeps only the first few rows.
--   DISTINCT removes duplicates, so you see each value once.
--   LIKE lets you search inside text. The percent sign means
--   "any characters can go here".
--
-- How to run this file: build the database first with
--   python3 scripts/load_database.py
-- then run this file against elections.db with any SQLite tool.
-- Every query below is independent. Run them in order.
--
-- The tables: presidential_national, 13 rows, one per
-- presidential election, 1976 to 2024. presidential_state,
-- 663 rows, one per state and election. swing_states, 13 rows.
-- house_winners, 10,863 rows, one per House district and
-- election. house_seats, 25 rows, and house_division, 26 rows.
-- senate_winners, 841 rows, and senate_division, 26 rows.
-- midterm_history, 13 rows, 1978 to 2026. vetoes, 8 rows.
-- executive_orders, 8 rows. judicial_confirmations, 8 rows.
-- shutdowns, 6 rows. stakes_2026, 3 rows. forecasts_2026,
-- 6 rows. polls_2026, 6 rows. All figures come from the
-- verified elections project CSVs. See PROVENANCE.md.
-- The November 2026 results were added on Dec 21, 2026,
-- after all races were called. Final House: Democrats 260,
-- Republicans 175. Final Senate: Democratic caucus 56,
-- Republicans 44. The stakes, forecasts, and polls tables
-- stay as the pre election record, untouched.
-- ============================================================

-- Query 1.1: The first 5 presidential elections in the file.
-- SELECT * means "give me every column". ORDER BY year ASC
-- sorts oldest first, because ASC means ascending, smallest first.
-- LIMIT 5 stops after 5 rows, so the result stays small.
-- The first election is 1976: Carter beat Ford, 40,680,446
-- votes to 38,870,893, and won the Electoral College 297 to 240.
SELECT *
FROM presidential_national
ORDER BY year ASC
LIMIT 5;

-- Query 1.2: The 5 most recent presidential elections.
-- Same query, but DESC means descending, largest first, so the
-- newest elections come first. The newest is 2024: Trump beat
-- Harris, 77,302,580 votes to 75,017,613, and won the Electoral
-- College 312 to 226. Turnout in 2024 is 64.30 percent, a
-- provisional estimate, dated March 2, 2026.
SELECT *
FROM presidential_national
ORDER BY year DESC
LIMIT 5;

-- Query 1.3: The elections where the popular vote winner lost.
-- WHERE keeps only rows where wrong_winner is 1, which is how
-- SQLite stores true. There are exactly 2: 2000, Gore won the
-- popular vote by 519,208 votes but lost the Electoral College
-- 266 to 271, and 2016, Clinton won the popular vote by
-- 2,984,618 votes but lost the Electoral College 227 to 304.
-- Every other election from 1976 to 2024 went to the popular
-- vote winner.
SELECT year, dem_nominee, rep_nominee, dem_votes, rep_votes,
       pop_margin_pp, dem_ev, rep_ev, ev_winner
FROM presidential_national
WHERE wrong_winner = 1
ORDER BY year ASC;

-- Query 1.4: Every midterm in the file, oldest first.
-- The midterm_history table has 13 rows, 1978 to 2026.
-- The House change column is negative in 11 of the 13 rows.
-- The two exceptions are 1998, Democrats gained 5 seats, and
-- 2002, Republicans gained 8 seats. The worst loss is 2010,
-- Democrats lost 64 House seats. The newest row is 2026:
-- Republicans went from 219 House seats to 175, a loss of
-- 44, and from 53 Senate seats to 44, a loss of 9.
SELECT *
FROM midterm_history
ORDER BY midterm_year ASC;

-- Query 1.5: Every jurisdiction in the state results table, listed once.
-- DISTINCT collapses repeats. There are 51: the 50 states plus
-- the District of Columbia. 51 jurisdictions times 13 elections
-- is 663 rows, which is exactly how many rows presidential_state
-- holds, so every jurisdiction appears in every election.
SELECT DISTINCT state
FROM presidential_state
ORDER BY state ASC;

-- Query 1.6: The presidents named Bush, in the vetoes table.
-- LIKE '%Bush%' means "the president name contains the letters
-- Bush anywhere". The percent signs stand for any characters
-- before and after. There are 2: George H. W. Bush, 44 vetoes,
-- and George W. Bush, 12 vetoes. Ronald Reagan vetoed the most,
-- 78, and George H. W. Bush vetoed the second most.
SELECT president, term_start, term_end, total_vetoes,
       regular_vetoes, pocket_vetoes, overrides
FROM vetoes
WHERE president LIKE '%Bush%'
ORDER BY total_vetoes DESC;

-- Query 1.7: The long shutdowns, 20 days or more.
-- WHERE keeps only shutdowns with days of 20 or more, and
-- ORDER BY days DESC puts the longest first. There are 3:
-- Oct 1 to Nov 12, 2025, 43 days, the longest; Dec 22, 2018
-- to Jan 25, 2019, 35 days; and Dec 15, 1995 to Jan 6, 1996,
-- 21 days. All 6 shutdowns together total 123 days.
SELECT start, end, days, president, congress_control, cause
FROM shutdowns
WHERE days >= 20
ORDER BY days DESC;

-- Query 1.8: What was at stake in November 2026, before the election.
-- The stakes_2026 table has 3 rows: House, Senate, and
-- governorships. The House has 435 seats up, with 218 seated
-- Republicans, 214 seated Democrats, 1 independent who caucuses
-- with Republicans, and 2 vacant seats. The Senate has 35 seats
-- up, 22 held by Republicans and 13 by Democrats. 36
-- governorships are up, 18 held by each party. These are facts
-- as of Nov 2, 2026, the day before the election, kept as the
-- pre election record. What actually happened: Democrats won
-- the House 260 to 175 and the Senate caucus 56 to 44, and
-- governors finished at 30 Democrats and 20 Republicans.
SELECT *
FROM stakes_2026;

-- Query 1.9: The generic ballot polls from October 2026.
-- WHERE filters to one measure, so you compare polls of the
-- same kind, not approval ratings mixed with ballot polls.
-- There are 4 generic ballot rows: Silver Bulletin, Oct 28,
-- Democrats ahead by 8.7 points; RealClearPolling, Oct 30,
-- ahead by 8.9; NBC News, Oct 30, ahead by 7.0; NPR/PBS
-- News/Marist, Oct 20, ahead by 8.0. Polls are context, not
-- predictions, and none of them is a result.
SELECT source, date, dem_or_approve, rep_or_disapprove, lead
FROM polls_2026
WHERE measure = 'Generic ballot'
ORDER BY date DESC;

-- Query 1.10: The Cook House forecasts, newest first.
-- The forecasts_2026 table holds Cook House ratings as reported
-- on 4 dates in October 2026, plus Sabato and the Cook Senate
-- ratings. The latest Cook House snapshot, Oct 30, 2026, puts
-- 222 seats in Democratic categories, 195 in Republican
-- categories, and 18 as toss-ups. The earliest, Oct 9, put
-- 213 Democratic, 201 Republican, and 21 toss-ups, so the
-- Democratic categories rose by 9 seats over those 3 weeks.
-- These are pre election forecasts, kept untouched. The actual
-- result, Democrats 260 House seats, beat even the case where
-- Democrats won every toss-up, 240 seats, by 20 seats.
-- These are pre election forecasts, kept untouched. The actual
-- result, Democrats 260 House seats, beat even the case where
-- Democrats won every toss-up, 240 seats, by 20 seats.
SELECT forecaster, date, dem_category, rep_category, toss_ups
FROM forecasts_2026
WHERE chamber = 'House'
ORDER BY date DESC;
