# 1. A320
This is the repository for the A320 for X-Plane 12.

## 1.1 Installation

To install, download `A320-<version>.zip` from the project's **Releases** page, unpack it into your X-Plane `Aircraft` directory (it contains the `FA_A320` aircraft folder) and start X-Plane to fly.

## 1.2 About the aircraft

This A320 comes with 8 liveries, Avitab tablet and you can change the liveries from the tablet inside the cockpit. This version is the A320-251N (A320 Neo with CFM Leap engines).
The Exterior and interior come from Flightgear, instrument screens from Laminar. Most buttons already work, all exterior animations work and the aircraft has XP12 exterior lightning.
Interior lightning has to be included in a upcoming version. The knobs for the interior lightning are not yet usable.
This is the first version of the aircraft so there might still be bugs. Please let me know if you find any.

## 1.3 Original version (Flightgear)

It's a fork of the A320 from Flightgear. You can find the Flightgear A320 at: https://github.com/legoboyvdlp/A320-family
You can find more liveries at: https://github.com/legoboyvdlp/A320-family-liveries/tree/master
I encourage everyone to also try the Flightgear A320, they have a very good system simulation and sounds.
The aouthors of the Flightgear version are in the Thanks.md file. Please show them some respect.

# 2. Changes

Changes made in this repository on top of the original MAD-Simulations upload (2024-05-30):

## 2.1 Release 1.1 import

- The aircraft was updated to the newer MAD_A320 release package: acf `_version` 1.1, ICAO `A20N`, XLua plugin 1.3H.
- Added in that release:
  - `cockpit_3d` and `sounds`
  - additional FMOD banks
  - PBR normal maps and glass/wiper textures
  - `FDMain.obj`
  - updated models, liveries and flight model
- `Paintkit/` is kept in the repository but is not part of the aircraft package.
- The aircraft folder was renamed from `MAD_A320` to `FA_A320`. If you symlinked or installed the old folder, replace it with the new one.

## 2.2 Lua fixes

Found by `luacheck` and by reviewing the scripts:

- ECAM: a rate-threshold helper used `slef`/`operstor`, so its `>=` and `<` operators never worked.
- Quick start (autostart): a typo left the switches quick-start command undefined, so the quick start stopped before the systems and transponder steps ran.
- ENG 1 ignition fault and right aux tank pressure read misspelled datarefs (`imDR_` instead of `simDR_`).
- GPU status used an undefined variable.
- The chronometer cold & dark initialisation never ran.
- ENG 2 FIRE checklist: the "ENG MASTER 1 OFF" line used a non-existent signal.
- ECAM CLR / automatic STS page logic checked the wrong variables.
- ENG 1/2 FIRE checklists:
  - the in-flight ".IF FIRE AFTER 30S" timer never started;
  - the on-ground "THR LEVERS IDLE" line checked only one thrust lever;
  - the ENG 2 FIRE "AGENT 1 AFT 10S" countdown started on the ENG 1 FIRE pushbutton.
  - The on-ground ENG 1 FIRE checklist asking for ENG MASTER 2 OFF is intended: on-ground engine fire leads to evacuation with all engines shut down.

## 2.3 Hydraulics and controls

- The ENG 1 and ENG 2 hydraulic pump pushbuttons toggled a single generic X-Plane command. Each button now toggles its own pump: ENG 1 the green pump, ENG 2 the yellow pump.
- The aileron animation follows the hydraulically powered ailerons (acf wings 4/5) instead of an inner wing section without ailerons. Without hydraulic pressure the ailerons should no longer move.
- The spoiler animation follows the actual surface deflection instead of the speedbrake handle: inner panels the acf wing 0/1 speedbrakes, outer panels the wing 2/3 spoilers. Without hydraulic pressure they stay down, and the outer panels also move as roll spoilers. The left inner panel no longer stops at about 40° (a keyframe typo).
- The ailerons no longer deflect up with the speedbrake on the ground (acf `_ailn1_sbrk` / `_ailn2_sbrk` -35° → 0, an A330 setting). X-Plane applied that deflection even without hydraulic pressure.

## 2.4 Ground power, landing lights and cockpit sounds

- **Ground power (GPU):** EXT PWR showed AVAIL whenever the aircraft stood still, anywhere. A GPU now has to be connected first:
  - X-Plane *Flight → Ground services* ground power request (`sim/ground_ops/toggle_gpu_request`), or
  - the `laminar/A333/ground/GPU_connect_toggle` command (bindable to a key).
  - It can only be connected while parked and disconnects when the aircraft moves. The autostart "autoboard" sequence connects it.
- **MASTER WARN / MASTER CAUT pushbuttons** click when pressed.
- **Rudder trim knob:** its clickable area called the ENG MODE selector commands (CRANK / NORM / IGN START). It now calls `sim/flight_controls/rudder_trim_right` / `_left`. The knob itself has no animation or trim display in the model.
- **LDG GEAR indicator:** the green triangles followed the gear lever and the red UNLK the generic gear-unsafe annunciator, also without electrical power. Each gear now has its own lights (`laminar/A333/annun/gear/*`): green when that gear is down and locked, red UNLK when it is not locked in the position the lever selects. They are dark without electrical power and all lit in ANN LT TEST.
- **LAND L / LAND R** switch separately. Before, one clickable area toggled all landing lights and both switches moved together.
  - LAND L drives X-Plane landing light 0 (left lights), LAND R landing light 2 (right lights). Landing light 1 stays the nose taxi/T.O. light of the A330 logic.
  - For key bindings use *Landing Light L (LAND L) toggle* / *Landing Light R (LAND R) toggle* (`laminar/A333/switch/lighting/landing_light_L_toggle` / `_R_toggle`). X-Plane's own "Landing light 02" command is the nose light, not LAND R; LAND R is "Landing light 03".

- **RETARD callout:** `Master Bank.bank` already had a RETARD event (`/Warning/Retrd`), but `A320.snd` never played it. It now plays while the FWS script asks for it (`laminar/A333/fws/aco_retard`), i.e. on landing until the thrust levers are at idle.
- **Overspeed aural alert:** the bank's `/Warning/OSpeed` event was unused too. It now plays with the OVER SPEED VMO/MMO warning (`laminar/A333/fws/overspeed`). The warning threshold was the A330's 330 kt with no Mach limit; it is now the A320's VMO 350 kt / MMO 0.82.

## 2.5 Tooling

- `pre-commit` hooks and a GitLab CI lint job, including `luacheck` run per XLua module (`.luacheckrc`, `tools/luacheck-xlua.sh`).
- A cockpit button inventory: `tools/cockpit_inventory.py` generates `docs/cockpit-inventory.md` and `.csv`. For every clickable area it lists the command it calls, where that command is handled and whether anything visibly reacts.
- A GitLab release job that builds the installable zip when a `vX.Y.Z` (or `vX.Y.Z-preview`) tag is pushed on `main`.
- X-Plane runtime state (`A320_prefs.txt`, `saved_state.ini`) is no longer tracked.

# 3. Caveats

## 3.1 Not yet verified in X-Plane

The changes in sections 2.2–2.4 have not been tried in the simulator yet. See section 5 for the list and how to test each one.

## 3.2 Hydraulics are still A330-shaped

- The aircraft logic comes from the Laminar Research A330 (`A333.*` scripts), and the acf hydraulic layout matches it.
- ENG 1 drives the green and blue systems and ENG 2 the green and yellow systems. On the A320, ENG 1 drives green only and ENG 2 yellow only.
- There are three electric pumps; the A320 has blue and yellow electric pumps plus a PTU.
- The flight control surfaces use A330 hydraulic assignments.

## 3.3 Spoilers and thrust reversers

- **Spoilers:** the model has two animated groups per wing (an inner panel and the outer panels on one hinge), while the flight model has five spoilers per wing.
- **Thrust reversers** deploy without hydraulic pressure.

## 3.4 Cockpit buttons

See `docs/cockpit-inventory.md`.

- The ECAM ELEC key calls a command that does not exist.
- The ECAM key labelled "Eng" opens the APU page.
- Some FCU and wiper buttons are wired to commands that do not match their labels.
- About 60 Lua functions have a model part but no clickable area. Adding clickable areas needs the Blender source, which is not in this repository.

## 3.5 APU

The cockpit uses the X-Plane APU commands, which the Lua scripts wrap. Do not switch them to `laminar/A333/buttons/APU_master`: that command also requires the A330's separate APU battery, which this cockpit does not have.

## 3.6 Sounds

The FMOD sound bank has no Airbus aural alerts: no continuous repetitive chime (master warning), single chime (master caution), cavalry charge, C-chord, cricket or triple click. The Lua scripts already compute them (`laminar/A333/sound/*` datarefs), but adding them needs new events in the bank, and the FMOD Studio project is not in this repository.

Sound files cannot be added to the aircraft directly: X-Plane 12 plays only events from the compiled FMOD banks, so new sounds need FMOD Studio and a rebuilt bank. The RETARD and overspeed sounds were already in the bank and only needed wiring in `A320.snd`.

# 4. Development

## 4.1 Testing in a running X-Plane

- Symlink `FA_A320` into `X-Plane 12/Aircraft`.
  - Windows (no admin rights needed): `New-Item -ItemType Junction -Path "C:\X-Plane 12\Aircraft\FA_A320" -Target "<repo>\FA_A320"`.
- Lua changes: reload with Plugins → XLua → *Reload Scripts* (command `laminar/xlua/reload_all_scripts`).
- `.obj` / `.acf` changes: reload the aircraft.

## 4.2 Lint

Hand-written files and all `.txt` files must use LF line endings, and `.txt` files must be UTF-8 (enforced by `.gitattributes` and the pre-commit hooks).

### 4.2.1 Linux

`make pre_commit_tests`. Needs `pre-commit` and `luacheck` in `PATH` (e.g. `luarocks install luacheck`).

### 4.2.2 Windows

Run `powershell -ExecutionPolicy Bypass -File tools\setup-windows.ps1` once. It installs Python, `pre-commit`, the standalone `luacheck.exe` and the git hook for the current user. Then, in a new terminal, run `pre-commit run --all-files`.

## 4.3 Cockpit inventory

`python3 tools/cockpit_inventory.py [--commands-txt "<X-Plane 12>/Resources/plugins/Commands.txt"]`.

## 4.4 Release

- Tag a commit on `main` as `vX.Y.Z` (or a pre-release such as `vX.Y.Z-preview`) and push the tag (`git tag v1.2.0 && git push origin v1.2.0`).
- CI builds `A320-vX.Y.Z.zip`, which contains the `FA_A320` folder without the paint kit, and publishes it as a GitLab release.
- `make release_zip` builds the same zip locally from `HEAD`.

# 5. Waiting for testing in X-Plane

Changes that are implemented but not yet tried in the simulator. Tick an item when it behaves as expected; if not, open an issue with what you saw.

Before testing: Lua changes need *Plugins → XLua → Reload Scripts*, `.obj` / `.acf` / `.snd` changes need the aircraft reloaded (see 4.1). "Cold & dark" means engines and APU off, no hydraulic pressure.

## 5.1 Hydraulics and flight controls (2.3)

- [ ] **ENG 1 / ENG 2 PUMP pushbuttons:** cold & dark, press ENG 1 PUMP, then ENG 2 PUMP.
  Expected: ENG 1 switches only the green pump, ENG 2 only the yellow pump; each button's OFF light follows its own pump.
- [ ] **Ailerons without hydraulics:** cold & dark, move the stick left and right.
  Expected: the ailerons do not move (they may droop).
- [ ] **Ailerons with hydraulics:** one engine running, move the stick left and right.
  Expected: the ailerons move, the correct one up and the other down.
- [ ] **Spoilers without hydraulics:** cold & dark, pull the speedbrake lever.
  Expected: the spoilers stay down.
- [ ] **Spoilers with hydraulics:** engines running, speedbrake lever out, then full stick left / right.
  Expected: spoilers extend with the lever; the outer panels also rise on the side of the roll (roll spoilers); the left inner panel opens as far as the right one.
- [ ] **Ailerons and speedbrake on the ground:** cold & dark, speedbrake lever out.
  Expected: the ailerons do not deflect up.

## 5.2 Electrical and lights (2.4)

- [ ] **Ground power:** parked, batteries on.
  Expected: EXT PWR shows no AVAIL until a GPU is requested (*Flight → Ground services* or `laminar/A333/ground/GPU_connect_toggle`); AVAIL appears after the request; the GPU disconnects when the aircraft starts to roll. Autostart "autoboard" connects it.
- [ ] **LAND L / LAND R:** switch each one separately.
  Expected: LAND L lights the left landing light and moves only the left switch, LAND R the right one. The nose light is not affected. The switches click.
- [ ] **LDG GEAR indicator:** check without electrical power, with power, in ANN LT TEST, and during gear retraction and extension.
  Expected: dark without power; all lights on in ANN LT TEST; each gear green when down and locked; red UNLK while a gear is in transit or not locked where the lever says.
- [ ] **Rudder trim knob:** turn it left and right.
  Expected: rudder trim changes; the ENG MODE selector is not affected. The knob itself does not move (no animation in the model).
- [ ] **MASTER WARN / MASTER CAUT:** press them.
  Expected: they click.

## 5.3 Sounds (2.4)

- [ ] **RETARD callout:** manual landing with autothrust on.
  Expected: "RETARD" from about 20 ft (10 ft with the autopilot engaged) until the thrust levers are at idle, then silence.
- [ ] **Overspeed:** accelerate above 350 kt at low altitude, and above Mach 0.82 at high altitude.
  Expected: the overspeed sound and the ECAM OVER SPEED warning both times; nothing between 330 and 350 kt.

## 5.4 ECAM and Lua fixes (2.2)

- [ ] **Quick start / autostart:** run the quick start.
  Expected: it completes; switches, systems and transponder are all set (before the fix it stopped after the switches step).
- [ ] **Chronometer:** start a cold & dark flight.
  Expected: the chrono starts in its cold & dark state.
- [ ] **ENG FIRE checklists:** trigger an engine fire (X-Plane failures) in flight, and ENG 2 FIRE on the ground.
  Expected: the ".IF FIRE AFTER 30S" line appears after 30 s; THR LEVERS IDLE checks both levers; the ENG 2 FIRE "AGENT 1 AFT 10S" countdown starts with the ENG 2 FIRE pushbutton; ENG 2 FIRE on the ground asks for ENG MASTER 1 OFF.
- [ ] **ECAM CLR / STS:** with several warnings, press CLR until the E/WD is empty.
  Expected: the STATUS page comes up automatically when the last warning is cleared (unless STATUS only has cancelled cautions / maintenance items).
