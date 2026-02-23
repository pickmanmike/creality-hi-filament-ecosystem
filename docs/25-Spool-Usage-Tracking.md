# Spool usage tracking (how we do it on Creality Hi)

Spoolman is designed to track **spools + remaining** over time, and it can integrate with printer stacks like **Moonraker** to update consumption automatically.

On **Creality Hi**, the stock firmware’s Moonraker build is heavily modified and does *not* expose the usual Spoolman integration — so we implemented usage tracking using the data Creality *does* expose: the CFS slot state file.

## The data source: `material_box_info.json`

Creality writes a CFS state file on the printer:

- `/mnt/UDISK/creality/userdata/box/material_box_info.json`

For each loaded slot we care about:

- `reserve` — a 6-character “free” field that we repurpose as a stable spool identity
- `remainLen` — a remaining indicator (observed as **0–100%**)

## The identity contract (required)

We treat this as non-negotiable:

- **RFID tag `reserve`** == **Spoolman `spool.id`** (typically **decimal**, zero-padded to 6 chars, e.g. `000123`)

That gives us a stable mapping:

`slot → reserve → spool.id → Spoolman spool record`

## How remaining weight is computed

In Repo D (`creality-hi-spoolman-tools`), the bridge script can sync remaining weight when enabled:

- CLI: `-UpdateRemainingWeight`
- Config: `"updateRemainingWeight": true`

Algorithm (high level):

1. Parse `remainLen` as a percentage (0–100)
2. Fetch the spool from Spoolman (`GET /api/v1/spool/{id}`)
3. Choose a “full spool” baseline weight:

   1. `spool.initial_weight` (preferred)
   2. `filament.weight` (fallback)

4. Compute:

   `remaining_weight = round(full_weight * (remainLen / 100), 0.1g)`

5. PATCH Spoolman:

   `PATCH /api/v1/spool/{id} { "remaining_weight": <computed> }`

If no usable baseline weight is available, the script leaves the spool untouched and logs a warning.

## Practical tips

- For best results, **set `initial_weight` on each spool** when you create it.
- If you don’t want to maintain spool weights per-spool, set `weight` on the filament as a default.
- Keep the bridge scheduled (common: every **~5 minutes**) so Spoolman stays current.

## Limitations (honest ones)

- This is **percent-based**, not “exact grams used per print”.
- If Creality’s `remainLen` steps in big chunks, Spoolman remaining will also jump in steps.
- If a tag is re-written with a new reserve, Spoolman will treat it as a different spool identity (which is usually what you want).

## Future upgrades

If we can obtain **actual extrusion totals** per print (via websocket telemetry, a local DB, or other hooks), we could:

- deduct precise usage using Spoolman’s “use filament from spool” endpoint, instead of percent scaling
- update per-layer / per-job consumption history

