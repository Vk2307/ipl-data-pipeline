-- Every team name in the data must exist in the team_franchise_map seed.
-- If a new team name appears, this test fails and tells us which one.
select team_name
from {{ ref('dim_team') }}
where franchise_name is null