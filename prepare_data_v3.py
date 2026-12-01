import csv
import glob
import os

SRC = "ipl_raw"
OUT = "ipl_deliveries_clean.csv"

COLUMNS = [
    "match_id", "season", "start_date", "venue", "innings", "ball",
    "batting_team", "bowling_team", "striker", "non_striker", "bowler",
    "runs_off_bat", "extras", "wides", "noballs", "byes", "legbyes",
    "penalty", "wicket_type", "player_dismissed",
    "other_wicket_type", "other_player_dismissed",
]

# फक्त प्रत्येक match ची स्वतःची file: all_matches.csv आणि _info files वगळा
files = sorted(
    f for f in glob.glob(os.path.join(SRC, "*.csv"))
    if not f.endswith("_info.csv")
    and os.path.basename(f) != "all_matches.csv"
)
print("match files:", len(files))

written = 0
match_ids = set()
with open(OUT, "w", newline="", encoding="utf-8") as out:
    writer = csv.DictWriter(out, fieldnames=COLUMNS, extrasaction="ignore")
    writer.writeheader()
    for f in files:
        stem = os.path.basename(f).replace(".csv", "")
        with open(f, newline="", encoding="utf-8") as src:
            for row in csv.DictReader(src):
                # सुरक्षा तपासणी: file चं नाव आणि आतला match_id जुळला पाहिजे
                assert row["match_id"] == stem, f"mismatch in {f}"
                writer.writerow(row)
                written += 1
                match_ids.add(row["match_id"])

print("rows written:", written)
print("distinct matches:", len(match_ids))