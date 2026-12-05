with player_form_rank as (
select *, 
    dense_rank() over(
        order by form desc
    ) as player_form_rank
from {{ref('int_player_form_minutes_info')}}
order by form desc
)
select 
    t2.web_name,
    t1.form,
    t1.player_form_rank
from player_form_rank t1
left join {{ref('stg_fpl_player_data')}} t2
on t1.player_id = t2.id
where player_form_rank <= 10