-- One row per fantasy category, driver and round: the running value after that round and the
-- driver's rank in the category. Only rounds with results loaded appear.
-- Categories built so far: The Charger.
with rounds as (
    select race_id, round_number
    from {{ ref('races') }}
    where has_results and round_number is not null
),

charger_by_round as (
    -- Places gained per driver per round. Drivers with no classified finish (or no grid slot)
    -- score nothing that round.
    select
        round_number,
        driver_id,
        cast(sum(places_gained) as integer) as round_value,
        cast(count(places_gained) as integer) as races_counted
    from {{ ref('results') }}
    group by 1, 2
),

first_round as (
    select driver_id, min(round_number) as first_round_number
    from {{ ref('results') }}
    group by 1
),

-- A row for every driver in every round from their first race on, so their running total
-- carries through rounds they missed.
spine as (
    select
        rounds.race_id,
        rounds.round_number,
        first_round.driver_id
    from rounds
    join first_round on rounds.round_number >= first_round.first_round_number
),

charger as (
    select
        'The Charger' as category,
        spine.round_number,
        spine.race_id,
        spine.driver_id,
        charger_by_round.round_value,
        cast(sum(coalesce(charger_by_round.round_value, 0)) over (
            partition by spine.driver_id order by spine.round_number
        ) as integer) as value,
        cast(sum(coalesce(charger_by_round.races_counted, 0)) over (
            partition by spine.driver_id order by spine.round_number
        ) as integer) as races_counted
    from spine
    left join charger_by_round
        on charger_by_round.round_number = spine.round_number
        and charger_by_round.driver_id = spine.driver_id
),

ranked as (
    select
        *,
        -- Ties share a rank (1, 2, 2, 4).
        rank() over (partition by category, round_number order by value desc) as rank
    from charger
)

select
    category,
    round_number,
    race_id,
    driver_id,
    round_value,
    value,
    races_counted,
    rank,
    lag(rank) over (partition by category, driver_id order by round_number) as previous_rank
from ranked
