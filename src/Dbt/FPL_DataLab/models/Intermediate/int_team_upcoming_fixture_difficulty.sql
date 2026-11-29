WITH team_fixtures AS (
    SELECT fixture_id, kickoff_time, home_team AS team_id,
           home_team_difficulty AS fixture_difficulty
    FROM {{ ref('stg_fixture_team_stats') }}

    UNION ALL

    SELECT fixture_id, kickoff_time, away_team AS team_id,
           away_team_difficulty AS fixture_difficulty
    FROM {{ ref('stg_fixture_team_stats') }}
),
ranked_fixtures AS (
    SELECT *,
           ROW_NUMBER() OVER (
               PARTITION BY team_id
               ORDER BY kickoff_time, fixture_id
           ) AS fixture_rank
    FROM team_fixtures
    WHERE kickoff_time >= CURRENT_TIMESTAMP
),
next_five AS (
    SELECT *
    FROM ranked_fixtures
    WHERE fixture_rank <= 5
)
SELECT
    team_id,
    COUNT(*) AS next_5_fixture_count,
    SUM(CASE WHEN fixture_difficulty <= 2 THEN 1 ELSE 0 END) AS easy_fixtures_next_5,
    SUM(CASE WHEN fixture_difficulty = 3 THEN 1 ELSE 0 END) AS medium_fixtures_next_5,
    SUM(CASE WHEN fixture_difficulty >= 4 THEN 1 ELSE 0 END) AS hard_fixtures_next_5,
    ROUND(AVG(fixture_difficulty), 2) AS avg_difficulty_next_5
FROM next_five
GROUP BY team_id
ORDER BY avg_difficulty_next_5 ASC;