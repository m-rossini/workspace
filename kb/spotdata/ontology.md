# SpotData ontology

This ontology describes the personal Spotify statistics app covered by the
[SpotData knowledge base](README.md).

## What a play is

| Concept | Relationships |
|---|---|
| Play | One listened track or episode: a timestamp, the track/episode name, artist, album, Spotify URI, platform, country, how long was played (`ms_played`), and skip / offline / incognito flags. |
| Track identity | A Spotify track URI (`spotify:track:...`) when available, otherwise `track|artist`. Identity is what deduplication keys on. |
| Source | Every play is tagged `export` (imported from a Spotify data export) or `recent` (polled from the Web API). |
| Minute precision | A play's dedupe key is `YYYY-MM-DD HH:MM` plus track identity — the same track cannot play twice in the same minute, so re-imports and re-polls are idempotent. |

## Where plays come from

| Concept | Relationships |
|---|---|
| Export | Spotify's Extended streaming history ZIP (or legacy `StreamingHistory*.json`) imported through the browser. Exact duplicates are dropped, so importing twice is safe. |
| Recent | The last 50 plays from `/me/player/recently-played`, polled by the updater every `SYNC_MINUTES` and by the **Sync recent** button. It cannot backfill: plays older than the last 50 that it misses are lost. |
| Enrich | `/me/top/*` and `/tracks/{id}` calls fill `track_meta` and `artist_meta` (release year, popularity, duration) so release-year and taste stats cover the whole history. |

## Where state lives

| Concept | Relationships |
|---|---|
| Database | One SQLite file (`SPOTDATA_DB`, default `spotdata.db`) in WAL mode, shared by the web app and the updater. Holds `plays`, `track_meta`, `artist_meta` and OAuth `tokens`. |
| Tokens | One OAuth token row (access, refresh, expiry, scope), refreshed automatically when expired. |
| Web app | Flask UI: KPIs, stat cards, From/To date filters, drag-and-drop ZIP import, Sync recent and Enrich metadata, draggable cards, song detail. |
| Updater | `sync.py`: standalone background poller that inserts new recent plays into the same database, idempotently. |

## How stats are built

| Concept | Relationships |
|---|---|
| Stat | A SQL query in `stats.py` over the `plays` table, optionally filtered to a From/To window through a temp table shadowing `plays`. |
| KPI | A headline number (plays, listening time, unique tracks, artists, albums, active days, skip rate, countries, platforms, longest streak, …). |
| Card | One stat rendered on the dashboard: bars, line, heatmap, tracks or facts. Cards are draggable and remembered for the session. |

For example, an imported ZIP adds plays tagged `export`; the updater later adds plays tagged `recent`; both share the minute-precision dedupe key, so the same play never counts twice. The **Enrich metadata** step then attaches release years so the "release years" taste stat can draw on the full history rather than only the top-50 snapshots Spotify returns.
