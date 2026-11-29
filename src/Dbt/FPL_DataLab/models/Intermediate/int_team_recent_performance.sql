
WITH team_fixtures AS (
    SELECT
        fixture_id,
        kickoff_time,
        home_team AS team_id,
        home_team_score AS goals_scored,
        away_team_score AS goals_conceded,
        CASE WHEN away_team_score = 0 THEN 1 ELSE 0 END AS clean_sheet
    FROM {{ ref('stg_fixture_team_stats') }}
    WHERE finished = 1

    UNION ALL

    SELECT
        fixture_id,
        kickoff_time,
        away_team AS team_id,
        away_team_score AS goals_scored,
        home_team_score AS goals_conceded,
        CASE WHEN home_team_score = 0 THEN 1 ELSE 0 END AS clean_sheet
    FROM {{ ref('stg_fixture_team_stats') }}
    WHERE finished = 1
),

team_form AS (
    SELECT
        team_id,
        fixture_id,
        kickoff_time,
        goals_scored,
        goals_conceded,

        SUM(goals_scored) OVER (
            PARTITION BY team_id
            ORDER BY kickoff_time, fixture_id
            ROWS BETWEEN 3 PRECEDING AND 1 PRECEDING
        ) AS goals_scored_last_3,

        SUM(goals_conceded) OVER (
            PARTITION BY team_id
            ORDER BY kickoff_time, fixture_id
            ROWS BETWEEN 3 PRECEDING AND 1 PRECEDING
        ) AS goals_conceded_last_3,

        SUM(goals_scored) OVER (
            PARTITION BY team_id
            ORDER BY kickoff_time, fixture_id
            ROWS BETWEEN 5 PRECEDING AND 1 PRECEDING
        ) AS goals_scored_last_5,

        SUM(goals_conceded) OVER (
            PARTITION BY team_id
            ORDER BY kickoff_time, fixture_id
            ROWS BETWEEN 5 PRECEDING AND 1 PRECEDING
        ) AS goals_conceded_last_5,

        SUM(clean_sheet) OVER (
            PARTITION BY team_id
            ORDER BY kickoff_time, fixture_id
            ROWS BETWEEN 3 PRECEDING AND 1 PRECEDING
        ) AS clean_sheets_last_3,

        SUM(clean_sheet) OVER (
            PARTITION BY team_id
            ORDER BY kickoff_time, fixture_id
            ROWS BETWEEN 5 PRECEDING AND 1 PRECEDING
        ) AS clean_sheets_last_5

    FROM team_fixtures
)

SELECT
    *,
    ROUND(goals_scored_last_3 / 3.0, 2) AS avg_goals_scored_last_3,
    ROUND(goals_conceded_last_3 / 3.0, 2) AS avg_goals_conceded_last_3,
    ROUND(goals_scored_last_5 / 5.0, 2) AS avg_goals_scored_last_5,
    ROUND(goals_conceded_last_5 / 5.0, 2) AS avg_goals_conceded_last_5
FROM team_form
