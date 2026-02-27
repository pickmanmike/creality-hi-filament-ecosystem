# Architecture

This document explains how the final setup fits together and where each data flow “lives”.

## Big picture

```mermaid
flowchart LR
  subgraph PC["Windows PC (Slicer + Inventory)"]
    CP["Creality Print 6/7"]
    FS["Filament-Sync (Repo A)"]
    SM["Spoolman"]
    Tools["Spoolman Tools (Repo D)"]
    RFID["K2-RFID Windows App (Repo C)"]
  end

  subgraph Printer["Creality Hi + CFS"]
    Stage["/usr/share/Filament-Sync/ (staging)"]
    Live["/mnt/UDISK/creality/userdata/box/ (live DB)"]
    Service["Filament-Sync-Service (Repo B)"]
    CFS["CFS"]
    BoxInfo["material_box_info.json"]
  end

  CP -->|"custom filament presets
(notes JSON)"| FS
  FS -->|"builds
material_database.json
material_option.json"| Tools
  FS -->|"uploads (scp)
material_database.json
material_option.json"| Stage
  Service -->|"copies/rsyncs
staging → live"| Live

  CFS -->|"reads RFID tags"| BoxInfo
  Tools -->|"ssh read
material_box_info.json"| BoxInfo
  Tools -->|"REST API
update spool location + remaining weight"| SM

  RFID -->|"REST API
create spool + (optional) filament"| SM
  RFID -->|"writes tags
serialNum = spool.id"| CFS
```

## Responsibilities (division of labor)

### Filament-Sync (Repo A)

- Treat as **source of truth for filament profiles** (the Creality material catalog).
- Outputs the two key files Creality uses:
  - `material_database.json`
  - `material_option.json`
- Uploads those to the printer (staging path).

### Filament-Sync-Service (Repo B)

- Treat as **persistence / watchdog**.
- On many Creality firmwares, the material DB can revert to defaults on reboot.
- This service keeps the files in place by copying from staging → live.

### Spoolman (external service)

- Treat as **source of truth for inventory**:
  - what spools exist
  - what remains
  - where each spool is currently located / in use

### Spoolman Tools (Repo D)

- Treat as **bridge glue**:
  1. “Creality → Spoolman (masters)” seeding:
     - Imports Creality materials as **MASTER** filaments (color-agnostic templates).
  2. “CFS slot → Spoolman location” syncing:
     - Reads `material_box_info.json`
     - Uses the tag’s `serialNum` field (spool.id) to update Spoolman spool **location**
     - Still parses legacy `reserve` for older tags
     - Optionally also syncs Spoolman **`remaining_weight`** based on the slot’s `remainLen` percent (usage tracking)


#### Spool usage tracking (current)

Creality’s CFS state file (`material_box_info.json`) exposes a per-slot `remainLen` value (observed as a **0–100%** remaining indicator).

When the CFS↔Spoolman bridge runs with *remaining weight sync* enabled, it:

1. Reads `remainLen` for the slot
2. Resolves the spool identity via `serialNum → spool.id` (legacy `reserve` if present)
3. Computes `remaining_weight` using a baseline “full spool” weight:
   - Prefer **`spool.initial_weight`** (spool-level override)
   - Fall back to **`filament.weight`** (filament-level default)
4. PATCHes Spoolman: `remaining_weight = full_weight * (remainLen / 100)`

If no usable baseline weight is present, the script leaves `remaining_weight` untouched and logs a warning.


### K2-RFID (Repo C)

- Treat as **physical-world bridge**:
  - Creates a spool in Spoolman
  - Writes `serialNum = spool.id` to the tag so the printer later exposes that identity
  - Writes tag UID(s) into Spoolman `spool.extra` for recovery

## Core contract

This ecosystem works because *one value* is stable across all systems:

- **RFID tag `serialNum` field** = **Spoolman `spool.id`** (decimal, 6 digits)
- Legacy `reserve` remains parseable but should default to `000000` on new tags

Everything else can evolve without breaking identity.

## Why the Filament-Sync fork matters on Creality Hi

Many Creality Hi firmwares use **Dropbear SSH** and do **not** expose a normal SFTP subsystem.
The Filament-Sync fork includes a Dropbear-friendly uploader (`tools/scp.js`) that streams files
over SSH exec and performs an atomic `mv` on the printer.
