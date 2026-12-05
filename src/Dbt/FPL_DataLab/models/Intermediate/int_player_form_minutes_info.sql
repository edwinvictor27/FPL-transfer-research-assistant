WITH gameweek_cte AS (
    SELECT MIN(event) - 1 AS gameweek
    FROM {{ref('stg_fixture_team_stats')}}
    WHERE kickoff_time > CURRENT_DATE
)

SELECT 
    t1.id as player_id,
    t1.team as team_id,
    g.gameweek,  
    t1.form,
    t1.minutes,
    t1.starts,
    round(t1.minutes * 100 / nullif(g.gameweek  * 90, 0), 2) as minutes_percentage, 
    round(t1.starts * 100 / nullif(g.gameweek, 0), 2) as starts_percentage
FROM {{ref('stg_fpl_player_data')}} t1
CROSS JOIN gameweek_cte g;