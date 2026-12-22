"""Run the key queries and write their outputs to results/ as CSVs.

Run from the project root, after scripts/load_database.py:
    python3 scripts/export_results.py

The CSVs feed the charts in scripts/make_charts.py and let a reader
check every headline number without running SQL by hand. The November
2026 results are in midterm_history and the two division files. The
stakes, forecasts, and polls CSVs stay as the pre election record.
"""

import csv
import os
import sqlite3

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
DB_PATH = os.path.join(ROOT, "elections.db")
RESULTS = os.path.join(ROOT, "results")

QUERIES = {
    "popular_vote_by_year.csv": """
        SELECT year, dem_nominee, rep_nominee,
               ROUND(dem_share_pct, 2) AS dem_share_pct,
               ROUND(rep_share_pct, 2) AS rep_share_pct,
               ROUND(pop_margin_pp, 2) AS pop_margin_pp,
               pop_winner, dem_ev, rep_ev, ev_winner,
               wrong_winner, vep_turnout_pct
        FROM presidential_national ORDER BY year ASC
    """,
    "turnout_by_year.csv": """
        SELECT year, vep_turnout_pct
        FROM presidential_national
        WHERE vep_turnout_pct IS NOT NULL ORDER BY year ASC
    """,
    "swing_states_by_year.csv": """
        SELECT year, states_under_5pp
        FROM swing_states ORDER BY year ASC
    """,
    "midterm_history.csv": """
        SELECT midterm_year, president, president_party,
               house_before, house_after, house_change,
               senate_before, senate_after, senate_change,
               unified_before, unified_after, vep_turnout_pct
        FROM midterm_history ORDER BY midterm_year ASC
    """,
    "midterm_penalty_by_party.csv": """
        SELECT president_party, COUNT(*) AS midterms,
               ROUND(AVG(house_change), 2) AS avg_house_change,
               ROUND(AVG(senate_change), 2) AS avg_senate_change,
               SUM(house_change) AS total_house_change
        FROM midterm_history
        GROUP BY president_party ORDER BY avg_house_change ASC
    """,
    "house_division_by_congress.csv": """
        SELECT congress, years, dem, rep, other, vacant, majority
        FROM house_division ORDER BY congress ASC
    """,
    "senate_division_by_congress.csv": """
        SELECT congress, years, dem, rep, other, vacant, majority
        FROM senate_division ORDER BY congress ASC
    """,
    "vetoes_by_president.csv": """
        SELECT president, term_start, term_end, total_vetoes,
               regular_vetoes, pocket_vetoes, overrides
        FROM vetoes ORDER BY total_vetoes DESC
    """,
    "executive_orders_by_president.csv": """
        SELECT president, term_start, term_end, executive_orders
        FROM executive_orders ORDER BY executive_orders DESC
    """,
    "judges_by_president.csv": """
        SELECT president, term_start, term_end, supreme_court,
               circuit, district, total_article_iii
        FROM judicial_confirmations ORDER BY total_article_iii DESC
    """,
    "shutdowns_by_year.csv": """
        SELECT start, end, days, president, congress_control, cause
        FROM shutdowns ORDER BY start ASC
    """,
    "stakes_2026.csv": """
        SELECT chamber, seats_up, current_majority, rep_seats,
               dem_seats, other_seats, vacant_seats, notes
        FROM stakes_2026
    """,
    "forecasts_2026.csv": """
        SELECT forecaster, date, chamber, dem_category,
               rep_category, toss_ups, notes
        FROM forecasts_2026 ORDER BY date DESC
    """,
    "polls_2026.csv": """
        SELECT source, date, measure, dem_or_approve,
               rep_or_disapprove, lead, notes
        FROM polls_2026 ORDER BY date DESC
    """,
}


def main():
    os.makedirs(RESULTS, exist_ok=True)
    con = sqlite3.connect(DB_PATH)
    for fname, sql in QUERIES.items():
        cur = con.execute(sql)
        cols = [d[0] for d in cur.description]
        rows = cur.fetchall()
        path = os.path.join(RESULTS, fname)
        with open(path, "w", newline="", encoding="utf-8") as f:
            w = csv.writer(f)
            w.writerow(cols)
            w.writerows(rows)
        print(fname, len(rows), "rows")
    con.close()


if __name__ == "__main__":
    main()
