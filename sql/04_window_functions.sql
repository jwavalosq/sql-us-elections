-- ============================================================
-- Step 4: Window functions. RANK, ROW_NUMBER, running totals, LAG.
--
-- The question: how do I rank things, track a running total,
-- and compare each year with the year before, without
-- collapsing rows?
--
-- What you will learn:
--   A window function computes across rows related to the
--   current row, but keeps every row in the result. GROUP BY
--   collapses groups. Window functions do not.
--   RANK gives tied rows the same number, then skips the next
--   number. ROW_NUMBER never ties: it gives every row its own
--   number, even when values are equal.
--   LAG pulls the previous row's value, so you can compute
--   change from one row to the next.
--   A running total sums every row up to the current row, with
--   SUM(...) OVER (ORDER BY ... ROWS UNBOUNDED PRECEDING).
--
-- How to run this file: build the database first with
--   python3 scripts/load_database.py
-- then run this file against elections.db with any SQLite tool.
-- Every query below is independent. Run them in order.
-- ============================================================

-- Query 4.1: Rank presidential elections by total votes.
-- RANK() OVER (ORDER BY total_votes DESC) ranks the biggest
-- election first. 2020 is rank 1, with 158,528,503 votes.
-- 2024 is rank 2, with 155,410,204. 1976 is rank 13, the
-- smallest, with 81,601,344. The total nearly doubled from
-- 1976 to 2020. No rows are collapsed: all 13 elections are
-- still in the result, each with its rank beside it.
SELECT year,
       total_votes,
       RANK() OVER (ORDER BY total_votes DESC) AS votes_rank
FROM presidential_national
ORDER BY votes_rank ASC;

-- Query 4.2: The closest states in 2024, ranked.
-- ROW_NUMBER() OVER (ORDER BY ABS(margin_pp) ASC) numbers the
-- states from the closest margin outward. ABS takes the absolute
-- value, so a Democratic win by 1 point and a Republican win by
-- 1 point rank the same way. The 5 closest states in 2024 are
-- Wisconsin, 0.86 points Republican, Michigan, 1.41 Republican,
-- Pennsylvania, 1.71 Republican, Georgia, 2.19 Republican, and
-- New Hampshire, 2.76 Democratic. In 2020 the closest were
-- Georgia, 0.24 Democratic, and Arizona, 0.31 Democratic.
SELECT state,
       state_po,
       ROUND(margin_pp, 2) AS margin_pp,
       winner,
       ROW_NUMBER() OVER (ORDER BY ABS(margin_pp) ASC) AS closeness_rank
FROM presidential_state
WHERE year = 2024
ORDER BY closeness_rank ASC
LIMIT 10;

-- Query 4.3: How did each midterm compare with the one before it?
-- LAG(house_change) OVER (ORDER BY midterm_year ASC) pulls the
-- previous midterm's House change. The change column subtracts
-- it, so you see the swing from one midterm to the next. The
-- biggest swing is 1994: minus 54 after minus 8 in 1990, a
-- swing of minus 46 seats. The next biggest swing is minus
-- 34 seats, twice: 2010, minus 64 after minus 30 in 2006, and
-- 2026, minus 44 after minus 10 in 2022. The first row,
-- 1978, has no previous midterm in the file, so LAG returns
-- NULL and the change is NULL too.
SELECT midterm_year,
       president,
       house_change,
       LAG(house_change) OVER (ORDER BY midterm_year ASC) AS prev_house_change,
       house_change - LAG(house_change) OVER (ORDER BY midterm_year ASC) AS swing_vs_prev
FROM midterm_history
ORDER BY midterm_year ASC;

-- Query 4.4: The running total of votes cast for president.
-- SUM(total_votes) OVER (ORDER BY year ASC ROWS BETWEEN
-- UNBOUNDED PRECEDING AND CURRENT ROW) adds each election's
-- votes to all the ones before it. By 2024, the running total
-- across the 13 elections reaches 1,492,558,055 votes, about
-- 1,493 million. A running total answers a
-- different question than an average: it shows the scale of
-- the whole span, not the typical election.
SELECT year,
       total_votes,
       SUM(total_votes) OVER (
           ORDER BY year ASC
           ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
       ) AS running_total_votes
FROM presidential_national
ORDER BY year ASC;

-- Query 4.5: Rank presidents by vetoes.
-- RANK() OVER (ORDER BY total_vetoes DESC) ranks Reagan first
-- with 78 vetoes, George H. W. Bush second with 44, Clinton
-- third with 37, Carter fourth with 31, Biden fifth with 13,
-- and George W. Bush and Obama tied sixth with 12 each. The tie
-- matters: RANK gives both of them 6, then skips 7, so Trump,
-- first term, with 10 vetoes, is rank 8. ROW_NUMBER would have
-- given them 6 and 7 instead, hiding the tie.
SELECT president,
       total_vetoes,
       RANK() OVER (ORDER BY total_vetoes DESC) AS veto_rank
FROM vetoes
ORDER BY veto_rank ASC;

-- Query 4.6: How did turnout change from one election to the next?
-- LAG(vep_turnout_pct) pulls the previous election's turnout.
-- The change column shows the rise or fall in points. The
-- biggest rise is 2020, up 6.10 points from 59.18 in 2016 to
-- 65.28. The second biggest rise is 2004, up 5.89 points from
-- 54.24 in 2000 to 60.13. The biggest fall is 1996, down 6.49
-- points from 58.22 in 1992 to 51.73. Turnout in 2024 fell
-- 0.98 points from 2020, to 64.30 percent, provisional.
-- The 1980 change is NULL, because the 1976 turnout cell is
-- NULL, so there is no previous value to subtract. Read the
-- NULL as "no comparison possible", not as zero.
SELECT year,
       vep_turnout_pct,
       LAG(vep_turnout_pct) OVER (ORDER BY year ASC) AS prev_turnout_pct,
       ROUND(vep_turnout_pct - LAG(vep_turnout_pct) OVER (ORDER BY year ASC), 2) AS turnout_change_pp
FROM presidential_national
ORDER BY year ASC;

-- Query 4.7: Rank the shutdowns by length.
-- ROW_NUMBER() OVER (ORDER BY days DESC) numbers the shutdowns
-- from longest to shortest. The 2025 shutdown is rank 1 at 43
-- days, Oct 1 to Nov 12, 2025. The 2018 to 2019 shutdown is
-- rank 2 at 35 days. The 1995 to 1996 shutdown is rank 3 at 21
-- days. The shortest is rank 6, the January 2018 shutdown at
-- 3 days. Two of the 6 shutdowns happened under a unified
-- government, the January 2018 and October 2025 ones, which
-- shows shutdowns are not only a divided government story.
SELECT start,
       end,
       days,
       president,
       congress_control,
       ROW_NUMBER() OVER (ORDER BY days DESC) AS length_rank
FROM shutdowns
ORDER BY length_rank ASC;
