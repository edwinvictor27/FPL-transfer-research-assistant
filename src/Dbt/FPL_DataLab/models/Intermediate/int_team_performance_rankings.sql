
WITH team_metrics AS (

    SELECT
        team_id,
        team_short_name,
        team_code,
        football_club_name,

        total_goals_scored,
        home_goals_scored,
        away_goals_scored,

        total_goals_conceded,
        home_goals_conceded,
        away_goals_conceded,

        total_clean_sheets,
        home_clean_sheets,
        away_clean_sheets,

        clean_sheet_percentage,
        home_clean_sheet_percentage,
        away_clean_sheet_percentage,

        home_goals_scored_percentage,
        away_goals_scored_percentage,

        home_goals_conceded_percentage,
        away_goals_conceded_percentage,

        home_matches,
        away_matches,
        total_matches

    FROM {{ ref('int_team_home_away_performance') }}
),

ranked_metrics AS (

    SELECT
        *,

        -- Goals scored: higher is better
        RANK() OVER (ORDER BY total_goals_scored DESC)
            AS total_goals_scored_rank,

        RANK() OVER (ORDER BY home_goals_scored DESC)
            AS home_goals_scored_rank,

        RANK() OVER (ORDER BY away_goals_scored DESC)
            AS away_goals_scored_rank,

        -- Goals conceded: lower is better
        RANK() OVER (ORDER BY total_goals_conceded ASC)
            AS total_goals_conceded_rank,

        RANK() OVER (ORDER BY home_goals_conceded ASC)
            AS home_goals_conceded_rank,

        RANK() OVER (ORDER BY away_goals_conceded ASC)
            AS away_goals_conceded_rank,

        -- Clean sheets: higher is better
        RANK() OVER (ORDER BY total_clean_sheets DESC)
            AS total_clean_sheets_rank,

        RANK() OVER (ORDER BY home_clean_sheets DESC)
            AS home_clean_sheets_rank,

        RANK() OVER (ORDER BY away_clean_sheets DESC)
            AS away_clean_sheets_rank

    FROM team_metrics
)

SELECT *
FROM ranked_metrics
