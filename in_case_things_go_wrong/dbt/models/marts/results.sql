-- One row per driver per Grand Prix race.
select
    races.race_id,
    races.round_number,
    d.driver_id,
    d.team_id,
    grids.grid_position,
    r.finish_position,
    -- The Charger: grid minus finish, only when the driver has both.
    case when r.is_classified and grids.grid_position is not null
        then grids.grid_position - r.finish_position
    end as places_gained,
    r.is_classified,
    r.did_not_finish,
    r.did_not_start,
    r.is_disqualified,
    r.laps_completed,
    r.points,
    r.race_time_seconds,
    r.gap_to_leader,
    r.race_session_key
from {{ ref('stg_openf1__session_result') }} as r
join {{ ref('races') }} as races on races.race_id = r.meeting_key
left join {{ ref('stg_openf1__drivers') }} as d
    on d.session_key = r.race_session_key
    and d.driver_number = r.driver_number
left join {{ ref('grids') }} as grids
    on grids.race_id = r.meeting_key
    and grids.driver_id = d.driver_id
