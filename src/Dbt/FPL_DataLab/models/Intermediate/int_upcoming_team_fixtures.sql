WITH team_fixtures AS (
    SELECT
        home_team AS team_id,
        away_team AS opponent_id,
        kickoff_time,
        event AS gameweek,
        'Home' AS venue,
        home_team_difficulty AS fixture_difficulty
    FROM {{ref('stg_fixture_team_stats')}}
    WHERE TO_TIMESTAMP(kickoff_time) > CURRENT_TIMESTAMP()

    UNION ALL

    SELECT
        away_team AS team_id,
        home_team AS opponent_id,
        kickoff_time,
        event AS gameweek,
        'Away' AS venue,
        away_team_difficulty AS fixture_difficulty
    FROM {{ref('stg_fixture_team_stats')}}
    WHERE TO_TIMESTAMP(kickoff_time) > CURRENT_TIMESTAMP()
),

ranked_fixtures AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY team_id
            ORDER BY kickoff_time ASC
        ) AS fixture_rank
    FROM team_fixtures
)

SELECT
    c.team_id,
    c.football_club_name AS team_name,
    rf.gameweek,
    rf.kickoff_time,
    opponent.football_club_name AS opponent_name,
    rf.venue,
    rf.fixture_difficulty,
    rf.fixture_rank
FROM ranked_fixtures rf
LEFT JOIN {{ref('stg_fpl_clubs')}} c
    ON rf.team_id = c.team_id
LEFT JOIN {{ref('stg_fpl_clubs')}} opponent
    ON rf.opponent_id = opponent.team_id
WHERE rf.fixture_rank <= 5
ORDER BY
    c.team_id,
    rf.fixture_rank;