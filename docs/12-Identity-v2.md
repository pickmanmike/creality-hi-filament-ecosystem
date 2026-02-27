# Spool Identity v2 (serialNum)

## Summary

Identity v2 uses the Creality RFID `serialNum` field as the stable spool identity:

- `serialNum = Spoolman spool.id` (decimal, zero‑padded to 6 digits)
- `reserve` defaults to `000000` on new tags
- Legacy `reserve` values are still parsed for older tags

## Spoolman extra fields (required)

Creality-side identifiers are stored in `spool.extra` instead of comments.

Enable in UI:

- **Settings → Spools → Extra Fields**

## Migration (legacy comments → extra)

Use the migration tool in Repo D (DryRun by default):

```powershell
pwsh ./tools/migrate-creality-comment-to-extra.ps1 `
  -ConfigPath ./config/cfs-spoolman-bridge.json
```

To apply changes:

```powershell
pwsh ./tools/migrate-creality-comment-to-extra.ps1 `
  -ConfigPath ./config/cfs-spoolman-bridge.json `
  -Apply
```

The migration preserves existing `extra` keys by doing GET → merge → PATCH.
