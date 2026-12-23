SELECT
    t1.player_id,
    t1.team AS team_id,
    t2.team_short_name,
    t1.player_name,
    t1.goals_contribution_in_last_5_games,
    t1.goal_contribution_rank
FROM {{ ref('int_player_goal_contributions_ranking') }} t1
LEFT JOIN {{ ref('stg_fpl_clubs') }} t2
    ON t1.team = t2.team_id