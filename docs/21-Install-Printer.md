# Install on the printer (Creality Hi)

## Summary

The printer-side requirements are minimal:

- SSH access
- Repo B installed (service)
- A writable staging folder for Filament-Sync uploads

## 1) SSH access

Ensure you can SSH into the printer.

- Confirm you can read:  
  `/mnt/UDISK/creality/userdata/box/material_box_info.json`

## 2) Install Filament-Sync-Service (Repo B)

Follow Repo B’s README (or your existing internal notes if you already adapted it for your firmware).

Validate the service behavior:

- When you upload new DB files to the staging folder, the service copies them to:
  - `/mnt/UDISK/creality/userdata/box/material_database.json`
  - `/mnt/UDISK/creality/userdata/box/material_option.json`

## 3) Validate end-to-end profile sync

From the PC:

- Run Filament-Sync (Repo A) upload
- Wait for the service sync interval
- Confirm printer UI shows updated filaments

