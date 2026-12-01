SELECT
    football_club_name, 
    clean_sheets_last_3,
    clean_sheets_last_5
FROM {{ ref('int_team_cleansheets_rank')}}
WHERE cleansheet_team_rank = 1