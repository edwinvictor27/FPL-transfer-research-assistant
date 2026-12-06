select 
    t2.football_club_name,
    avg_difficulty_next_5,
    easy_fixtures_next_5,
    dense_rank() over(
        order by 
            avg_difficulty_next_5 asc,
            easy_fixtures_next_5 desc
    ) as fixture_rank
from 
{{ref('int_team_upcoming_fixture_difficulty')}} t1
left join {{ref('stg_fpl_clubs')}} t2
on t1.team_id = t2.team_id