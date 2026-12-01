# IPL Data Pipeline

An ELT pipeline that turns raw IPL ball-by-ball data into tested, documented tables
ready for analytics. Built with **Snowflake**, **dbt** and **AWS S3**. Airflow
orchestration and an AI summary step are planned (see Roadmap).

## What it does

Takes about 296,000 deliveries from 1,243 IPL matches (2008 to 2026), loads them
unchanged into Snowflake, and models them into dimension and fact tables that can
answer questions such as:

- Who scored the most runs in a season?
- Which bowlers took the most wickets in a season?
- What is the average first-innings score at each venue?

## Architecture

```
Cricsheet CSV files
      |  prepare_data_v3.py (combine match files into one CSV)
      v
AWS S3 (raw/)
      |  Snowflake stage + COPY INTO
      v
RAW      raw_deliveries          all columns as text, nothing changed
      |  dbt
      v
STAGING  stg_deliveries          typed and cleaned (view)
      |  dbt
      v
MARTS    dim_team, dim_venue, dim_player
         fct_deliveries (incremental, merge)
         fct_matches
         player_season_stats
```

## Tech stack

| Tool | Used for |
|---|---|
| Snowflake | Data warehouse (raw, staging, marts schemas, role-based access) |
| AWS S3 | File storage, read through an IAM user with read-only access |
| dbt Core | Transformations, tests, documentation, lineage |
| Python | Downloading and combining the source CSV files |
| Git / GitHub | Version control |

## dbt features used

- **Sources, staging and marts** with `source()` and `ref()`
- **Materializations:** view (staging), table (marts), incremental with `merge` (`fct_deliveries`)
- **45 tests:** `not_null`, `unique`, `accepted_values`, `relationships`, `dbt_utils`,
  plus singular tests that reconcile totals between tables
- **Macros and Jinja:** a `make_id` macro for hashed keys, a `for` loop to build the key columns,
  and a custom `generate_schema_name`
- **Seeds:** a team-to-franchise mapping (for example Delhi Daredevils to Delhi Capitals)
- **Snapshots:** SCD Type 2 history on the seed
- **Source freshness** on the raw table
- **Packages:** `dbt_utils`

## A bug I found and fixed

My first load had every row twice. The Cricsheet zip contains one file per match
and also `all_matches.csv`, and my script read both. I noticed because one innings
summed to 572 runs (the IPL record is about 287). I traced it with row counts per
file, fixed the script, reloaded the table, and then added tests (a unique key and an
innings-runs check) so the same mistake would be caught automatically.

## How to run

Requirements: Python 3.10+, a Snowflake account, an S3 bucket, dbt-snowflake.

1. Create the Snowflake warehouse, database, schemas (`raw`, `staging`, `marts`) and role.
2. Run `python prepare_data_v3.py` to download and combine the data, and upload the CSV to S3.
3. In Snowflake, create the stage and file format, then load with `COPY INTO raw_deliveries`.
4. Set up your own `profiles.yml` (it is not in this repository) and set `SNOWFLAKE_PASSWORD`.
5. From `ipl_dbt/`:

```
dbt deps
dbt build
dbt source freshness
dbt docs generate
dbt docs serve
```

## Known limitations

- The source file has no unique player id, so players are identified by name
  (initials plus surname). Two different players with the same short name would be merged.
- `is_wicket` in staging also counts retirements. The bowler wicket count in
  `player_season_stats` excludes them.
- Staging does not yet remove duplicate deliveries if a corrected match is loaded again.
- Fours and sixes are counted from `runs_off_bat = 4 or 6`, which can include four runs run
  between the wickets.

## Roadmap

- Airflow in Docker to schedule the whole pipeline
- Staging de-duplication for corrected matches
- Dev and prod environments, and CI that runs `dbt build` on pull requests
- An AI step that writes match summaries from the mart tables

## Data source

Ball-by-ball data from [Cricsheet](https://cricsheet.org). Please check their
site for the current licence and credit them if you reuse the data.