# Version Matrix (known-good combinations)

This project spans several moving parts. Exact versions matter less than **the contract + behaviors**,
but here are combinations we’ve validated recently.

> Tip: pin versions once you have a stable setup, then upgrade one component at a time.

| Component | Recommended / known-good | Notes |
|---|---|---|
| Creality Print | 6.x or 7.x | Needs to support custom filament presets export so Filament-Sync can build DB files. |
| Creality Hi firmware | “Stock” + SSH enabled | The ecosystem assumes you can SSH to read `material_box_info.json` and to upload filament DB files. |
| Filament-Sync (fork) | Repo A `main` | Includes Creality Hi upload quirks workaround (Dropbear-friendly SCP streaming). |
| Filament-Sync-Service (fork) | Repo B `main` | Keeps the material DB persistent across reboots. |
| RFID for CFS / K2-RFID (fork) | Repo C `main` | Writes `serialNum = spool.id` and integrates with Spoolman. |
| Spoolman | v0.23.1+ | Spoolman evolves quickly; if you hit UI regressions, pin to an earlier tag and upgrade later. |
| Creality Hi Spoolman Tools | Repo D `main` (Feb 2026+) | Includes CFS slot → Spoolman sync and **optional remaining_weight sync** (usage tracking). |

