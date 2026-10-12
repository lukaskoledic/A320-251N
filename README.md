# A320
This is the repository for the A320 for X-Plane 12.

To install, download `A320-<version>.zip` from the project's **Releases** page, unpack it into your X-Plane `Aircraft` directory (it contains the `FA_A320` aircraft folder) and start X-Plane to fly.

This A320 comes with 8 liveries, Avitab tablet and you can change the liveries from the tablet inside the cockpit. This version is the A320-251N (A320 Neo with CFM Leap engines).
The Exterior and interior come from Flightgear, instrument screens from Laminar. Most buttons already work, all exterior animations work and the aircraft has XP12 exterior lightning.
Interior lightning has to be included in a upcoming version. The knobs for the interior lightning are not yet usable.
This is the first version of the aircraft so there might still be bugs. Please let me know if you find any.


**Original version Flightgear:**
It's a fork of the A320 from Flightgear. You can find the Flightgear A320 at: https://github.com/legoboyvdlp/A320-family
You can find more liveries at: https://github.com/legoboyvdlp/A320-family-liveries/tree/master
I encourage everyone to also try the Flightgear A320, they have a very good system simulation and sounds.
The aouthors of the Flightgear version are in the Thanks.md file. Please show them some respect.

## Changes

Changes made in this repository on top of the original MAD-Simulations upload (2024-05-30):

**Release 1.1 import**
- The aircraft was updated to the newer MAD_A320 release package: acf `_version` 1.1, ICAO `A20N`, XLua plugin 1.3H.
- Added in that release:
  - `cockpit_3d` and `sounds`
  - additional FMOD banks
  - PBR normal maps and glass/wiper textures
  - `FDMain.obj`
  - updated models, liveries and flight model
- `Paintkit/` is kept in the repository but is not part of the aircraft package.
- The aircraft folder was renamed from `MAD_A320` to `FA_A320`. If you symlinked or installed the old folder, replace it with the new one.

**Lua fixes** (found by `luacheck`)
- ECAM: a rate-threshold helper used `slef`/`operstor`, so its `>=` and `<` operators never worked.
- Quick start (autostart): a typo left the switches quick-start command undefined, so the quick start stopped before the systems and transponder steps ran.
- ENG 1 ignition fault and right aux tank pressure read misspelled datarefs (`imDR_` instead of `simDR_`).
- GPU status used an undefined variable.
- The chronometer cold & dark initialisation never ran.
- ENG 2 FIRE checklist: the "ENG MASTER 1 OFF" line used a non-existent signal.
- ECAM CLR / automatic STS page logic checked the wrong variables.

**Hydraulics and controls**
- The ENG 1 and ENG 2 hydraulic pump pushbuttons toggled a single generic X-Plane command. Each button now toggles its own pump: ENG 1 the green pump, ENG 2 the yellow pump.
- The aileron animation follows the hydraulically powered ailerons (acf wings 4/5) instead of an inner wing section without ailerons. Without hydraulic pressure the ailerons should no longer move.

**Tooling**
- `pre-commit` hooks and a GitLab CI lint job, including `luacheck` run per XLua module (`.luacheckrc`, `tools/luacheck-xlua.sh`).
- A cockpit button inventory: `tools/cockpit_inventory.py` generates `docs/cockpit-inventory.md` and `.csv`. For every clickable area it lists the command it calls, where that command is handled and whether anything visibly reacts.
- A GitLab release job that builds the installable zip when a `vX.Y.Z` tag is pushed on `main`.
- X-Plane runtime state (`A320_prefs.txt`, `saved_state.ini`) is no longer tracked.

## Caveats

- **Not yet verified in X-Plane:** the hydraulic pump button and aileron changes above.
- **Hydraulics are still A330-shaped.**
  - The aircraft logic comes from the Laminar Research A330 (`A333.*` scripts), and the acf hydraulic layout matches it.
  - ENG 1 drives the green and blue systems and ENG 2 the green and yellow systems. On the A320, ENG 1 drives green only and ENG 2 yellow only.
  - There are three electric pumps; the A320 has blue and yellow electric pumps plus a PTU.
  - The flight control surfaces use A330 hydraulic assignments.
- **Spoilers** animate from the speedbrake handle position. They move without hydraulic pressure and do not act as roll spoilers.
- **Thrust reversers** deploy without hydraulic pressure.
- **Cockpit buttons:** see `docs/cockpit-inventory.md`.
  - The ECAM ELEC key calls a command that does not exist.
  - The ECAM key labelled "Eng" opens the APU page.
  - Some FCU and wiper buttons are wired to commands that do not match their labels.
  - About 60 Lua functions have a model part but no clickable area. Adding clickable areas needs the Blender source, which is not in this repository.
- **APU:** the cockpit uses the X-Plane APU commands, which the Lua scripts wrap. Do not switch them to `laminar/A333/buttons/APU_master`: that command also requires the A330's separate APU battery, which this cockpit does not have.

## Development

- **Testing in a running X-Plane:**
  - Symlink `FA_A320` into `X-Plane 12/Aircraft`.
  - Lua changes: reload with Plugins → XLua → *Reload Scripts* (command `laminar/xlua/reload_all_scripts`).
  - `.obj` / `.acf` changes: reload the aircraft.
- **Lint:** `make pre_commit_tests`. Needs `pre-commit` and `luacheck` in `PATH` (e.g. `luarocks install luacheck`).
  - Windows: run `powershell -ExecutionPolicy Bypass -File tools\setup-windows.ps1` once. It installs Python, `pre-commit`, the standalone `luacheck.exe` and the git hook for the current user. Then, in a new terminal, run `pre-commit run --all-files`.
- **Cockpit inventory:** `python3 tools/cockpit_inventory.py [--commands-txt "<X-Plane 12>/Resources/plugins/Commands.txt"]`.
- **Release:**
  - Tag a commit on `main` as `vX.Y.Z` and push the tag (`git tag v1.2.0 && git push origin v1.2.0`).
  - CI builds `A320-vX.Y.Z.zip`, which contains the `FA_A320` folder without the paint kit, and publishes it as a GitLab release.
  - `make release_zip` builds the same zip locally from `HEAD`.
