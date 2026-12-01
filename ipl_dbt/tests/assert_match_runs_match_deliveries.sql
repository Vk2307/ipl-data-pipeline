-- The sum of runs in fct_matches must equal the sum of runs in fct_deliveries.
-- If they differ, the aggregation has lost or doubled some rows.
with match_runs as (
    select sum(total_runs) as runs from {{ ref('fct_matches') }}
),

delivery_runs as (
    select sum(total_runs) as runs from {{ ref('fct_deliveries') }}
)

select
    match_runs.runs    as match_runs,
    delivery_runs.runs as delivery_runs
from match_runs, delivery_runs
where match_runs.runs <> delivery_runs.runs