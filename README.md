# ArenaHelper

Lightweight all-in-one arena helper for World of Warcraft: Midnight (12.x).

Nameplate CC / defensive / offensive icons, nameplate DR (including silence), totem highlights, healer-in-CC alerts, group-frame CC / HoT / trinket icons, and voice callouts. Every module can be toggled and repositioned in `/ah`.

## Install
Copy the `ArenaHelper` folder into `World of Warcraft/_retail_/Interface/AddOns/`.

## Commands
- `/ah` settings
- `/ah test` placeholder icons for layout
- `/ah debug` / `/ah debug off` debug log (written to SavedVariables on `/reload`)
- `/ah dump` nameplate state to log
- `/ah cpu` CPU usage of loaded addons

## Development
- `docs/requirements.md` design notes, `docs/testing.md` in-game test checklist
- `lua dev/smoke.lua ArenaHelper` runs the mock-API smoke test

Voice clips: 夏一可 / 晓晓 / English packs from PVP_Sound by DK-姜世离.

## Changelog
See [ArenaHelper/CHANGELOG.md](ArenaHelper/CHANGELOG.md).
