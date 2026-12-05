# US Elections in SQL

I started with a simple question. How do American elections actually work, in the numbers, and can I prove the midterm effect, honestly, with SQL alone?

Every four years, Americans elect a president. Every two years, halfway through a president's term, they elect a new House and about a third of the Senate. Those midterms almost always cost the president's party seats. The popular vote winner lost the presidency twice, in 2000 and 2016. I wanted to see those patterns in the numbers, election by election, state by state, and to say plainly where the data is strong and where it is not.

Published at github.com/jwavalosq/sql-us-elections, story site https://jwavalosq.github.io/sql-us-elections/ Nothing has been posted to LinkedIn.

## The question I started with

I wanted to learn SQL on a country, not on toy data. So I asked: if I put 13 presidential elections, 12 midterms, 51 jurisdictions, and 10,863 House district results into one small database, what would SQL let me see that a headline would not?

The Electoral College is the body that formally elects the president. Each state gets electors equal to its House seats plus its 2 senators, 538 in total, and 270 wins. The popular vote winner usually wins the Electoral College, but not always. A midterm is the congressional election halfway through a president's four year term. A trifecta means one party holds the White House, the House, and the Senate at the same time. This project measures all three, with the queries to check every number.

## Why it matters

Elections decide who governs, and headlines pick one poll and run with it. A table of 13 elections, a table of 12 midterms, and a table of 6 shutdowns let you check the claim instead of repeating it. That is what SQL is for here: not to settle every debate, but to make the evidence checkable.

This project helps anyone who wants to learn SQL on real, small, clean tables, and anyone who wants a clear, sourced answer to how American elections work, what midterms do to a president, and what was at stake in November 2026.

## What I did, step by step

First, I took the 16 verified processed CSVs from my US elections Python project, built Nov 2, 2026 from MIT Election Lab data, the House and Senate party division tables, the Federal Election Commission, the University of Florida Election Lab, the American Presidency Project, the Federal Register, and October 2026 forecasts and polls. I counted every file myself instead of trusting the brief alone. The headline numbers all check out.

Next, I built a loader, `scripts/load_database.py`, that loads the 16 CSVs into a SQLite database with 16 tables and 12,525 rows in total. No values change.

Then I wrote six SQL files, one step at a time, in `sql/`. Each file is self contained and heavily commented, with the question in plain words, what you will learn, and how each query works line by line:

1. `sql/01_foundations.sql`: SELECT, WHERE, ORDER BY, LIMIT, DISTINCT, LIKE. Look at rows.
2. `sql/02_aggregations.sql`: COUNT, SUM, AVG, MIN, MAX, GROUP BY, HAVING. Count and group.
3. `sql/03_joins.sql`: INNER JOIN, LEFT JOIN, self-join. Combine tables and check they agree.
4. `sql/04_window_functions.sql`: ROW_NUMBER, RANK, running totals, LAG. Rank and compare without collapsing rows.
5. `sql/05_ctes_and_case.sql`: WITH clauses, CASE WHEN buckets, the midterm penalty and the trifecta scorecard. Break hard questions into steps.
6. `sql/06_capstone.sql`: five recruiter style interview questions, each answered in one well commented query.

I ran all 47 SQL statements against the database. Zero errors. I exported the key results to 14 CSVs in `results/`, and I built 8 charts from those results, in `charts/` and in `docs/charts/`. The story site is `docs/index.html`, with one chapter per ladder step.

## What I found

Every number below comes from the queries in this repo, checked against an independent Python check. Nothing here is guessed.

- Wrong winners: only 2 of 13 elections. In 2000, Gore won the popular vote by 519,208 votes but lost the Electoral College 266 to 271. In 2016, Clinton won the popular vote by 2,984,618 votes but lost the Electoral College 227 to 304.
- Popular vote margins: widest 1984, 18.04 points for Reagan. Narrowest 2000, 0.49 points for Gore. 7 of the 13 elections were decided by under 5 points.
- Turnout of eligible voters: 51.73 percent in 1996, the lowest, to 65.28 percent in 2020, the highest. The 2024 figure is 64.30 percent, a provisional estimate dated March 2, 2026.
- Close states: the number of states decided by under 5 points bounced between 3 in 1984 and 19 in 1976, with 8 each in 2020 and 2024. There is no steady decline in competitiveness in this measure.
- Midterms: the president's party lost House seats in 10 of 12 midterms, by an average of 21.17 seats and a median of 14 seats. The exceptions were 1998, Democrats gained 5, and 2002, Republicans gained 8. The worst losses were 2010, Democrats lost 64, and 1994, Democrats lost 54. In the Senate, the president's party gained in 3 midterms, broke even in 2, and lost in 7, for an average loss of 3.25 seats.
- Trifectas: 6 presidents entered a midterm holding a trifecta, and 5 of the 6 lost it. Only Jimmy Carter in 1978 kept it. The only midterm that created a trifecta was 2002.
- Vetoes: 237 in total, Carter through Biden. Reagan vetoed the most, 78, and George H. W. Bush is second with 44. George W. Bush and Obama vetoed the fewest, 12 each. Per year in office, George H. W. Bush leads at 11.0.
- Executive orders: 2,180 in total, Carter through Biden. Reagan issued the most, 381, then Clinton with 364. Biden issued the fewest, 162.
- Judicial confirmations: 2,341 Article III judges in total. Reagan confirmed the most, 383, then Clinton with 378. Supreme Court confirmations total 16 across the 8 presidents.
- Shutdowns: 6 major shutdowns since 1995, totaling 123 days. The longest is 43 days, Oct 1 to Nov 12, 2025. Two of the 6 happened under a unified government, which shows shutdowns are not only a divided government story.
- November 2026, pre election facts: the House has 218 seated Republicans, 214 seated Democrats, 1 independent who caucuses with Republicans, and 2 vacant seats, for a working margin of 219 to 214. Democrats need a net gain of 4 seats to reach 218. 35 Senate seats are up, 22 held by Republicans and 13 by Democrats, and Democrats need a net gain of 4 for a majority. 36 governorships are up, 18 held by each party.
- October 2026 forecasts, all labeled with source and date: Cook Political Report House ratings of Oct 30, 2026, 222 Democratic categories, 195 Republican categories, 18 toss-ups. Cook Senate ratings of Oct 6, 2026, 47 Democratic aligned, 46 Republican, 7 toss-ups. The latest generic ballot polls put Democrats ahead by 8.7 to 8.9 points.

## What it means

The midterm penalty is real, and it is not a one party story. Both parties lose House seats on average in midterms: Democrats by 25.17 seats, Republicans by 17.17. The penalty is also not a law of nature. It failed twice, in 1998 and 2002, and the Senate went the other way in 3 of the 12 midterms. A trifecta is even harder to hold: 5 of 6 were lost at the next midterm.

The wrong winner elections are the exception, not the rule, but they are the reason the Electoral College is argued about. Two elections in 49 years went against the popular vote, and both were close in the Electoral College: 5 votes in 2000, 77 votes in 2016.

And the 2026 starting point is unusually tight. A 219 to 214 working House margin means a net shift of 4 seats decides control, and the Cook forecast puts 18 House seats as toss-ups. That is why the forecasts matter, and why they are still only forecasts until the results are counted.

## How to run it yourself

### In Colab first

Open a new Google Colab notebook, clone or upload this project folder, install the requirements, and run the loader to rebuild the database. Then run each SQL file in order with Python sqlite3, or open the database and run the queries step by step. The loader rebuilds the database from the 16 CSVs, so you do not need a database file to start.

### On your laptop second

You need only Python and SQLite. The loader needs pandas to read the CSVs. Charts need matplotlib.

```bash
pip install -r requirements.txt
python3 scripts/load_database.py
sqlite3 elections.db < sql/01_foundations.sql
```

Repeat the last command for files 02 through 06, in order.

The database file is gitignored on purpose. You rebuild it any time with the load script, which loads the 16 processed CSVs in data/processed/. Those CSVs are copies of the verified files from the US elections Python project. Query outputs live in `results/`. Charts live in `charts/` and in `docs/charts/`. The story site is `docs/index.html`, with one chapter per ladder step.

## The data model

- `presidential_national`: one row per presidential election, 13 rows, 1976 to 2024. Popular vote, Electoral College, wrong winner flag, turnout.
- `presidential_state`: one row per state and election, 663 rows, 51 jurisdictions times 13 elections. State margins.
- `swing_states`: one row per election, 13 rows. States decided by under 5 points.
- `house_winners`: one row per House district and election, 10,863 rows, 1976 to 2024. Winner party per district.
- `house_seats`: one row per election year, 25 rows. House seats by party from the mirror file. Cross check only.
- `house_division`: one row per Congress, 25 rows, 95th to 119th. Official party division. Source for the midterm House series.
- `senate_winners`: one row per Senate race, 841 rows, 1976 to 2024, including 17 special elections.
- `senate_division`: one row per Congress, 25 rows, 95th to 119th. Official party division from senate.gov.
- `midterm_history`: one row per midterm, 12 rows, 1978 to 2022. Seat changes, trifecta before and after, turnout where reported.
- `vetoes`: one row per president, 8 rows, Carter to Biden.
- `executive_orders`: one row per president, 8 rows, Carter to Biden. Completed terms only.
- `judicial_confirmations`: one row per president, 8 rows, Carter to Biden. Article III confirmations.
- `shutdowns`: one row per major shutdown, 6 rows, 1995 to 2025.
- `stakes_2026`: one row per chamber group, 3 rows. House, Senate, governorships, as of Nov 2, 2026.
- `forecasts_2026`: one row per forecast snapshot, 6 rows. Cook and Sabato, October 2026.
- `polls_2026`: one row per poll or average, 6 rows. Generic ballot and Trump job approval, October 2026.

Total across all 16 tables: 12,525 rows. This is a small, clean dataset, which is the point: the SQL is the work here, not wrestling with a huge file.

## The honest limits, read this before you quote a total

No November 2026 results are in this project. The midterm happened on Nov 3, 2026, after the source Python project was built on Nov 2, 2026. The 2026 tables hold what was at stake, October 2026 forecasts, and October 2026 polls only. No 2026 result is invented anywhere. A follow-up row belongs in the tables once official results are in, and the story site says so in every chapter that touches 2026.

The House mirror file misses 10 Texas districts in 1996 and differs from the official division table by up to 4 seats in other years, and by 9 Republican seats in 1996. The midterm series uses the official division table, not the mirror. The mirror is kept as a cross check, and the join in step 3 shows the gaps.

MIT national totals differ from published candidate totals by under 0.1 percent, from write in handling and certification vintages. The analysis uses MIT totals consistently.

The 2024 turnout figure, 64.30 percent, is a provisional University of Florida estimate dated March 2, 2026. The 2020 figure, 65.28 percent, is the Wikipedia table value. Other versions of the same series report 65.99 or 66.4 percent for 2020. This project uses one series consistently and does not mix vintages.

The Dec 2018 to Jan 2019 shutdown is charted as 35 days, the commonly reported figure. CRS counts 34 full days without budget authority.

Cook and Sabato ratings are paywalled at the source. All numbers here come from secondary reports of those ratings, attributed that way, with dates. They are never presented as directly observed Cook or Sabato pages. Governor toss-ups are not presented as a single number, because sources conflict, 5 versus 3.

Trump second term figures are in progress: 2 vetoes so far, about 130 or more executive orders through May 2026, provisional, and 34 judicial confirmations as of late March 2026. They are noted in text and excluded from the completed term tables.

Bills enacted per Congress were cut from the source project because no clean verified table was secured. This project does not guess them either. Chapter 03 of the source project, and the vetoes, executive orders, confirmations, and shutdowns tables here, are used instead, and the cut is named.

No language model was trained or used here. This project is SQL only, by design: the point is to master SQL.

## Files

- `scripts/load_database.py`: loads the 16 CSVs in data/processed/ and builds elections.db.
- `scripts/export_results.py`: runs the key queries and writes `results/` CSVs.
- `scripts/make_charts.py`: builds the 8 charts from `results/` CSVs.
- `sql/`: the six ladder files, in order.
- `results/`: 14 CSV outputs of the key queries.
- `charts/` and `docs/charts/`: 8 charts.
- `docs/index.html`: the story site, one chapter per ladder step.
- `data/processed/`: the 16 source CSVs, copied from the verified US elections Python project.
- `BUILD_REPORT.md`, `PROVENANCE.md`: sources, build steps, verification log.

Published at github.com/jwavalosq/sql-us-elections, story site https://jwavalosq.github.io/sql-us-elections/
