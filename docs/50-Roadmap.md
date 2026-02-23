# Roadmap / Next Steps

This ecosystem is already “useful in the real world” — the remaining roadmap items are mostly about **making it smoother, faster, and harder to break**.

## Completed (the core ecosystem)

- Filament-Sync fork for Creality Hi / Dropbear SSH upload quirks
- Filament-Sync-Service keeps the printer’s material DB persistent across reboots
- K2-RFID fork:
  - writes tags Creality can read
  - writes `reserve = spool.id` so spool identity is stable
  - (optionally) creates spools in Spoolman and handles “master + color variant” filament models
- Spoolman Tools:
  - import Creality materials into Spoolman (MASTER strategy)
  - **sync CFS slots → Spoolman location**
  - **sync CFS remainLen% → Spoolman remaining_weight** (usage tracking)

## Next improvements (recommended)

1. **More real-time updates (less polling)**
   - Today: scheduled job (e.g. every 5 minutes) is good enough.
   - Next: listen to Creality’s websocket feed (or Home Assistant integration) and trigger sync on slot changes.

2. **More accurate usage accounting**
   - Today: remaining_weight is estimated from `remainLen%`.
   - Next: if we can extract actual “filament used” (grams/mm) per print, we could call Spoolman’s “use filament from spool” endpoint and do precise decrements.

3. **Multi-printer ergonomics**
   - Nicer location formats (printer name + boxID + slot)
   - Conflict detection when the same spool.id appears in two places

4. **Packaging + installers**
   - A single “Installer” repo/script that:
     - installs Spoolman via Docker compose
     - generates configs
     - registers Task Scheduler jobs
     - optionally installs Filament-Sync + service

5. **Better recovery tooling**
   - If a tag is re-written or reserve is lost, allow matching by saved tag UID(s) stored in Spoolman comments/extra fields.

## “Would be wild” ideas

- A tiny UI showing **CFS slot map + spool remaining** (pulled from Spoolman) next to the slicer
- A “spool check” at slice-time: warn if any selected spool is below the required filament amount

