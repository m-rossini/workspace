# SpotData knowledge base

[SpotData](https://github.com/m-rossini/spotdata) is your own Spotify listening
statistics. Connect once through Spotify OAuth, then look at your whole
listening life: top tracks, artists and albums, hours per month, when you
listen, skips, streaks, discoveries, genres, decades and more.

The [SpotData ontology](ontology.md) explains how plays, tracks, sources, tokens
and stats relate to one another.

## Objectives

- **Own your listening history.** Spotify's Web API only exposes the last 50
  plays and top-50 snapshots, so SpotData imports Spotify's Extended streaming
  history for real lifetime numbers. Nothing leaves your machine.
- **Keep history growing without the browser.** A standalone updater polls the
  last 50 plays on a schedule and stores anything new, sharing one SQLite
  database with the web app.
- **Make stats easy to add.** Every stat is a SQL query in `stats.py`; adding a
  `bars(...)`, `line` or `facts` section to `build()` renders it in the UI
  automatically.

## High-level design

SpotData has two data sources that feed the same plays table.

1. **Live (OAuth).** After connecting a Spotify app, the web app and the updater
   can fetch `/me/player/recently-played` (last 50 plays) and `/me/top/*`.
   The updater cannot backfill: plays older than the last 50 that it misses are
   lost, so the Extended streaming history import is the source of truth for
   deep history.
2. **Import (Extended streaming history).** Download your data from
   `spotify.com/account/privacy`, tick Extended streaming history, and import
   the ZIP. Exact duplicate rows are dropped on re-import, so importing twice
   is safe. The legacy `StreamingHistory*.json` format is also supported.

Both sources write to a single SQLite database in WAL mode with a busy timeout,
so the Flask web app and the standalone updater can read and write it at the
same time. The database path comes from `SPOTDATA_DB` (default `spotdata.db`;
the Makefile defaults to `../data/spotify/marcos/spotdata.db`).

## High-level architecture

| Question | Responsibility |
|---|---|
| What have I played? | **The plays table**: one row per play, with timestamp, track, artist, album, URI, platform, country, skip/offline/incognito flags and source (`export` or `recent`). A minute-precision unique index (`plays_once`) deduplicates by timestamp plus track identity. |
| Where can I see it? | **The web app** (Flask): KPIs, stat cards, date-range filters, drag-and-drop ZIP import, Sync recent and Enrich metadata buttons, draggable cards and a song detail view. |
| What might change? | **Date-range filtering** shadows `plays` with a temp table so every stat recomputes over the selected window. |
| What keeps it current? | **The updater** (`sync.py`): polls recent plays every `SYNC_MINUTES` (default 10) and idempotently inserts anything new. It runs in a second terminal or as a Compose service alongside the web app. |

## Current scope

This describes the single-user, locally-run app: OAuth login, Extended streaming-history import, the stats dashboard, the standalone updater, containerized deployment via Compose and SSH deploy to another machine. The [catalogue entry](https://github.com/m-rossini/spotdata) and the [workspace port registry](../ports.yaml) assign SpotData web port 8890.
