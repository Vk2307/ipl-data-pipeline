with source as(

    select * from {{source('raw','raw_deliveries')}}


),
renamed as (

    select
        -- ids आणि match माहिती
        concat_ws('-', match_id, innings, ball)  as delivery_id,
        match_id::bigint                         as match_id, --cast(match_id as bigint)
        season                                   as season,        -- text ठेव: '2009/10' असतात
        start_date::date                         as match_date,
        venue                                    as venue,

        -- ball ची ओळख
        innings::int                             as innings,
        ball                                     as ball_label,    -- text ठेव: 5.10 आणि 5.1 वेगळे
        split_part(ball, '.', 1)::int            as over_number,   -- 0 पासून सुरू
        split_part(ball, '.', 2)::int            as ball_in_over,

        -- संघ आणि खेळाडू
        batting_team,
        bowling_team,
        striker,
        non_striker,
        bowler,

        -- runs (रिकामं = 0)
        runs_off_bat::int                        as runs_off_bat,
        coalesce(extras::int, 0)                 as extras,
        coalesce(wides::int, 0)                  as wides,
        coalesce(noballs::int, 0)                as noballs,
        coalesce(byes::int, 0)                   as byes,
        coalesce(legbyes::int, 0)                as legbyes,
        coalesce(penalty::int, 0)                as penalty,
        runs_off_bat::int + coalesce(extras::int, 0) as total_runs,

        -- wicket
        wicket_type,
        player_dismissed,
        player_dismissed is not null             as is_wicket,

        -- audit columns
        _source_file,
        _loaded_at

    from source

)

select * from renamed