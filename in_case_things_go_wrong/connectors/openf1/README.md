# OpenF1 connector (The Charger)

A Fivetran Connector SDK connector that loads what the fantasy category **The Charger** (most places gained from starting grid to finish) needs, for one Formula 1 season, from the free [OpenF1 API](https://openf1.org/docs/).

## Tables

| Table | Primary key | One row is |
|---|---|---|
| `sessions` | `session_key` | one session in the season (practice, qualifying, sprint, race) |
| `starting_grid` | `session_key`, `driver_number` | one driver's slot on a Grand Prix starting grid. `session_key` is the **qualifying** session; join to the race on `meeting_key` |
| `session_result` | `session_key`, `driver_number` | one driver's Grand Prix race result. `position` is null when the driver wasn't classified (`dnf`, `dns`, `dsq`) |
| `drivers` | `session_key`, `driver_number` | one driver in a qualifying or race session: name, acronym, team |

Places gained = `starting_grid.position - session_result.position`, matched on `meeting_key` and `driver_number`. The rule for drivers with no finishing position is up to the league.

Typing: `position` is an integer. If the source ever sends text (for example `"RT"`), `position` is null and `position_text` keeps the raw value. `gap_to_leader` is text (it mixes seconds and `"+1 LAP"`).

## How it syncs

- One call for the season's calendar, then per Grand Prix weekend: the grid and drivers once qualifying is over, and the result and drivers once the race is over. That's about 4 calls per weekend, paced 2.1 s apart.
- The API is only asked about sessions more than 45 minutes after their scheduled end, because live data needs a paid plan.
- A weekend is re-fetched on every sync until 3 days after the race, to pick up penalties, and then recorded in state as complete. A finished session with no data yet is retried next sync. If it's still missing a day after the session, it shows as a dashboard warning.
- 404 ("No results found") counts as no rows. 429 and 5xx responses, timeouts and connection errors are retried with backoff.

## Configuration

`configuration.json` holds two plain, non-secret settings. There are no credentials (historical OpenF1 data needs no auth).

| Key | Example | Meaning |
|---|---|---|
| `year` | `"2026"` | season to load (2023 onwards) |
| `meeting_keys` | `""` or `"1299,1300,1301"` | optional comma-separated race weekends; empty means every Grand Prix in the season |

`configuration.test.json` limits the sync to the last three 2026 Grands Prix (São Paulo 1299, Las Vegas 1300, Qatar 1301).

## Run it locally

From the repo root, using the project venv:

```bash
cd connectors/openf1
uv run --no-project --python ../../.venv/bin/python -- fivetran debug --configuration configuration.test.json
```

The output goes to `files/warehouse.db` (DuckDB). The tables are in the `tester` schema.
