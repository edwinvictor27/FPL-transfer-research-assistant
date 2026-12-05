select 
    web_name,
    avg_defcon_in_last_five_game as Avg_Defcon 
from 
    {{ref('int_player_defcon_leaderboard')}} 
where defcon_rank = 1