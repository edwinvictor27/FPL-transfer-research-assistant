with defcon_leaderboard_last_five_game as (
select 
    gameweek,
    t1.player_id, 
    t2.web_name,
    avg_defcon_in_last_five_game,
    dense_rank() over(order by avg_defcon_in_last_five_game desc) as defcon_rank
from {{ref('int_player_form_metrics')}} t1
left join {{ref('stg_fpl_player_data')}} t2
on t1.player_id = t2.id
where gameweek in ( 
    SELECT 
        MIN(event) - 2 AS gameweek
    FROM 
        {{ref('stg_fixture_team_stats')}}
    WHERE kickoff_time > CURRENT_DATE)
)
select * 
from defcon_leaderboard_last_five_game 
where defcon_rank <= 10