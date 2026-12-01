-- Total runs across all player-seasons must equal total bat runs in fct_deliveries.
-- If they differ, the join or the grouping has lost or doubled some rows.
with stats as (
    select sum(runs) as runs from {{ ref('player_season_stats') }}
),

facts as (
    select sum(runs_off_bat) as runs from {{ ref('fct_deliveries') }}
)

select
    stats.runs as stats_runs,
    facts.runs as fact_runs
from stats, facts
where stats.runs <> facts.runs