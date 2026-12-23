SELECT
    team_id,
    team_name,
    gameweek,
    kickoff_time,
    opponent_name,
    venue,
    fixture_difficulty,
    fixture_rank
FROM {{ ref('int_upcoming_team_fixtures') }}