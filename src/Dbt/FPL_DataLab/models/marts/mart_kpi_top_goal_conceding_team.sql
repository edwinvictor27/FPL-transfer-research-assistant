select 
    club_name,
    goals_conceded_last_3,
    goals_conceded_last_5
from {{ref('int_most_goals_conceded_last_3_games')}}
where goals_conceded_last_3_rank = 1