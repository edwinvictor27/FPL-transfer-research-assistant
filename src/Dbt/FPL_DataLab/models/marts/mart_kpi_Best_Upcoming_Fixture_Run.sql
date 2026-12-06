select 
    football_club_name,
    avg_difficulty_next_5,
    easy_fixtures_next_5
from {{ref('int_team_fixture_difficulty_ranking')}}
where fixture_rank = 1