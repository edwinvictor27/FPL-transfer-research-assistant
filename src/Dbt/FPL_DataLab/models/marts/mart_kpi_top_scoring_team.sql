SELECT
    team,
    team_id,
    goals_scored_last_3,
    goals_scored_last_5
FROM {{ ref('int_team_latest_form_ranking') }}
WHERE ranked = 1