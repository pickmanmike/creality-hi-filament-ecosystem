# Creality Hi Filament Ecosystem (Filament-Sync + CFS RFID + Spoolman)

This is the **umbrella/meta repo** for a working “filament ecosystem” that ties together:

- **Creality Print 6 / 7** filament profiles
- A **Creality Hi + CFS** (Creality Filament System)
- **RFID tags** that the CFS can read
- **Spoolman** for spool + inventory tracking
- A set of bridges/scripts so these parts can cooperate even on Creality’s “nerfed” firmware builds

## Current status (what works today)

This ecosystem now covers **spool usage tracking in Spoolman** as well as profile + spool + RFID syncing:

- Profile sync: Creality Print → Filament-Sync → Creality Hi printer DB
- Tag programming: RFID for CFS writes Creality-compatible tags, including a stable spool identity (`serialNum` ↔ Spoolman `spool.id`)
- Spool inventory: Spoolman holds filaments + spools (created manually *or* auto-created by RFID for CFS)
- **CFS slot sync**: a bridge script reads `material_box_info.json` and keeps Spoolman spool **location** updated
- **Usage tracking**: that same bridge can also sync Spoolman `remaining_weight` from the printer-reported `remainLen` percent (typically scheduled every ~5 minutes)

> Why a bridge? Creality’s firmware ships a heavily modified (“nerfed”) Moonraker that does **not** expose the normal Spoolman integration, so we sync directly from the printer’s CFS state instead.


## The component repos (A → D)

This repo (E) is documentation + orchestration. The actual components live in:

- **Repo A — Filament-Sync (fork)**  
  https://github.com/pickmanmike/Filament-Sync  
  Generates `material_database.json` + `material_option.json` from Creality Print custom presets and uploads them to the printer.

- **Repo B — Filament-Sync-Service (fork)**  
  https://github.com/pickmanmike/Filament-Sync-Service  
  A small on-printer service that keeps the material DB “in place” (because Creality firmware tends to restore defaults on boot).

- **Repo C — K2-RFID (fork)**  
  https://github.com/pickmanmike/K2-RFID  
  Windows app + tooling to write **Creality-compatible** RFID tags. This fork adds **Spoolman integration** and writes a stable ID to the tag.

- **Repo D — Creality Hi Spoolman Tools**  
  https://github.com/pickmanmike/creality-hi-spoolman-tools  
  PowerShell tools to seed Spoolman with Creality materials and to sync **CFS slot → Spoolman spool location** and (optionally) Spoolman **`remaining_weight`** (usage tracking).

## One sentence architecture

**Filament-Sync** makes the printer’s *profile catalog* correct; **K2-RFID** makes the *spool identity* stable; **Spoolman Tools** keep *inventory + slot state* in sync; and **Filament-Sync-Service** makes it all survive reboots.

## The “identity contract” (non‑negotiable)

The ecosystem relies on a single stable identifier that all sides can see:

- **Identity v2**: Creality RFID tag **`serialNum`** stores:  
  `serialNum = Spoolman spool.id` (decimal, zero‑padded to 6 digits, e.g. `000123`)
- **Legacy**: `reserve` should default to `000000`, but is still parsed for old tags.

This value is visible on the printer at:

- `/mnt/UDISK/creality/userdata/box/material_box_info.json`

Repo C + Repo D assume this contract.

## Identity v2 migration

- Legacy Creality metadata in Spoolman comments should be migrated into `spool.extra`.
- Use the migration tool in Repo D: `tools/migrate-creality-comment-to-extra.ps1` (DryRun by default).
- Spoolman UI: enable **Settings → Spools → Extra Fields** so extra fields are visible/editable.
- Details: `docs/12-Identity-v2.md`

## Quickstart (new system)

See also: `docs/25-Spool-Usage-Tracking.md` for how remaining/usage syncing works on Creality Hi.


1. Install **Spoolman** (Docker recommended).
2. Deploy **Filament-Sync-Service** to the printer.
3. Install **Filament-Sync** on the Windows PC and confirm you can sync profiles to the printer.
4. Run the **Creality → Spoolman (masters)** importer (Repo D) so Spoolman contains a catalog of Creality profiles.
5. Use **K2-RFID** (Repo C) to create Spoolman spools and write tags (serialNum = spool.id).
6. Turn on the **CFS slot → Spoolman** sync (Repo D) so slot changes update spool “location” in Spoolman.

Full steps: see `docs/20-Install-Windows-PC.md` + `docs/21-Install-Printer.md`.

For a sanity-friendly version pinning approach, see `docs/15-Version-Matrix.md`.

## Scripts

This repo includes a tiny helper to clone all component repos:

- `scripts/bootstrap.ps1`

It does **not** change your system configuration by default; it just puts the repos in one folder.

## Credits / upstream projects

This ecosystem is built on top of excellent upstream work:

- Filament-Sync: HurricanePrint/Filament-Sync  
- Filament-Sync-Service: Nik-oli/Filament-Sync-Service-for-K1-CFS  
- RFID tooling: DnG-Crafts/K2-RFID  
- Spoolman: Donkie/Spoolman

See `docs/70-Credits.md` for links and notes.

## License

This repo (E) is documentation + small glue scripts. See `LICENSE`.
