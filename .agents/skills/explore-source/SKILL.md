---
name: explore-source
description: Get to know an unfamiliar data source before loading it. Use when someone names an API, website or dataset and wants to use it, asks what's in a source or how to get at it, or before building a connector for a source the project hasn't described yet.
---

# Get to know the source

Every later step (what to load, how to model it, what to tell an agent) builds on what you write down, so get it right, but stay narrow: look only at what the questions need. Aim to finish in about two minutes and **12 real API calls or fewer**. Don't load anything into the warehouse yet.

## 0. Start from the questions

Ask what questions the data should answer, unless the person already said. Two or three examples are enough. They set the scope, and the scope comes first: decide it before you sample anything.

## 1. What it describes

Skim the source's docs (the overview and the endpoint list, not every page): who publishes it, what real-world things it records, what period it covers, how fresh it is, and its terms of use. Say it back in two sentences a non-engineer would follow.

## 2. What's in it, for these questions

From the docs alone (no calls), list every resource or endpoint by name with one line on what it holds. Then pick the few the questions in step 0 need, plus the parents needed to reach them. Sample **only those**: for each, give what one record means (its grain), its key, its parent, and how many rows one parent unit produces, measured by sampling one unit, not taken from the docs. Don't sample the others, and don't sample bulky endpoints (telemetry, positions, laps and the like) unless the questions need them.

## 3. How to get at it

Base URL, auth, formats, filtering syntax, pagination, rate limits (documented and observed), and what an empty or not-yet-available result looks like. Make a handful of real calls, paced politely (about 2 seconds apart for a public API). Prefer one bulk call over many small ones where the filters allow it (for example a whole season in one call). Cache every response on disk so you never fetch the same thing twice, and keep the cache and throwaway scripts out of the project folder.

## 4. Test the assumptions a model would make

Check these against real data, not the docs, but only for the in-scope endpoints. Answer them from the responses you already cached where you can, rather than making new calls:

- **Attachment:** does each child resource attach to the parent you'd expect? Count child records by parent type.
- **Identity:** is each identifier stable across parents and over time? Look for one that maps to two different things.
- **Readiness:** what's missing for units that are in the future, live, or only just finished?
- **Additivity:** can a measure that appears under several event types be summed, or must the types be kept apart?
- **Types:** fields that look numeric but sometimes hold text.

## 5. Pick the scope

Confirm the set from step 2 is the smallest that answers the questions. Name what you're leaving out in one line (the unsampled endpoints), not one bullet each.

## 6. Write it down

Replace the "What we know about the source" section of `AGENTS.md` with short bullets: what the source is, how to access it, the resources in scope (and what's left out), and each finding from step 4 with its evidence (one number or example each). Keep it to facts a later step needs.

## 7. Report back

Always reply in this shape, written for someone who has never seen the source. Describe the data; don't answer the questions from step 0 or show analysis results. Say up front how many real calls the report rests on and which slice you sampled.

1. **What it is.** One short paragraph: who publishes it, what it records, what period it covers, how you get at it (auth, formats), the usage terms, rate limits and freshness.
2. **How it's organised.** A small tree in a code block showing the hierarchy of resources and the key that links each level, with one real example name per level. Then one or two sentences on how many top-level units there are and how a detail resource is fetched (which filter).
3. **The endpoints we need.** One table covering only the in-scope resources: name, rows measured for one sampled unit, and what one row is in plain words. Then one line listing the endpoints left out.
4. **What a record looks like.** Three or four real records, trimmed to the telling fields, as JSON code blocks with a one-line caption each. Choose records that show the main grains, and one that changes shape by context, if any does.
5. **Things to watch for.** Last and short: up to six one-line bullets from step 4, each with its evidence. Say which checks you haven't run yet.

End with one line on what's left of this skill's steps, and offer to show more raw rows from the cache.
