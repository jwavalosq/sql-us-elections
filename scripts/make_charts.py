"""Build 8 charts from results/ CSVs, saving copies to charts/ and docs/charts/.

Run from the project root, after scripts/export_results.py:
    python3 scripts/make_charts.py

Only matplotlib is used. Titles are plain words, no em-dash anywhere.
Charts 04 and 05 now run 1978 to 2026 and include the actual
November 2026 result. The October 2026 forecasts stay in their
own table, labeled pre election.
"""

import csv
import os

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
RESULTS = os.path.join(ROOT, "results")
CHARTS = os.path.join(ROOT, "charts")
DOC_CHARTS = os.path.join(ROOT, "docs", "charts")


def read_csv(name):
    with open(os.path.join(RESULTS, name), newline="", encoding="utf-8") as f:
        return list(csv.DictReader(f))


def save(fig, name):
    fig.tight_layout()
    fig.savefig(os.path.join(CHARTS, name), dpi=150)
    fig.savefig(os.path.join(DOC_CHARTS, name), dpi=150)
    plt.close(fig)
    print(name)


def barh_chart(rows, label_key, value_key, title, xlabel, filename):
    rows = list(rows)
    fig, ax = plt.subplots(figsize=(10, 6))
    ax.barh([str(r[label_key]) for r in rows][::-1],
            [float(r[value_key]) for r in rows][::-1])
    ax.set_title(title)
    ax.set_xlabel(xlabel)
    ax.grid(axis="x", alpha=0.3)
    save(fig, filename)


def bar_chart(rows, label_key, value_key, title, ylabel, filename, rotate=45):
    fig, ax = plt.subplots(figsize=(10, 6))
    ax.bar([str(r[label_key]) for r in rows],
           [float(r[value_key]) for r in rows])
    ax.set_title(title)
    ax.set_ylabel(ylabel)
    ax.tick_params(axis="x", rotation=rotate)
    ax.grid(axis="y", alpha=0.3)
    save(fig, filename)


def line_chart(rows, label_key, value_key, title, ylabel, filename):
    vals = [(r[label_key], r[value_key]) for r in rows if r[value_key] not in ("", None)]
    fig, ax = plt.subplots(figsize=(12, 6))
    ax.plot([str(v[0]) for v in vals], [float(v[1]) for v in vals], marker="o", markersize=3)
    ax.set_title(title)
    ax.set_ylabel(ylabel)
    ax.tick_params(axis="x", rotation=45)
    ax.grid(alpha=0.3)
    save(fig, filename)


def main():
    os.makedirs(CHARTS, exist_ok=True)
    os.makedirs(DOC_CHARTS, exist_ok=True)

    popular = read_csv("popular_vote_by_year.csv")
    bar_chart(popular, "year", "pop_margin_pp",
              "Popular vote margin, 1976 to 2024 (points)",
              "Points", "01_popular_margin.png", rotate=45)

    turnout = read_csv("turnout_by_year.csv")
    line_chart(turnout, "year", "vep_turnout_pct",
               "Turnout of eligible voters, 1980 to 2024 (percent)",
               "Percent", "02_turnout.png")

    swing = read_csv("swing_states_by_year.csv")
    bar_chart(swing, "year", "states_under_5pp",
              "States decided by under 5 points, 1976 to 2024",
              "States", "03_swing_states.png", rotate=45)

    midterm = read_csv("midterm_history.csv")
    bar_chart(midterm, "midterm_year", "house_change",
              "House seat change for the president's party, 1978 to 2026",
              "Seats", "04_house_change.png", rotate=45)

    bar_chart(midterm, "midterm_year", "senate_change",
              "Senate seat change for the president's party, 1978 to 2026",
              "Seats", "05_senate_change.png", rotate=45)

    vetoes = read_csv("vetoes_by_president.csv")
    barh_chart(vetoes, "president", "total_vetoes",
               "Total vetoes by president, Carter to Biden",
               "Vetoes", "06_vetoes.png")

    orders = read_csv("executive_orders_by_president.csv")
    barh_chart(orders, "president", "executive_orders",
               "Executive orders by president, Carter to Biden",
               "Executive orders", "07_executive_orders.png")

    shutdowns = read_csv("shutdowns_by_year.csv")
    bar_chart(shutdowns, "start", "days",
              "Major federal shutdowns, 1995 to 2025 (days)",
              "Days", "08_shutdowns.png", rotate=45)


if __name__ == "__main__":
    main()
