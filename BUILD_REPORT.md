# Build Report: US Elections in SQL

## What was built

A SQL only portfolio project on the verified US elections data from the published Python project, in the same story driven style as the China in SQL, Executive Orders in SQL, and Retail in SQL projects, but on American elections: presidential elections, midterms, trifectas, vetoes, executive orders, confirmations, shutdowns, and the November 2026 stakes. Published at github.com/jwavalosq/sql-us-elections, story site https://jwavalosq.github.io/sql-us-elections/ Built locally Dec 4, 2026. Nothing was posted anywhere, and nothing was signed into anywhere.

## Sources

See `PROVENANCE.md` for full source notes. In short: 16 processed CSVs copied from ~/workspace/us-elections-midterm-effect/data/processed/, themselves built Nov 2, 2026 from MIT Election Lab data, the House and Senate party division tables, the Federal Election Commission, the University of Florida Election Lab, the American Presidency Project, the Federal Register, and October 2026 forecasts and polls.

## Build steps

1. Read all 16 processed CSVs and counted rows and columns myself, instead of trusting the task brief alone. The brief headline numbers all check out: wrong winners only 2000 and 2016; midterms 1978 to 2022, president's party lost House seats in 10 of 12, average 21.2 seats; 5 of 6 trifectas lost.
2. Wrote `scripts/load_database.py`, which loads the 16 CSVs into elections.db with 16 tables, 12,525 rows in total. No data was re-downloaded. Every file was present in the Python project folder.
3. Wrote the six ladder files in `sql/`, each with plain language header comments: the question, what you will learn, and how each query works line by line.
4. Ran every SQL file against a freshly rebuilt database. Zero errors allowed, zero errors found.
5. Wrote `scripts/export_results.py` (14 results CSVs) and `scripts/make_charts.py` (8 charts, saved to both `charts/` and `docs/charts/`).
6. Wrote `docs/index.html` (one chapter per ladder step), `README.md`, this report, and `PROVENANCE.md`.
7. Grepped the whole folder for the em-dash character. Result: zero matches in text files.
8. Verified the story site references only charts that exist in `docs/charts/`, and that every chart PNG is a valid image file.

## Verification log

Table counts, measured:
- presidential_national: 13 rows, 1976 to 2024.
- presidential_state: 663 rows, 51 jurisdictions times 13 elections.
- swing_states: 13 rows.
- house_winners: 10,863 rows.
- house_seats: 25 rows.
- house_division: 25 rows.
- senate_winners: 841 rows, including 17 special elections.
- senate_division: 25 rows.
- midterm_history: 12 rows, 1978 to 2022.
- vetoes: 8 rows.
- executive_orders: 8 rows.
- judicial_confirmations: 8 rows.
- shutdowns: 6 rows.
- stakes_2026: 3 rows.
- forecasts_2026: 6 rows.
- polls_2026: 6 rows.
- Total: 12,525 rows. Database file: elections.db, about 647 KB, gitignored by design.

SQL execution (all statements run with Python sqlite3, executescript, against a freshly rebuilt database):
- sql/01_foundations.sql: 10 statements, 0 errors
- sql/02_aggregations.sql: 12 statements, 0 errors
- sql/03_joins.sql: 7 statements, 0 errors
- sql/04_window_functions.sql: 7 statements, 0 errors
- sql/05_ctes_and_case.sql: 6 statements, 0 errors
- sql/06_capstone.sql: 5 statements, 0 errors
- Total: 47 statements, 0 errors.

Headline figures, all matched between SQL and an independent Python check, no adjustments:
- Wrong winners: 2000 and 2016 only. Gore popular margin 519,208 votes, 0.49 points, Electoral College 266 to 271. Clinton popular margin 2,984,618 votes, 2.18 points, Electoral College 227 to 304.
- Total votes: 81,601,344 in 1976, 158,528,503 in 2020, the largest, 155,410,204 in 2024. Average 114,812,158. Running total across 13 elections: 1,492,558,055.
- Popular vote margin: widest 1984, 18.04 points. Narrowest 2000, 0.49 points. Average Democratic share 47.41 percent, average Republican share 47.71 percent. Margin buckets: landslide 10 points or more, 1 election. Clear win 5 to under 10 points, 5 elections. Close under 5 points, 7 elections.
- Turnout: average 58.27 percent across the 12 elections with data. Lowest 51.73 in 1996. Highest 65.28 in 2020. 2024 is 64.30, provisional. Biggest rise 2020, up 6.10 points. Biggest fall 1996, down 6.49 points. 1976 turnout is NULL.
- Close states: average 10.62 per election, total 138 state-years. Most 19 in 1976, fewest 3 in 1984, 8 each in 2020 and 2024. Buckets: 15 or more, 3 elections. 8 to 14, 7 elections. Under 8, 3 elections.
- Closest states 2024: Wisconsin 0.86 points Republican, Michigan 1.41 Republican, Pennsylvania 1.71 Republican, Georgia 2.19 Republican, New Hampshire 2.76 Democratic. Closest 2020: Georgia 0.24 Democratic, Arizona 0.31 Democratic.
- State wins: Republicans 389 state-years, Democrats 274, out of 663.
- House district wins: Democrats 5,723, Republicans 5,067, Democratic-Farmer-Labor 59, Independent 10, Independent-Republican 2, FOGLIETTA (DEMOCRAT) 1, out of 10,863.
- Midterms: House losses 10 of 12, average change minus 21.17, median loss 14, worst minus 64 in 2010, best plus 8 in 2002. Senate average change minus 3.25, gains in 3, even in 2, losses in 7, worst minus 10 in 1994. By party: Democrats average House change minus 25.17, Senate minus 4.5. Republicans average House change minus 17.17, Senate minus 2.0. Loss buckets: big loss 30 or more seats, 4 midterms. Loss under 30 seats, 6 midterms. Gain, 2 midterms. Biggest midterm to midterm swing: 1994, minus 46 seats from 1990.
- Trifectas: entered 6, lost 5, kept 1, Carter 1978, created 1, 2002. 83.3 percent of trifectas lost.
- House control flips: 5, at the 104th, 110th, 112th, 116th, and 118th Congresses.
- Vetoes: total 237, average 29.63, overrides 20. Reagan 78, George H. W. Bush 44, Clinton 37, Carter 31, Biden 13, George W. Bush 12, Obama 12, Trump first term 10. Per year: George H. W. Bush 11.0, Reagan 9.75, Carter 7.75, Clinton 4.63, Biden 3.25, Trump first term 2.5, George W. Bush 1.5, Obama 1.5.
- Executive orders: total 2,180, average 272.5. Reagan 381, Clinton 364, Carter 320, George W. Bush 291, Obama 276, Trump first term 220, George H. W. Bush 166, Biden 162.
- Judicial confirmations: total Article III 2,341, average 292.63, Supreme Court 16. Reagan 383, Clinton 378, Obama 329, George W. Bush 327, Carter 262, Biden 235, Trump first term 234, George H. W. Bush 193.
- Shutdowns: 6 episodes, 123 days total, average 20.5 days. Longest 43 days, Oct 1 to Nov 12, 2025. Shortest 3 days, Jan 2018. Two under unified government: Jan 2018 and Oct 2025.
- House mirror check: gaps from the official division table are 0 to 4 seats in most years. Largest: 1996, Republican gap 9 seats, mirror misses 10 Texas districts. 2010, gap 4 seats on each side.
- 2026 stakes: House 218 seated Republicans, 214 seated Democrats, 1 independent caucusing with Republicans, 2 vacant, working margin 219 to 214, Democrats need a net gain of 4. Senate 35 seats up, 22 Republican held, 13 Democratic held, Democrats need a net gain of 4. Governorships 36 up, 18 held by each party.
- 2026 forecasts: Cook House Oct 30, 2026, 222 Democratic categories, 195 Republican, 18 toss-ups. Cook Senate Oct 6, 2026, 47 Democratic aligned, 46 Republican, 7 toss-ups. Against the majority line: House Democrats 4 above 218, Senate Democrats 4 below 51.
- 2026 polls: Silver Bulletin generic ballot Oct 28, Democrats ahead by 8.7 points. RealClearPolling Oct 30, ahead by 8.9. Trump job approval, RealClearPolitics Oct 26: 38.4 percent approve, 60.1 percent disapprove.

Corrections made during verification (caught before delivery, not glossed over):
- The first draft of the aggregations comments gave the wrong average close state count, 11.08. Corrected to the measured SQL value, 10.62.
- The first draft of the window functions comments gave the wrong running total of votes, 1,543,000,000, and named 2004 as the biggest turnout rise. Corrected to the measured values: running total 1,492,558,055, biggest rise 2020 at 6.10 points, second 2004 at 5.89 points.
- The first draft of the CTE comments gave Clinton vetoes per year as 4.625. Corrected to the rounded SQL value, 4.63, and the full per year ranking was added.
- A broken sentence left by an edit in the vetoes per year comment was repaired in full.

## What was not done

- No November 2026 results were added, because none are in the source project and none were invented. The 2026 tables hold stakes, forecasts, and polls only. Pending follow-up: add a 2026 results row to midterm_history and to the stakes tables once official results are in, and update the story site chapters that say results are pending.
- Published to GitHub Dec 4, 2026, with a Pages story site. No LinkedIn post.
- No rows were invented. No data was re-downloaded. No language model was trained or used.
