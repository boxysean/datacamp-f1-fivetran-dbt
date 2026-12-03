# Build Your First AI-Assisted Data Pipeline with Fivetran & dbt

The code-along from the DataCamp session [Build Your First AI-Assisted Data Pipeline with Fivetran & dbt](https://www.datacamp.com/webinars/build-your-first-ai-assisted-data-pipeline-with-fivetran-dbt). You build a data pipeline for an F1 fantasy league with a coding agent: get to know the [OpenF1](https://openf1.org) API, load it with a Fivetran Connector SDK connector, model it with dbt, then ask the dbt semantic layer who should win **The Charger** (most places gained from starting grid to finish).

Everything in Part 1 runs on your laptop, using DuckDB as the database. You don't need any accounts.

## What to install

Install the tools first, then the skills.

### Tools

| What | Why | How |
|---|---|---|
| A coding agent | Writes and runs the pipeline from the prompts on the slides | [Claude Code](https://docs.claude.com/en/docs/claude-code) (what this was tested on). Codex, Cursor and Antigravity should work too |
| Python 3.10 to 3.14 | Runs the Fivetran Connector SDK | [python.org](https://www.python.org/downloads/) or your package manager. Check with `python3 --version` |
| Git | Clones this repo | [git-scm.com](https://git-scm.com/downloads). Check with `git --version` |
| Node.js | Runs `npx` to install the dbt agent skills | [nodejs.org](https://nodejs.org/). Check with `npx --version` |
| Fivetran Connector SDK | Runs the connector on your laptop (`fivetran debug`) and deploys it (`fivetran deploy`) | In a virtual environment at the repo root, after you clone it: `python3 -m venv .venv`, then `source .venv/bin/activate`, then `pip install fivetran-connector-sdk==2.13.0`. Check with `fivetran version`. Pinned because 2.13.1 and later ship a connector tester that writes `files/warehouse.db` in DuckDB 2.x format, which dbt v2's built-in DuckDB (1.x) can't open. Step 2 sets this up if you skip it |
| dbt v2 | Builds the dbt project. DuckDB support is built in | macOS and Linux: `curl -fsSL https://public.cdn.getdbt.com/fs/install/install.sh \| sh -s -- --update`, then `exec $SHELL`. Check with `dbt --version` (2.x). Other options: [install dbt](https://docs.getdbt.com/docs/local/install-dbt?version=2) |

### Skills

Skills give the agent the know-how for each step. The slides say which one each step uses.

| Skill | Used in | How to get it |
|---|---|---|
| `explore-source` | Step 1: get to know the OpenF1 data | Already in this repo, in `.agents/skills/` (Codex, Cursor and Antigravity read it there). `.claude/skills` links to the same folder for Claude Code |
| Fivetran Connector SDK plugin | Step 2: build and test the connector (`/fivetran-connector-sdk:build-connector`) | In Claude Code: `/plugin marketplace add fivetran/connector_sdk_tools`, then `/plugin install fivetran-connector-sdk@fivetran-connector-sdk-ai`. This repo's `.claude/settings.json` turns it on. Other agents: see [fivetran/connector_sdk_tools](https://github.com/fivetran/connector_sdk_tools) |
| dbt agent skills | Step 3: model the data. Step 4: query the semantic layer | `npx skills add dbt-labs/dbt-agent-skills` (from [dbt-labs/dbt-agent-skills](https://github.com/dbt-labs/dbt-agent-skills)) |

## Run it

```sh
git clone https://github.com/boxysean/datacamp-f1-fivetran-dbt.git
cd datacamp-f1-fivetran-dbt
claude        # or open the folder in your coding agent
```

Open the slides at [boxysean.github.io/datacamp-f1-fivetran-dbt](https://boxysean.github.io/datacamp-f1-fivetran-dbt/), or open `slides/index.html` in a browser. Each step slide has a prompt: click it (or press C) to copy it, then paste it into your agent. Wait for each step to finish before starting the next.

## What's in here

- `slides/`: the deck. Arrow keys or space to move, N for speaker notes, F for full screen.
- `.agents/skills/`: the project's own skill (`explore-source`).
- `in_case_things_go_wrong/`: a known-good OpenF1 connector and dbt project. If a step goes sideways, point your agent at these and carry on.

The connector and the dbt project you build along the way go in `connectors/openf1/` and `dbt/`. They aren't committed here, so you start from a clean slate.
