with teams as (

    select batting_team as team_name from {{ ref('stg_deliveries') }}
    union
    select bowling_team as team_name from {{ ref('stg_deliveries') }}

),

franchise_map as (

    select team_name, franchise_name, short_name
    from {{ ref('team_franchise_map') }}

)

select
    {{ make_id('t.team_name') }} as team_id,
    t.team_name,
    m.franchise_name,
    m.short_name
from teams t
left join franchise_map m
    on m.team_name = t.team_name