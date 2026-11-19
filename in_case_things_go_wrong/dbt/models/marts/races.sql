-- One row per Grand Prix weekend in the season, cancelled ones included.
with sessions as (
    select * from {{ ref('stg_openf1__sessions') }}
),

race as (
    select * from sessions where session_name = 'Race'   -- the Grand Prix; sprints are session_name 'Sprint'
),

qualifying as (
    select * from sessions where session_name = 'Qualifying'
),

sprint as (
    select distinct meeting_key from sessions where session_name = 'Sprint'
),

loaded as (
    select
        r.meeting_key,
        count(*) > 0 as has_results
    from {{ ref('stg_openf1__session_result') }} as r
    group by 1
),

gridded as (
    select distinct meeting_key from {{ ref('stg_openf1__starting_grid') }}
),

joined as (
    select
        race.meeting_key as race_id,
        race.season,
        race.location,
        race.country_name,
        race.country_code,
        race.circuit_name,
        race.session_key as race_session_key,
        qualifying.session_key as qualifying_session_key,
        qualifying.starts_at as qualifying_starts_at,
        race.starts_at as race_starts_at,
        race.is_cancelled,
        sprint.meeting_key is not null as is_sprint_weekend,
        gridded.meeting_key is not null as has_grid,
        coalesce(loaded.has_results, false) as has_results
    from race
    left join qualifying on qualifying.meeting_key = race.meeting_key
    left join sprint on sprint.meeting_key = race.meeting_key
    left join gridded on gridded.meeting_key = race.meeting_key
    left join loaded on loaded.meeting_key = race.meeting_key
)

select
    race_id,
    season,
    -- Rounds count only races that are going ahead, in date order.
    case when not is_cancelled then
        row_number() over (partition by season, is_cancelled order by race_starts_at)
    end as round_number,
    location,
    country_name,
    country_code,
    circuit_name,
    race_starts_at,
    qualifying_starts_at,
    is_cancelled,
    is_sprint_weekend,
    has_grid,
    has_results,
    race_session_key,
    qualifying_session_key
from joined
