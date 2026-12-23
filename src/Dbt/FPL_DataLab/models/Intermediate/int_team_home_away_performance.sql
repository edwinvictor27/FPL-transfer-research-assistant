
WITH team_stats AS (

    -- Home team statistics
    SELECT
        home_team AS team_id,
        home_team_score AS home_goals_scored,
        away_team_score AS home_goals_conceded,
        0 AS away_goals_scored,
        0 AS away_goals_conceded,

        CASE
            WHEN away_team_score = 0 THEN 1
            ELSE 0
        END AS home_clean_sheets,

        0 AS away_clean_sheets,
        1 AS home_matches,
        0 AS away_matches

    FROM {{ ref('stg_fixture_team_stats') }}
    WHERE finished = 1

    UNION ALL

    -- Away team statistics
    SELECT
        away_team AS team_id,
        0 AS home_goals_scored,
        0 AS home_goals_conceded,
        away_team_score AS away_goals_scored,
        home_team_score AS away_goals_conceded,

        0 AS home_clean_sheets,

        CASE
            WHEN home_team_score = 0 THEN 1
            ELSE 0
        END AS away_clean_sheets,

        0 AS home_matches,
        1 AS away_matches

    FROM {{ ref('stg_fixture_team_stats') }}
    WHERE finished = 1
),

team_totals AS (
    SELECT
        team_id,

        -- Goals scored
        SUM(home_goals_scored) + SUM(away_goals_scored)
            AS total_goals_scored,
        SUM(home_goals_scored) AS home_goals_scored,
        SUM(away_goals_scored) AS away_goals_scored,

        -- Goals conceded
        SUM(home_goals_conceded) + SUM(away_goals_conceded)
            AS total_goals_conceded,
        SUM(home_goals_conceded) AS home_goals_conceded,
        SUM(away_goals_conceded) AS away_goals_conceded,

        -- Clean sheets
        SUM(home_clean_sheets) + SUM(away_clean_sheets)
            AS total_clean_sheets,
        SUM(home_clean_sheets) AS home_clean_sheets,
        SUM(away_clean_sheets) AS away_clean_sheets,

        -- Matches played
        SUM(home_matches) AS home_matches,
        SUM(away_matches) AS away_matches

    FROM team_stats
    GROUP BY team_id
)

SELECT
    c.team_id,
    c.team_short_name,
    c.team_code,
    c.football_club_name,

    -- Goals scored
    t.total_goals_scored,
    t.home_goals_scored,
    t.away_goals_scored,

    ROUND(
        100.0 * t.home_goals_scored /
        NULLIF(t.total_goals_scored, 0), 2
    ) AS home_goals_scored_percentage,

    ROUND(
        100.0 * t.away_goals_scored /
        NULLIF(t.total_goals_scored, 0), 2
    ) AS away_goals_scored_percentage,

    -- Goals conceded
    t.total_goals_conceded,
    t.home_goals_conceded,
    t.away_goals_conceded,

    ROUND(
        100.0 * t.home_goals_conceded /
        NULLIF(t.total_goals_conceded, 0), 2
    ) AS home_goals_conceded_percentage,

    ROUND(
        100.0 * t.away_goals_conceded /
        NULLIF(t.total_goals_conceded, 0), 2
    ) AS away_goals_conceded_percentage,

    -- Clean sheets
    t.total_clean_sheets,
    t.home_clean_sheets,
    t.away_clean_sheets,

    ROUND(
        100.0 * t.total_clean_sheets /
        NULLIF(t.home_matches + t.away_matches, 0), 2
    ) AS clean_sheet_percentage,

    ROUND(
        100.0 * t.home_clean_sheets /
        NULLIF(t.home_matches, 0), 2
    ) AS home_clean_sheet_percentage,

    ROUND(
        100.0 * t.away_clean_sheets /
        NULLIF(t.away_matches, 0), 2
    ) AS away_clean_sheet_percentage,

    -- Matches played
    t.home_matches,
    t.away_matches,
    t.home_matches + t.away_matches AS total_matches

FROM team_totals t

LEFT JOIN {{ ref('stg_fpl_clubs') }} c
    ON t.team_id = c.team_id
