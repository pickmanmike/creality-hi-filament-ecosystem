# Glossary

- **CFS**: Creality Filament System
- **Spoolman**: self-hosted spool tracking web service
- **MASTER filament**: a color-agnostic filament template representing a Creality profile
- **Variant filament**: a per-color filament record (created by RFID tooling) derived from a MASTER
- **serialNum**: the Creality RFID tag field carrying Spoolman `spool.id` (Identity v2)
- **reserve**: legacy Creality RFID field formerly used for `spool.id` (should be `000000` on new tags)
