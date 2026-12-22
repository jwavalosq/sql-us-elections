-- ============================================================
-- Step 6: Capstone. Five recruiter style interview questions.
--
-- Each question is answered in one well commented query.
-- Try each question yourself first, then read the answer.
-- Every number below comes from the tables in this project.
-- Sources are named in PROVENANCE.md. No figure is invented.
-- The November 2026 results were added on Dec 21, 2026,
-- after all races were called. Question 5 now scores the
-- October 2026 pre election forecasts against what actually
-- happened: Democrats flipped both chambers.
-- ============================================================

-- Capstone 1: When did the popular vote winner lose the presidency?
-- Answer: twice, in 2000 and 2016. In 2000, Gore won the popular
-- vote by 519,208 votes, a margin of 0.49 points, but lost the
-- Electoral College 266 to 271. In 2016, Clinton won the popular
-- vote by 2,984,618 votes, a margin of 2.18 points, but lost the
-- Electoral College 227 to 304. The vote margin column is
-- computed in SQL, not typed in: ABS(dem_votes - rep_votes).
-- The Electoral College has 538 votes, so 270 wins. Both wrong
-- winners lost by narrow Electoral College margins, 5 votes in
-- 2000 and 77 votes in 2016, after winning the popular vote.
-- This query lists only the wrong winner rows, so a reader sees
-- the exception, not just the rule that the popular winner
-- usually wins.
SELECT year,
       dem_nominee,
       rep_nominee,
       ABS(dem_votes - rep_votes) AS popular_vote_margin_votes,
       ROUND(pop_margin_pp, 2) AS popular_vote_margin_pp,
       pop_winner,
       dem_ev,
       rep_ev,
       ev_winner,
       dem_ev + rep_ev + other_ev AS total_ev_cast
FROM presidential_national
WHERE wrong_winner = 1
ORDER BY year ASC;

-- Capstone 2: How bad is the midterm penalty, and what are the exceptions?
-- Answer: the president's party lost House seats in 11 of 13
-- midterms, 1978 to 2026, by an average of 22.92 seats and a
-- median of 15 seats. The exceptions are 1998, Democrats gained
-- 5 under Clinton, and 2002, Republicans gained 8 under George
-- W. Bush. The worst losses are 2010, Democrats lost 64 under
-- Obama, 1994, Democrats lost 54 under Clinton, and 2026,
-- Republicans lost 44 under Trump. In the Senate the
-- president's party gained in 3 midterms, 1982, 2002, and
-- 2018, broke even in 2, 1998 and 2022, and lost in 8, for an
-- average loss of 3.69 seats. This query returns the
-- full midterm table with a penalty label, so the exceptions
-- are visible in the same result as the rule.
SELECT midterm_year,
       president,
       president_party,
       house_change,
       senate_change,
       CASE
           WHEN house_change > 0 THEN 'Exception: gained seats'
           WHEN house_change <= -30 THEN 'Big loss: 30 or more seats'
           ELSE 'Loss: under 30 seats'
       END AS penalty_label
FROM midterm_history
ORDER BY midterm_year ASC;

-- Capstone 3: How often does a trifecta survive a midterm?
-- Answer: 7 presidents entered a midterm holding a trifecta,
-- and 6 of the 7 lost it, 85.7 percent. Only Jimmy Carter in
-- 1978 kept it. The 6 who lost it are Clinton in 1994, George
-- W. Bush in 2006, Obama in 2010, Trump in 2018, Biden in
-- 2022, and Trump again in 2026. The only midterm that
-- created a trifecta is 2002, when George W. Bush entered
-- divided and left unified. So a trifecta survived 1 of 7
-- midterms, and was created in 1 of 6 divided starts. This
-- query lists the 7 trifecta entries and the 1 creation,
-- with the before and after state in plain words.
SELECT midterm_year,
       president,
       president_party,
       house_change,
       senate_change,
       CASE
           WHEN unified_before = 1 AND unified_after = 1 THEN 'Kept the trifecta'
           WHEN unified_before = 1 AND unified_after = 0 THEN 'Lost the trifecta'
           WHEN unified_before = 0 AND unified_after = 1 THEN 'Created a trifecta'
           ELSE 'Stayed divided'
       END AS trifecta_outcome
FROM midterm_history
WHERE (unified_before = 1 OR unified_after = 1)
ORDER BY midterm_year ASC;

-- Capstone 4: What does a midterm actually change for a president?
-- Answer: a midterm that costs the president's party a chamber
-- changes the tools available. Vetoes rise when Congress is
-- controlled by the other party: Reagan vetoed 78 bills and
-- George H. W. Bush 44, while George W. Bush and Obama vetoed
-- 12 each. Executive orders are the workaround when Congress
-- will not act: 2,180 in total across the 8 presidents, Reagan
-- most with 381. Federal judges need Senate confirmation, so
-- losing the Senate slows confirmations: 2,341 Article III
-- judges in total, Reagan most with 383. Shutdowns total 6
-- episodes and 123 days, and 2 of the 6 happened under a
-- unified government, so shutdowns are not only a divided
-- government story. This query joins the three per president
-- tables into one row per president. It shows the tools side
-- by side. It does not prove the midterm caused any single
-- number. Vetoes, orders, and confirmations also follow the
-- president, the Congress, and the issues of the day. Say that
-- in an interview, do not claim a single cause.
SELECT v.president,
       v.term_start,
       v.term_end,
       v.total_vetoes,
       e.executive_orders,
       j.total_article_iii AS judges_confirmed,
       j.supreme_court
FROM vetoes AS v
INNER JOIN executive_orders AS e
    ON v.president = e.president
INNER JOIN judicial_confirmations AS j
    ON v.president = j.president
ORDER BY v.total_vetoes DESC;

-- Capstone 5: What was at stake in November 2026, what did the forecasts say, and what actually happened?
-- Answer: before the election, the House stood at 218 seated
-- Republicans, 214
-- seated Democrats, 1 independent who caucuses with
-- Republicans, and 2 vacant seats, a working margin of 219 to
-- 214. Democrats need a net gain of 4 seats to reach 218. The
-- Senate has 35 seats up, 22 held by Republicans and 13 by
-- Democrats, and Democrats need a net gain of 4 for a majority.
-- 36 governorships are up, 18 held by each party. The latest
-- forecasts, all labeled with source and date: Cook Political
-- Report House ratings as reported Oct 30, 2026, 222 Democratic
-- categories, 195 Republican, 18 toss-ups. Cook Senate ratings
-- as reported Oct 6, 2026, 47 Democratic aligned, 46
-- Republican, 7 toss-ups. The latest generic ballot polls:
-- Silver Bulletin, Oct 28, Democrats ahead by 8.7 points, and
-- RealClearPolling, Oct 30, ahead by 8.9. Trump job approval:
-- RealClearPolitics average, Oct 26, 38.4 percent approve,
-- 60.1 percent disapprove. All of that is the pre election
-- record, kept untouched. What actually happened on Nov 3,
-- 2026: all races were called, the last House races being the
-- Louisiana runoffs of Dec 12, 2026, called by AP for
-- Republicans. Democrats won the House 260 to 175 and flipped
-- the Senate to a 56 to 44 Democratic caucus, 54 Democrats
-- plus 2 independents. Republicans lost 44 House seats from
-- the 119th Congress division of 219, while Democrats gained
-- a net 45, from 215 to 260, because one seat was vacant at
-- convening. In the Senate, 35 seats were up, Democrats won
-- 22 and Republicans 13, a net gain of 9, with flips in NC,
-- SC, OH, KS, ME, AK, MS, TX, and IA. Governors finished at
-- 30 Democrats and 20 Republicans. The House popular vote,
-- Democrats 56.3 percent and Republicans 42.1 percent, is an
-- unofficial Cook tally, and FEC certified national totals
-- were not yet available on Dec 21, 2026. Turnout was about
-- 49.1 percent of eligible voters, preliminary. Against the
-- forecasts, the actual House result beat even an all
-- toss-ups Democratic outcome, 240 seats, by 20 seats, and
-- the actual Senate caucus, 56, beat the all toss-ups outcome
-- of 54 by 2 seats. The forecasts pointed the right way and
-- still understated the result. This query
-- joins the stakes to the latest Cook forecast per chamber, and
-- keeps the governorships row with NULL forecast columns,
-- because there is no Cook governor forecast row in this file.
-- A LEFT JOIN keeps the row. An INNER JOIN would have dropped it.
WITH latest AS (
    SELECT chamber,
           MAX(date) AS latest_date
    FROM forecasts_2026
    WHERE forecaster LIKE 'Cook%'
    GROUP BY chamber
)
SELECT s.chamber,
       s.seats_up,
       s.current_majority,
       s.rep_seats,
       s.dem_seats,
       s.other_seats,
       s.vacant_seats,
       f.forecaster,
       f.date AS forecast_date,
       f.dem_category,
       f.rep_category,
       f.toss_ups
FROM stakes_2026 AS s
LEFT JOIN forecasts_2026 AS f
    ON s.chamber = f.chamber
    AND f.date = (SELECT latest_date FROM latest WHERE latest.chamber = s.chamber)
ORDER BY s.chamber ASC;
