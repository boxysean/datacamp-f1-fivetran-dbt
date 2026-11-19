-- One row per driver who has taken part in a loaded Grand Prix session.
with appearances as (
    select
        d.*,
        s.starts_at
    from {{ ref('stg_openf1__drivers') }} as d
    join {{ ref('stg_openf1__sessions') }} as s using (session_key)
),

races as (
    select driver_id, count(*) as races_entered
    from {{ ref('results') }}
    group by 1
)

select
    a.driver_id,
    arg_max(a.driver_number, a.starts_at) as driver_number,
    arg_max(a.full_name, a.starts_at) as full_name,
    arg_max(a.first_name, a.starts_at) as first_name,
    arg_max(a.last_name, a.starts_at) as last_name,
    arg_max(a.name_acronym, a.starts_at) as name_acronym,
    arg_max(a.broadcast_name, a.starts_at) as broadcast_name,
    arg_max(a.headshot_url, a.starts_at) as headshot_url,
    arg_max(a.team_id, a.starts_at) as latest_team_id,
    count(distinct a.team_id) as teams_this_season,
    coalesce(any_value(races.races_entered), 0) as races_entered
from appearances as a
left join races using (driver_id)
group by a.driver_id
