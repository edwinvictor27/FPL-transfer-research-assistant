WITH ranked_teams AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY team_id
            ORDER BY kickoff_time DESC, fixture_id DESC
        ) AS row_num
    FROM {{ ref('int_team_recent_performance') }}
)

SELECT
    team_id,
    goals_scored_last_3,
    goals_conceded_last_3,
    goals_scored_last_5,
    goals_conceded_last_5,
    avg_goals_scored_last_3,
    avg_goals_conceded_last_3,
    avg_goals_scored_last_5,
    avg_goals_conceded_last_5
FROM ranked_teams
WHERE row_num = 1