with goal_contribution as (
select 
    gameweek,
    player_id,
    team,
    web_name as player_name,
    goals_scored_in_last_5_games + assists_in_last_5_games as goals_contribution_in_last_5_games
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
)
select *, rank() over(
    order by goals_contribution_in_last_5_games desc
) as goal_contribution_rank
from goal_contribution