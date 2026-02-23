# Install on Windows PC

This is a reference installation path for a **new PC**.

## 1) Clone the component repos

Option A: use Repo E’s bootstrap:

```powershell
.\scripts\bootstrap.ps1 -RootDir "$env:USERPROFILE\filament-ecosystem"
```

Option B: clone manually:

- Repo A: https://github.com/pickmanmike/Filament-Sync
- Repo C: https://github.com/pickmanmike/K2-RFID
- Repo D: https://github.com/pickmanmike/creality-hi-spoolman-tools

## 2) Spoolman

If you will run Spoolman locally on this PC:

- Install Docker Desktop
- Use Spoolman’s Docker compose example (wiki)

If Spoolman runs elsewhere:

- Ensure the API is reachable from this PC

## 3) Filament-Sync (Repo A)

- Install Node.js (LTS recommended)
- Follow Repo A’s README

Typical validation:

- `material_database.json` and `material_option.json` are produced locally
- Upload succeeds

## 4) Spoolman Tools (Repo D)

- Follow Repo D’s README
- Run the **masters import** first (so Spoolman has the Creality material catalog)
- Configure + schedule the **CFS slot sync**:
  - location sync (slot → spool location)
  - remaining sync (slot `remainLen%` → Spoolman `remaining_weight`) for usage tracking
- Make sure your spools/filaments have a baseline weight configured:
  - spool `initial_weight` preferred
  - filament `weight` as a fallback

## 5) K2-RFID (Repo C)

- Use the prebuilt binaries from Repo C Releases (recommended), or build from source
- Configure the Spoolman URL in the app
- Confirm tag reads/writes work with your NFC reader

