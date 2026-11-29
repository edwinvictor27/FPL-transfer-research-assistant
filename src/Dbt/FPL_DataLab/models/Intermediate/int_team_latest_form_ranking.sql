WITH most_recent_fixture AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY team_id
            ORDER BY kickoff_time DESC, fixture_id DESC
        ) AS recent_fixture_number
    FROM {{ ref('int_team_recent_performance') }}
)

SELECT
    fc.football_club_name AS team,
    mrf.team_id,
    mrf.goals_scored_last_3,
    mrf.goals_scored_last_5,
    DENSE_RANK() OVER (
        ORDER BY mrf.goals_scored_last_3 DESC
    ) AS ranked
FROM most_recent_fixture mrf
LEFT JOIN {{ ref('stg_fpl_clubs') }} fc
    ON mrf.team_id = fc.team_id
WHERE mrf.recent_fixture_number = 1