{{ config(
    materialized = 'incremental',
    unique_key = 'delivery_id',
    incremental_strategy = 'merge'
) }}

{# id column name -> source column it is built from #}
{% set id_columns = {
    'venue_id':        'venue',
    'batting_team_id': 'batting_team',
    'bowling_team_id': 'bowling_team',
    'striker_id':      'striker',
    'non_striker_id':  'non_striker',
    'bowler_id':       'bowler'
} %}

select
    delivery_id,
    match_id,
    match_date,
    season,
    innings,
    over_number,
    ball_in_over,
    ball_label,

    -- keys to dimensions
    {% for id_name, source_column in id_columns.items() %}
    {{ make_id(source_column) }} as {{ id_name }},
    {% endfor %}

    -- measures
    runs_off_bat,
    extras,
    wides,
    noballs,
    byes,
    legbyes,
    penalty,
    total_runs,

    -- wicket info
    is_wicket,
    wicket_type,
    {{ make_id('player_dismissed') }} as dismissed_player_id,

    _loaded_at
from {{ ref('stg_deliveries') }}

{% if is_incremental() %}
  where _loaded_at > (select max(_loaded_at) from {{ this }})
{% endif %}