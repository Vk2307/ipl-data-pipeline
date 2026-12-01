with deliveries as (

    select * from {{ ref('fct_deliveries') }}

),

batting as (

    select
        striker_id                                          as player_id,
        season,
        count(distinct match_id)                            as matches_batted,
        sum(runs_off_bat)                                   as runs,
        sum(case when wides = 0 then 1 else 0 end)          as balls_faced,
        sum(case when runs_off_bat = 4 then 1 else 0 end)   as fours,
        sum(case when runs_off_bat = 6 then 1 else 0 end)   as sixes
    from deliveries
    group by striker_id, season

),

bowling as (

    select
        bowler_id                                           as player_id,
        season,
        count(distinct match_id)                            as matches_bowled,
        -- legal balls only: wides and no-balls are not counted
        sum(case when wides = 0 and noballs = 0 then 1 else 0 end)  as legal_balls_bowled,
        -- runs charged to the bowler: bat runs + wides + no-balls (not byes or leg-byes)
        sum(runs_off_bat + wides + noballs)                 as runs_conceded,
        -- wickets credited to the bowler (not run outs or retirements)
        sum(case
                when is_wicket
                 and wicket_type in ('caught', 'bowled', 'lbw', 'stumped',
                                     'caught and bowled', 'hit wicket')
                then 1 else 0
            end)                                            as wickets
    from deliveries
    group by bowler_id, season

),

combined as (

    select
        coalesce(b.player_id, w.player_id)   as player_id,
        coalesce(b.season,    w.season)      as season,
        coalesce(b.matches_batted, 0)        as matches_batted,
        coalesce(b.runs, 0)                  as runs,
        coalesce(b.balls_faced, 0)           as balls_faced,
        coalesce(b.fours, 0)                 as fours,
        coalesce(b.sixes, 0)                 as sixes,
        coalesce(w.matches_bowled, 0)        as matches_bowled,
        coalesce(w.legal_balls_bowled, 0)    as legal_balls_bowled,
        coalesce(w.runs_conceded, 0)         as runs_conceded,
        coalesce(w.wickets, 0)               as wickets
    from batting b
    full outer join bowling w
        on  b.player_id = w.player_id
        and b.season    = w.season

)

select
    md5(c.player_id || '-' || c.season)                         as player_season_id,
    c.player_id,
    p.player_name,
    c.season,
    c.matches_batted,
    c.runs,
    c.balls_faced,
    c.fours,
    c.sixes,
    round(100.0 * c.runs / nullif(c.balls_faced, 0), 2)         as strike_rate,
    c.matches_bowled,
    c.legal_balls_bowled,
    c.runs_conceded,
    c.wickets,
    round(6.0 * c.runs_conceded / nullif(c.legal_balls_bowled, 0), 2) as economy_rate
from combined c
join {{ ref('dim_player') }} p
    on p.player_id = c.player_id