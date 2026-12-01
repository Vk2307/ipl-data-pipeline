with deliveries as (

    select * from {{ ref('fct_deliveries') }}

),

match_level as (

    select
        match_id,
        min(match_date)    as match_date,
        min(season)        as season,
        min(venue_id)      as venue_id,

        -- team that batted first and second (innings 1 and 2 only)
        min(case when innings = 1 then batting_team_id end)  as first_innings_team_id,
        min(case when innings = 2 then batting_team_id end)  as second_innings_team_id,

        -- runs in each innings
        sum(case when innings = 1 then total_runs else 0 end)  as first_innings_runs,
        sum(case when innings = 2 then total_runs else 0 end)  as second_innings_runs,

        -- whole match, including super overs
        sum(total_runs)                                        as total_runs,
        count(*)                                               as total_deliveries,

        -- wickets, excluding retirements
        sum(case
                when is_wicket
                 and coalesce(wicket_type, '') not in ('retired hurt', 'retired out')
                then 1 else 0
            end)                                               as total_wickets,

        max(innings) > 2                                       as had_super_over

    from deliveries
    group by match_id

)

select * from match_level