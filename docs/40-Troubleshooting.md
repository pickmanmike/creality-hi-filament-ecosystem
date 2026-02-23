# Troubleshooting

## Spoolman

- If the Spoolman UI loads but API calls fail:
  - confirm the base URL is correct (`http://host:7912` is fine; the tools will append `/api/v1` automatically)
  - check container logs
  - if you enabled an API key, confirm your scripts are sending it (e.g. `spoolmanHeaders: { "X-Api-Key": "..." }`)

## Filament profiles do not show on the printer

Check in order:

1. Filament-Sync produced updated DB files locally.
2. Upload reached the printer staging directory.
3. Filament-Sync-Service copied staging → live.
4. The printer is reading from the live path you updated (some firmwares have multiple DB paths).

## Slot sync not updating Spoolman (location)

Check:

- The tag in the slot has the expected `reserve` value (matches a Spoolman `spool.id`)
- `material_box_info.json` updates when you swap slots
- Your script can SSH to the printer **non-interactively** (scheduled tasks can’t answer prompts)
- Spoolman API auth is correct (if enabled)

Useful flags:

- `-DryRun` (prints what it *would* update)
- `-VerboseSlots` (prints the parsed slots table)

## Usage tracking / remaining weight not updating

If Spoolman **location** updates but **remaining_weight** does not:

1. Confirm remaining sync is enabled:
   - config: `"updateRemainingWeight": true`  
   - or CLI: `-UpdateRemainingWeight`

2. Confirm Spoolman has a baseline “full spool” weight:
   - Preferred: set `initial_weight` on the **spool**
   - Fallback: set `weight` on the **filament**

   If both are empty/0, the bridge will log a warning and skip remaining updates.

3. Confirm the printer is reporting `remainLen` for that slot.
   - Some entries may omit fields when the slot/tag isn’t fully detected.

4. Check logs from `run-cfs-slot-sync.ps1` for lines like:
   - “Computed remaining_weight …”
   - “Skipping remaining_weight … no usable base weight found …”

## “Reserve” not present / not matching

- Verify you are writing tags with the patched K2-RFID fork (Repo C).
- Confirm your reserve encoding strategy (decimal padded vs hex) matches the bridge config (`reserveMode`).
- Ensure you’re writing the 6-character reserve field (e.g. `000123`), not a longer “reserve6” variant.

