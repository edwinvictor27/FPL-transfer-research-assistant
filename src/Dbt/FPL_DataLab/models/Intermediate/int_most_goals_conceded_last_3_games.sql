select 
    trps.team_id,
    fc.football_club_name as club_name, 
    goals_conceded_last_3,
    goals_conceded_last_5,
    dense_rank() over(order by goals_conceded_last_3 desc) as goals_conceded_last_3_rank
from 
{{ref('int_team_recent_performance_summary')}} as trps
left join {{ref('stg_fpl_clubs')}} as fc
on trps.team_id = fc.team_id