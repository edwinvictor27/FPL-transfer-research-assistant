with most_cleansheets as (
    select *, row_number() over(
        partition by team_id
        order by kickoff_time desc, fixture_id desc 
        ) as recent_fixture_number from  
    {{ref('int_team_recent_performance')}}
)
select 
    football_club_name, 
    fixture_id,
    kickoff_time,
    clean_sheets_last_3,
    clean_sheets_last_5,
    dense_rank() over( 
        order by clean_sheets_last_3 desc
    ) as cleansheet_team_rank
from 
    most_cleansheets mc
left join {{ref('stg_fpl_clubs')}} as fc
on mc.team_id = fc.team_id
where recent_fixture_number = 1