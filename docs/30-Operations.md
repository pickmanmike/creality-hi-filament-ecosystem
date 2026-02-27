# Operations / Maintenance

## Daily workflow

- Add or adjust filament profiles in Creality Print
- Run Filament-Sync to push updated profiles to the printer
- Use K2-RFID when you create a new physical spool/tag (and/or when you want to “claim” a spool into Spoolman)
- Let the CFS↔Spoolman bridge keep Spoolman **location** and **remaining weight** current

## Scheduled tasks (recommended)

### CFS slot → Spoolman sync (Repo D)

- Schedule `tools/run-cfs-slot-sync.ps1` (wrapper) or `tools/sync-cfs-slots-to-spoolman.ps1` directly.
- Typical interval: **every ~5 minutes** (fast enough to feel “live”, slow enough to be gentle).
- The wrapper adds:
  - per-run log files (via `Start-Transcript`)
  - log rotation (keep last N)
  - overlap protection (named mutex), which prevents two runs from clobbering each other

## Usage tracking notes (how remaining weight is computed)

When remaining-weight sync is enabled:

- The bridge reads the slot’s `remainLen` percentage from `material_box_info.json`
- It chooses a “full spool” baseline weight:
  1. `spool.initial_weight` (preferred, per-spool override)
  2. `filament.weight` (fallback default)
- It computes:

  `remaining_weight = full_weight * (remainLen / 100)`

If *neither* baseline weight is present, the script **skips** remaining updates for that spool (and logs a warning).  
So: if you want usage tracking, make sure you set either the spool’s initial weight or the filament’s weight.

### State file

The bridge uses a small **state file** (configured via `statePath`) so it can:

- avoid PATCHing Spoolman repeatedly when nothing changed
- know which spools it “last set” when using `-ClearMissing`

If you ever want to “start fresh”:

- stop the scheduled task
- delete the state file
- run the sync once manually

## Backups

- Back up your Spoolman database (SQLite DB file, or your Postgres/MySQL DB if you migrated)
- Keep a copy of:
  - `material_database.json`
  - `material_option.json`
  - Filament-Sync configuration + any custom presets you care about
  - the CFS↔Spoolman bridge config JSON (and SSH keys)

## Updating components

Update one piece at a time and sanity check:

- **Spoolman**: update using your install method (Docker pull + `docker compose up -d` if using compose)
- **Repo A (Filament-Sync)**: validate profile build + upload
- **Repo B (Service)**: validate staging → live copy behavior after reboot
- **Repo C (K2-RFID)**: validate tag write + serialNum behavior
- **Repo D (Spoolman Tools)**: validate slot parsing + Spoolman PATCH calls (location + remaining)

