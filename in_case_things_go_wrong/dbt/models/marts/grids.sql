-- One row per driver per Grand Prix starting grid.
select
    races.race_id,
    races.round_number,
    d.driver_id,
    d.team_id,
    g.grid_position,
    g.qualifying_lap_seconds,
    g.qualifying_session_key
from {{ ref('stg_openf1__starting_grid') }} as g
join {{ ref('races') }} as races on races.race_id = g.meeting_key
left join {{ ref('stg_openf1__drivers') }} as d
    on d.session_key = g.qualifying_session_key
    and d.driver_number = g.driver_number
