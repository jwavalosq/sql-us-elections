# Build Report: US Elections in SQL

## What was built

A SQL only portfolio project on the verified US elections data from the published Python project, in the same story driven style as the China in SQL, Executive Orders in SQL, and Retail in SQL projects, but on American elections: presidential elections, midterms, trifectas, vetoes, executive orders, confirmations, shutdowns, and the November 2026 stakes. Published at github.com/jwavalosq/sql-us-elections, story site https://jwavalosq.github.io/sql-us-elections/ Built locally Dec 4, 2026. Updated Dec 21, 2026 with the official Nov 3, 2026 midterm results, after all races were called. Nothing was posted to LinkedIn.

## Sources

See `PROVENANCE.md` for full source notes. In short: 16 processed CSVs copied from ~/workspace/us-elections-midterm-effect/data/processed/, themselves built Nov 2, 2026 from MIT Election Lab data, the House and Senate party division tables, the Federal Election Commission, the University of Florida Election Lab, the American Presidency Project, the Federal Register, and October 2026 forecasts and polls. The Dec 21, 2026 update adds the Nov 3, 2026 results from the Cook Political Report analysis of Dec 15, 2026, the NACo midterm analysis following AP, and the AP final calls, with caveats from the Real Instituto Elcano analysis. Full links are in PROVENANCE.md.

## Build steps

1. Read all 16 processed CSVs and counted rows and columns myself, instead of trusting the task brief alone. The brief headline numbers all check out: wrong winners only 2000 and 2016. At first build, midterms 1978 to 2022, president's party lost House seats in 10 of 12, average 21.2 seats, and 5 of 6 trifectas were lost. Those figures were recomputed on Dec 21, 2026 once the 2026 result was added, and the current figures are in the verification log below.
2. Wrote `scripts/load_database.py`, which loads the 16 CSVs into elections.db with 16 tables, 12,528 rows in total after the 2026 update, 12,525 before it. No data was re-downloaded for the first build. Every file was present in the Python project folder.
3. Wrote the six ladder files in `sql/`, each with plain language header comments: the question, what you will learn, and how each query works line by line.
4. Ran every SQL file against a freshly rebuilt database. Zero errors allowed, zero errors found.
5. Wrote `scripts/export_results.py` (14 results CSVs) and `scripts/make_charts.py` (8 charts, saved to both `charts/` and `docs/charts/`).
6. Wrote `docs/index.html` (one chapter per ladder step), `README.md`, this report, and `PROVENANCE.md`.
7. Grepped the whole folder for the em-dash character. Result: zero matches in text files.
8. Verified the story site references only charts that exist in `docs/charts/`, and that every chart PNG is a valid image file.
9. Dec 21, 2026 update: appended the 2026 row to midterm_history, 2026, Donald Trump, R, House 219 to 175, change minus 44, Senate 53 to 44, change minus 9, trifecta before, no trifecta after, turnout 49.1 preliminary, and the 120th Congress to house_division, 260 Democrats, 175 Republicans, 0 other, 0 vacant, majority D, and to senate_division, 54 Democrats, 44 Republicans, 2 other, 0 vacant, majority D. That is 3 new rows, taking the database from 12,525 to 12,528 rows, verified by the loader count. The October 2026 forecasts, polls, and stakes tables were left untouched and are labeled pre election everywhere. Rebuilt elections.db with the loader, reran all six SQL files, regenerated the results CSVs, and regenerated charts 04_house_change and 05_senate_change in both charts/ and docs/charts/, now titled 1978 to 2026. Updated every SQL comment, README line, and story site chapter that stated the old 1978 to 2022 headlines.

## Verification log

Table counts, measured:
- presidential_national: 13 rows, 1976 to 2024.
- presidential_state: 663 rows, 51 jurisdictions times 13 elections.
- swing_states: 13 rows.
- house_winners: 10,863 rows.
- house_seats: 25 rows.
- house_division: 26 rows, 95th to 120th Congress.
- senate_winners: 841 rows, including 17 special elections.
- senate_division: 26 rows, 95th to 120th Congress.
- midterm_history: 13 rows, 1978 to 2026.
- vetoes: 8 rows.
- executive_orders: 8 rows.
- judicial_confirmations: 8 rows.
- shutdowns: 6 rows.
- stakes_2026: 3 rows.
- forecasts_2026: 6 rows.
- polls_2026: 6 rows.
- Total: 12,528 rows, verified by the loader on Dec 21, 2026. Database file: elections.db, about 647 KB, gitignored by design.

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
- Midterms, 1978 to 2026, 13 midterms: House losses 11 of 13, average change minus 22.92, median change minus 15, worst minus 64 in 2010, then minus 54 in 1994, then minus 44 in 2026, best plus 8 in 2002. House change sums to minus 298 seats. Senate average change minus 3.69, sum minus 48, gains in 3, even in 2, losses in 8, worst minus 10 in 1994. By party: Democrats, 6 midterms, average House change minus 25.17, Senate minus 4.5. Republicans, 7 midterms, House sum minus 147, average House change minus 21.0, Senate minus 3.0. Loss buckets: big loss 30 or more seats, 5 midterms. Loss under 30 seats, 6 midterms. Gain, 2 midterms. Biggest midterm to midterm swing: 1994, minus 46 seats from 1990. Next biggest swing minus 34, twice, 2010 and 2026.
- Trifectas: entered 7, lost 6, kept 1, Carter 1978, created 1, 2002. 85.7 percent of trifectas lost.
- House control flips: 6, at the 104th, 110th, 112th, 116th, 118th, and 120th Congresses.
- Vetoes: total 237, average 29.63, overrides 20. Reagan 78, George H. W. Bush 44, Clinton 37, Carter 31, Biden 13, George W. Bush 12, Obama 12, Trump first term 10. Per year: George H. W. Bush 11.0, Reagan 9.75, Carter 7.75, Clinton 4.63, Biden 3.25, Trump first term 2.5, George W. Bush 1.5, Obama 1.5.
- Executive orders: total 2,180, average 272.5. Reagan 381, Clinton 364, Carter 320, George W. Bush 291, Obama 276, Trump first term 220, George H. W. Bush 166, Biden 162.
- Judicial confirmations: total Article III 2,341, average 292.63, Supreme Court 16. Reagan 383, Clinton 378, Obama 329, George W. Bush 327, Carter 262, Biden 235, Trump first term 234, George H. W. Bush 193.
- Shutdowns: 6 episodes, 123 days total, average 20.5 days. Longest 43 days, Oct 1 to Nov 12, 2025. Shortest 3 days, Jan 2018. Two under unified government: Jan 2018 and Oct 2025.
- House mirror check: gaps from the official division table are 0 to 4 seats in most years. Largest: 1996, Republican gap 9 seats, mirror misses 10 Texas districts. 2010, gap 4 seats on each side.
- 2026 stakes, pre election, as of Nov 2, 2026: House 218 seated Republicans, 214 seated Democrats, 1 independent caucusing with Republicans, 2 vacant, working margin 219 to 214, Democrats needed a net gain of 4. Senate 35 seats up, 22 Republican held, 13 Democratic held, Democrats needed a net gain of 4. Governorships 36 up, 18 held by each party.
- 2026 forecasts, pre election, kept untouched: Cook House Oct 30, 2026, 222 Democratic categories, 195 Republican, 18 toss-ups. Cook Senate Oct 6, 2026, 47 Democratic aligned, 46 Republican, 7 toss-ups. Against the majority line: House Democrats 4 above 218, Senate Democrats 4 below 51.
- 2026 result, Nov 3, 2026, all races called, last House races the Louisiana runoffs of Dec 12, 2026, called by AP for Republicans: House Democrats 260, Republicans 175. Senate Democratic caucus 56, 54 Democrats plus 2 independents, Republicans 44. Democrats flipped both chambers, and the Republican trifecta that entered the midterm was lost. Senate seats up 35, Democrats won 22, Republicans won 13, net Democratic gain 9, flips in NC, SC, OH, KS, ME, AK, MS, TX, and IA. Governors finished at 30 Democrats and 20 Republicans. House popular vote Democrats 56.3 percent, Republicans 42.1 percent, an unofficial Cook tally, with FEC certified national totals not yet available on Dec 21, 2026. Turnout about 49.1 percent of eligible voters, preliminary.
- How the 2026 House change is counted, stated plainly so the two numbers do not look like a contradiction: midterm_history measures the president's party against the prior Congress division table. The 119th Congress division is 219 Republicans, 215 Democrats, 1 vacant. Republicans finished at 175, so the president party change is minus 44. Democrats went from 215 to 260, a net gain of 45. Both are true at once, because one seat was vacant at convening. The 2024 election result itself was 220 Republicans and 215 Democrats, with the vacancy appearing by the time the 119th Congress convened. The Senate count has no such gap: 53 Republicans before, 44 after, change minus 9, and the Democratic caucus went from 47 to 56, a net gain of 9.
- Forecast against actual: Cook Oct 30 House 222 Democratic categories, 195 Republican, 18 toss-ups. Winning every toss-up would have given Democrats 240 seats. The actual 260 beat that by 20 seats. Cook Oct 6 Senate 47 Democratic aligned, 46 Republican, 7 toss-ups. Winning every toss-up would have given a 54 seat Democratic caucus. The actual 56 beat that by 2 seats.
- 2026 polls: Silver Bulletin generic ballot Oct 28, Democrats ahead by 8.7 points. RealClearPolling Oct 30, ahead by 8.9. Trump job approval, RealClearPolitics Oct 26: 38.4 percent approve, 60.1 percent disapprove.

Corrections made during verification (caught before delivery, not glossed over):
- The first draft of the aggregations comments gave the wrong average close state count, 11.08. Corrected to the measured SQL value, 10.62.
- The first draft of the window functions comments gave the wrong running total of votes, 1,543,000,000, and named 2004 as the biggest turnout rise. Corrected to the measured values: running total 1,492,558,055, biggest rise 2020 at 6.10 points, second 2004 at 5.89 points.
- The first draft of the CTE comments gave Clinton vetoes per year as 4.625. Corrected to the rounded SQL value, 4.63, and the full per year ranking was added.
- A broken sentence left by an edit in the vetoes per year comment was repaired in full.

## What was not done

- The November 2026 results were added on Dec 21, 2026, once all races were called. Nothing was invented before that, and the stakes, forecasts, and polls tables still hold only the pre election record. District level 2026 House winners and state level 2026 Senate winners were not added, because no verified district file was in hand. The chamber totals, flips, popular vote tally, and turnout are in the text and in PROVENANCE.md, labeled unofficial or preliminary where they are not final.
- Published to GitHub Dec 4, 2026, with a Pages story site, and updated Dec 21, 2026. No LinkedIn post.
- No rows were invented. No data was re-downloaded. No language model was trained or used.
