"""Build elections.db from the verified US elections project CSVs.

Run from the project root:
    python3 scripts/load_database.py

Source files, copied from the published Python project:
    ~/workspace/us-elections-midterm-effect/data/processed/
    presidential_national.csv, presidential_state.csv,
    swing_states.csv, house_winners.csv, house_seats.csv,
    house_division.csv, senate_winners.csv, senate_division.csv,
    midterm_history.csv, vetoes.csv, executive_orders.csv,
    judicial_confirmations.csv, shutdowns.csv, stakes_2026.csv,
    forecasts_2026.csv, polls_2026.csv
    Copies live in data/processed/ inside this project, so the
    loader works without the Python project folder. If a local
    copy is missing, the loader copies it from the source folder.

Output:
    elections.db (gitignored, rebuild it any time with this script)

Tables built:
    presidential_national: 13 rows, one per presidential
        election, 1976 to 2024. Popular vote, Electoral College,
        wrong winner flag, eligible voter turnout.
    presidential_state: 663 rows, one per state and election,
        51 jurisdictions times 13 elections. State margins.
    swing_states: 13 rows, states decided by under 5 points
        in each presidential election.
    house_winners: 10,863 rows, one per House district and
        election, 1976 to 2024. Winner party per district.
    house_seats: 25 rows, House seats by party per election
        year, from the keithpotz mirror of the MIT House file.
        Cross check only, see the honest notes below.
    house_division: 26 rows, official party division per
        Congress, 95th to 120th. This is the source for the
        midterm House series.
    senate_winners: 841 rows, one per Senate race, 1976 to
        2024, including 17 special elections.
    senate_division: 26 rows, official party division per
        Congress, 95th to 120th. The 95th to 119th rows are
        from senate.gov. The 120th row is the Nov 3, 2026
        result, 54 Democrats, 44 Republicans, 2 independents.
    midterm_history: 13 rows, one per midterm, 1978 to 2026.
        House and Senate seat changes, trifecta before and
        after, midterm turnout where the source reports it.
    vetoes: 8 rows, one per president, Carter to Biden.
    executive_orders: 8 rows, one per president, Carter to
        Biden. Completed terms only.
    judicial_confirmations: 8 rows, one per president,
        Article III confirmations, Carter to Biden.
    shutdowns: 6 rows, major federal shutdowns, 1995 to 2025.
    stakes_2026: 3 rows, House, Senate, and governorships,
        what was up in November 2026, as of Nov 2, 2026,
        before the election. Kept as the pre election record.
    forecasts_2026: 6 rows, Cook and Sabato ratings as
        reported in October 2026. Pre election forecasts,
        kept untouched so they can be scored against the
        actual result.
    polls_2026: 6 rows, generic ballot and Trump job approval
        averages and polls, October 2026. Context, not
        predictions.

Honest notes, handled here and documented, not hidden:
    - The November 2026 results were added on Dec 21, 2026,
      after all races were called. The last House races,
      the Louisiana runoffs of Dec 12, 2026, were called by
      AP for Republicans. Final House: Democrats 260,
      Republicans 175. Final Senate: Democratic caucus 56,
      54 Democrats plus 2 independents, Republicans 44.
      Democrats flipped both chambers and the Republican
      trifecta was lost. Sources are in PROVENANCE.md.
      The stakes, forecasts, and polls tables stay as the
      pre election record, untouched. The House popular
      vote tally, Democrats 56.3 percent, Republicans 42.1
      percent, is an unofficial Cook tally. FEC certified
      national totals were not yet available on Dec 21,
      2026. Turnout, about 49.1 percent of eligible voters,
      is preliminary.
    - The House mirror misses 10 Texas districts in 1996
      and differs from the official division table by 0 to
      4 seats in most years, and by 4 seats in 2010. The
      midterm series uses the official division table, not
      the mirror. The mirror is kept as a cross check, and
      sql/03_joins.sql shows the gaps.
    - MIT national totals differ from published candidate
      totals by under 0.1 percent, from write in handling
      and certification vintages. The analysis uses MIT
      totals consistently.
    - The 2024 turnout figure, 64.30 percent, is a
      provisional University of Florida estimate dated
      March 2, 2026, and is labeled as provisional.
    - The 2020 turnout figure, 65.28 percent, is the
      Wikipedia table value. Other versions of the same
      series report 65.99 or 66.4 percent. This project
      uses one series consistently and does not mix
      vintages.
    - The Dec 2018 to Jan 2019 shutdown is charted as 35
      days, the commonly reported figure. CRS counts 34
      full days without budget authority.
    - Cook and Sabato ratings are paywalled at the source.
      All numbers here come from secondary reports of
      those ratings, attributed that way, with dates.
    - Trump second term figures are in progress: 2 vetoes
      so far, about 130 or more executive orders through
      May 2026, provisional, and 34 judicial confirmations
      as of late March 2026. They are noted in text and
      excluded from the completed term tables.
    - No language model was trained or used here.
"""

import os
import shutil
import sqlite3

import pandas as pd

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
DATA_DIR = os.path.join(ROOT, "data", "processed")
SOURCE_DIR = os.path.expanduser(
    "~/workspace/us-elections-midterm-effect/data/processed")
DB_PATH = os.path.join(ROOT, "elections.db")

FILES = {
    "presidential_national": "presidential_national.csv",
    "presidential_state": "presidential_state.csv",
    "swing_states": "swing_states.csv",
    "house_winners": "house_winners.csv",
    "house_seats": "house_seats.csv",
    "house_division": "house_division.csv",
    "senate_winners": "senate_winners.csv",
    "senate_division": "senate_division.csv",
    "midterm_history": "midterm_history.csv",
    "vetoes": "vetoes.csv",
    "executive_orders": "executive_orders.csv",
    "judicial_confirmations": "judicial_confirmations.csv",
    "shutdowns": "shutdowns.csv",
    "stakes_2026": "stakes_2026.csv",
    "forecasts_2026": "forecasts_2026.csv",
    "polls_2026": "polls_2026.csv",
}


def ensure_data():
    os.makedirs(DATA_DIR, exist_ok=True)
    for name, fname in FILES.items():
        local = os.path.join(DATA_DIR, fname)
        if not os.path.exists(local):
            src = os.path.join(SOURCE_DIR, fname)
            print("Copying", fname, "from the elections project folder")
            shutil.copyfile(src, local)


def main():
    ensure_data()
    if os.path.exists(DB_PATH):
        os.remove(DB_PATH)
    con = sqlite3.connect(DB_PATH)
    total = 0
    for table, fname in FILES.items():
        path = os.path.join(DATA_DIR, fname)
        df = pd.read_csv(path)
        df.to_sql(table, con, index=False)
        n = con.execute(f"SELECT COUNT(*) FROM {table}").fetchone()[0]
        total += n
        print(table, "=", n, "rows, columns:", list(df.columns))
    print("Total rows across all tables =", total)
    checks = {
        "wrong winners": "SELECT year FROM presidential_national WHERE wrong_winner = 1 ORDER BY year ASC",
        "midterms with House loss": "SELECT COUNT(*) FROM midterm_history WHERE house_change < 0",
        "avg House loss": "SELECT ROUND(AVG(house_change), 2) FROM midterm_history",
        "trifectas entered": "SELECT COUNT(*) FROM midterm_history WHERE unified_before = 1",
        "trifectas lost": "SELECT COUNT(*) FROM midterm_history WHERE unified_before = 1 AND unified_after = 0",
        "turnout 2020": "SELECT vep_turnout_pct FROM presidential_national WHERE year = 2020",
        "turnout 2024 provisional": "SELECT vep_turnout_pct FROM presidential_national WHERE year = 2024",
        "shutdown days total": "SELECT SUM(days) FROM shutdowns",
    }
    for name, sql in checks.items():
        print(name, "=", con.execute(sql).fetchall())
    con.close()
    print("Wrote", DB_PATH)


if __name__ == "__main__":
    main()
