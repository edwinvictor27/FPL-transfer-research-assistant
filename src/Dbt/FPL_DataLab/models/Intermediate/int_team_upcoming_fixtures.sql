WITH team_fixtures AS (
    SELECT
        hf.fixture_id,
        hf.kickoff_time,
        hf.home_team AS team_id,
        ft1.football_club_name AS club_name,
        hf.away_team AS opponent_team_id,
        ft2.football_club_name AS opponent_club_name,
        'H' AS venue
    FROM {{ ref('stg_fixture_team_stats') }} AS hf
    LEFT JOIN {{ ref('stg_fpl_clubs') }} AS ft1
        ON hf.home_team = ft1.team_id
    LEFT JOIN {{ ref('stg_fpl_clubs') }} AS ft2
        ON hf.away_team = ft2.team_id

    UNION ALL

    SELECT
        af.fixture_id,
        af.kickoff_time,
        af.away_team AS team_id,
        ft2.football_club_name AS club_name,
        af.home_team AS opponent_team_id,
        ft1.football_club_name AS opponent_club_name,
        'A' AS venue
    FROM {{ ref('stg_fixture_team_stats') }} AS af
    LEFT JOIN {{ ref('stg_fpl_clubs') }} AS ft1
        ON af.home_team = ft1.team_id
    LEFT JOIN {{ ref('stg_fpl_clubs') }} AS ft2
        ON af.away_team = ft2.team_id
),

upcoming_fixtures AS (
    SELECT *
    FROM team_fixtures
    WHERE kickoff_time >= CURRENT_TIMESTAMP
)

SELECT
    fixture_id,
    kickoff_time,
    team_id,
    club_name,
    opponent_team_id,
    opponent_club_name,
    venue,
    LEAD(opponent_team_id, 1) OVER (
        PARTITION BY team_id
        ORDER BY kickoff_time, fixture_id
    ) AS next_fixture,
    LEAD(opponent_club_name, 1) OVER (
        PARTITION BY team_id
        ORDER BY kickoff_time, fixture_id
    ) AS next_fixture_club,
    LEAD(opponent_team_id, 2) OVER (
        PARTITION BY team_id
        ORDER BY kickoff_time, fixture_id
    ) AS next_2_fixture,
    LEAD(opponent_club_name, 2) OVER (
        PARTITION BY team_id
        ORDER BY kickoff_time, fixture_id
    ) AS next_2_fixture_club,
    LEAD(opponent_team_id, 3) OVER (
        PARTITION BY team_id
        ORDER BY kickoff_time, fixture_id
    ) AS next_3_fixture,
    LEAD(opponent_club_name, 3) OVER (
        PARTITION BY team_id
        ORDER BY kickoff_time, fixture_id
    ) AS next_3_fixture_club,
    LEAD(opponent_team_id, 4) OVER (
        PARTITION BY team_id
        ORDER BY kickoff_time, fixture_id
    ) AS next_4_fixture,
    LEAD(opponent_club_name, 4) OVER (
        PARTITION BY team_id
        ORDER BY kickoff_time, fixture_id
    ) AS next_4_fixture_club,
    LEAD(opponent_team_id, 5) OVER (
        PARTITION BY team_id
        ORDER BY kickoff_time, fixture_id
    ) AS next_5_fixture,
    LEAD(opponent_club_name, 5) OVER (
        PARTITION BY team_id
        ORDER BY kickoff_time, fixture_id
    ) AS next_5_fixture_club
FROM upcoming_fixtures
ORDER BY team_id, kickoff_time, fixture_id