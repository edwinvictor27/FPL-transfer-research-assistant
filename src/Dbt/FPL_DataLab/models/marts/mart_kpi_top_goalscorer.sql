select
     *
FROM {{ref('int_player_goal_scorer_leaderboard_last_5')}}
where goal_scoring_rank = 1