with players as (

    select striker     as player_name from {{ ref('stg_deliveries') }}
    union
    select non_striker as player_name from {{ ref('stg_deliveries') }}
    union
    select bowler      as player_name from {{ ref('stg_deliveries') }}

)

select
    {{ make_id('player_name') }} as player_id,
    player_name
from players
where player_name is not null