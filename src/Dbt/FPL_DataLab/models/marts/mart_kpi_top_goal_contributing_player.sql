select 
    player_name,
    goals_contribution_in_last_5_games 
from 
    {{ref('int_player_goal_contributions_ranking')}}
where goal_contribution_rank = 1 