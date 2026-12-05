select 
    gameweek,
    web_name as player_name,
    goals_scored_in_last_5_games,
    dense_rank() over(
        order by goals_scored_in_last_5_games desc
    ) as goal_scoring_rank
from 
    {{ref('int_player_form_metrics')}} t1
left join {{ref('stg_fpl_player_data')}} t2
on t1.player_id = t2.id
where gameweek in (
    SELECT 
        MIN(event) - 2 AS gameweek
    FROM 
        {{ref('stg_fixture_team_stats')}}
    WHERE kickoff_time > CURRENT_DATE
) 