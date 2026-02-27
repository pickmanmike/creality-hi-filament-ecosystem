# Quickstart

This is the “do these things in this order” checklist.

## 0) Prereqs

- Windows PC with:
  - Git
  - PowerShell 7+ recommended (Windows PowerShell 5.1 usually works too)
  - Node.js (LTS recommended) for Filament-Sync
  - Docker Desktop (if running Spoolman via Docker on Windows)
- Network access from PC → printer (SSH) and PC → Spoolman (HTTP)

## 1) Install Spoolman

Spoolman’s wiki recommends Docker as the easiest/most portable path.  
See: https://github.com/Donkie/Spoolman/wiki/Installation

Validate:
- Web UI reachable (default: http://<server>:7912)
- You can create a vendor, filament, and spool manually
- In Spoolman UI, enable **Settings → Spools → Extra Fields** (required for Identity v2 metadata)

## 2) Install Filament-Sync-Service (printer)

See `docs/21-Install-Printer.md`.

Validate:
- You have SSH access to the printer
- The service is running
- It is able to copy new DB files from staging → live

## 3) Install Filament-Sync (PC)

See `docs/20-Install-Windows-PC.md`.

Validate:
- Filament-Sync can build the DB files from Creality Print custom presets
- Filament-Sync can upload to the printer staging directory
- After the service sync interval, the printer UI shows your updated profiles

## 4) Seed Spoolman with MASTER filaments (Repo D)

Run the “masters” importer so Spoolman has a catalog of Creality profiles.

Validate:
- You see filaments with a stable matching key (e.g. `article_number = Creality:<MaterialID>`)

## 5) Write tags and create spools (Repo C)

Use K2-RFID to:
- create a spool in Spoolman
- write the tag with `serialNum = spool.id` (6-digit, decimal)

Validate:
- On the printer, `material_box_info.json` contains the expected serialNum string

## 6) Enable CFS → Spoolman syncing (location + usage) (Repo D)

Configure + schedule the bridge so Spoolman stays aligned with what’s actually loaded in the CFS.

### What the bridge updates

- **Spool location** (example: `CFS:CrealityHi:T1D`)
- **Spool usage / remaining** by syncing Spoolman `remaining_weight` from the printer’s slot `remainLen` percentage

> The remaining-weight sync is optional in the tool, but **recommended** if you want Spoolman’s usage charts/remaining estimates.

### Setup checklist

1. Copy the example config and edit it:

   - `config/cfs-spoolman-bridge.example.json` → `config/cfs-spoolman-bridge.json`
   - Ensure:
     - `spoolmanUrl` points to your Spoolman instance
     - printer `host` / `sshUser` are correct
     - `updateRemainingWeight` is `true`

2. Make sure each spool has a baseline “full” weight in Spoolman:

   - Preferred: set **`initial_weight`** on the *spool*
   - Alternative: set **`weight`** on the *filament* (used as a fallback)

3. Run a dry-run first:

   ```powershell
   pwsh ./tools/sync-cfs-slots-to-spoolman.ps1 `
     -ConfigPath ./config/cfs-spoolman-bridge.json `
     -DryRun -VerboseSlots
   ```

4. Run it “for real”:

   ```powershell
   pwsh ./tools/sync-cfs-slots-to-spoolman.ps1 `
     -ConfigPath ./config/cfs-spoolman-bridge.json `
     -ContinueOnPrinterError
   ```

5. Schedule it (typical: every **~5 minutes**) using Task Scheduler:

   - Recommended target: `tools/run-cfs-slot-sync.ps1` (adds logging + overlap protection)

### Validate

- Load a tagged spool into a CFS slot → confirm **Spoolman location** updates.
- Print something small → after a sync run, confirm **Spoolman remaining weight** decreases for that spool.

