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
- Duplicated table keys (`{E1 = …, E1 = …}`) left one input of a condition empty, so it was always false: pitch trim ECAM logic (`ecam_fws210`, 3×) and the ENG 1/2 SHUT DOWN crossfeed valve lines (4×).
- Lighting: the battery state was read from `battery_on[0])` / `battery_on[1])` (stray parenthesis), which do not exist, so the DOME light logic never saw a battery on.
- Switches: the auto brake off command was looked up as `simCMD_auto_brakes_off` instead of `sim/flight_controls/brakes_off_auto` (unused so far).
- Sound: the aircraft's FMOD bank gates the RETARD callout on `sim/custom/xap/elec/dc_some_on`, a dataref of the plugin it was made for. X-Plane reported a sound bank issue (worded as a licence problem) on every load. `A333.sound` now creates it, 1 while the aircraft is electrically powered.
- ELEC EMER CONFIG (red, MASTER WARN + CRC) came up about 15 s after every engine shutdown on the ground with the generators off: its "engines out" inhibit only applies in flight. It is now inhibited on the ground, where the FWCs and ECAM would be unpowered on the real aircraft.
- AP OFF cavalry charge: MASTER WARN (or the instinctive disconnect P/B) pushed during the first 1.5 s put the light out but the aural kept going until a second push. The push is now kept and silences the aural once the 1.5 s minimum is over.
- SPEED BRK memo: the flight phase inhibit was never stored, so the memo also showed on the ground (phases 1, 8, 9, 10).
- A pre-commit/CI hook compiles every XLua script with LuaJIT (`tools/lua-compile-check.sh`). It catches errors `luacheck` misses that make XLua skip a whole module at load time, such as more than 200 file-level locals.
- `luacheck` now reports duplicated table keys (W314 is no longer ignored).

## 2.3 Hydraulics and controls

- The ENG 1 and ENG 2 hydraulic pump pushbuttons toggled a single generic X-Plane command. Each button now toggles its own pump: ENG 1 the green pump, ENG 2 the yellow pump.
- The aileron animation follows the hydraulically powered ailerons (acf wings 4/5) instead of an inner wing section without ailerons. Without hydraulic pressure the ailerons should no longer move.
- **A320 hydraulic layout** (acf and Lua):
  - ENG 1 pump → green, ENG 2 pump → yellow (A330: green+blue and green+yellow).
  - Bidirectional green ↔ yellow PTU, always armed. RAT → blue.
  - No green electric pump. Blue electric pump in AUTO runs when an engine runs and AC power is available. Yellow electric pump runs when its pushbutton is ON (off in the engines-running state).
  - Spoilers 1–5 G / Y / B / Y / G, right elevator Y+B, brakes G+Y, nose wheel steering Y, reversers REV 1 G / REV 2 Y.
  - The ENG 1 pump FAULT light showed the ENG 2 green pump fault; the A330's ENG 1 blue and ENG 2 green pumps no longer report faults.
  - ECAM flap status tested blue pressure instead of yellow.
- The spoiler animation follows the actual surface deflection instead of the speedbrake handle: inner panels the acf wing 0/1 speedbrakes, outer panels the wing 2/3 spoilers. Without hydraulic pressure they stay down, and the outer panels also move as roll spoilers. The left inner panel no longer stops at about 40° (a keyframe typo).
- Thrust reversers: X-Plane deployed them without hydraulic pressure. Reverse is now locked out (`reverse_lockout`) while the reverser's hydraulic system is below 1500 psi.
- The ailerons no longer deflect up with the speedbrake on the ground (acf `_ailn1_sbrk` / `_ailn2_sbrk` -35° → 0, an A330 setting). X-Plane applied that deflection even without hydraulic pressure.

## 2.4 Ground power, landing lights and cockpit sounds

- **Ground power (GPU):** EXT PWR showed AVAIL whenever the aircraft stood still, anywhere. A GPU now has to be connected first:
  - X-Plane *Flight → Ground services* ground power request (`sim/ground_ops/toggle_gpu_request`), or
  - the `laminar/A333/ground/GPU_connect_toggle` command (bindable to a key).
  - It can only be connected while parked and disconnects when the aircraft moves. The autostart "autoboard" sequence connects it.
- **Airbus aural alerts** (CRC, single chime, cavalry charge, C-chord, TCAS, MINIMUMS, ...) from the Laminar A330 bank, see 3.6.
- **MASTER WARN / MASTER CAUT pushbuttons** click when pressed.
- **BAT 2 switch** clicks like BAT 1. The click was tied to `sim/cockpit/electrical/battery_on`, which follows only the first battery; `sim/cockpit2/electrical/battery_on[1]` is added.
- **WING / ENG 1 / ENG 2 anti-ice, APU MASTER SW, APU START, APU BLEED and APU GEN pushbuttons** click like the battery switches.
- **TERR ON ND (both sides), BRAKE FAN and AUTO/BRK LO / MED / MAX pushbuttons** click like the battery switches, once per press.
- **PROBE/WINDOW HEAT, CAB FANS, ENG 1 / ENG 2 BLEED, PACK 1 / PACK 2 and CREW SUPPLY pushbuttons** click like the battery switches, once per press.
- **GPWS FLAP MODE / G/S MODE / SYS / TERR, EVAC COMMAND, SEC 1 / FAC 1 and ADIRS ADR 1-3 / IR 1-3 pushbuttons** click like the battery switches, once per press.
- **CARGO VENT, AFT ISOL VALVE and ELAC 2 / SEC 2 / FAC 2 pushbuttons** click like the battery switches, once per press.
- **BUS TIE, EXT PWR, GALY & CAB, COMMERCIAL and AC ESS FEED pushbuttons** click like the battery switches, once per press.
- **HOT AIR and the fuel panel pushbuttons (L1 / L2 / CTR L / CTR R / R1 / R2 pumps, X FEED, MODE SEL)** click like the battery switches, once per press.
- **HYD panel pushbuttons (ENG 1 / ENG 2 PUMP, BLUE / YELLOW ELEC PUMP, PTU)** click like the battery switches, once per press.
- **FIRE panel AGENT pushbuttons (ENG 1 AGENT 1 / 2, APU AGENT, ENG 2 AGENT 1 / 2)** click like the battery switches, once per press.
- **Misspelled X-Plane commands:** 27 clickable areas called commands that do not exist, so they did nothing:
  - both MCDUs: line select keys L2–L6 and R1–R6 (e.g. `sim/FMS/ls_12` instead of `ls_2l`), MCDU 2 key 9;
  - F/O baro STD, transponder CLR;
  - captain PFD brightness up/down, now `laminar/A333/buttons/capt_pfd_brightness_up` / `_dn` (display rheostat 0).
- **ECAM ELEC key** called a command that did not exist. The A320 has one ELEC key for the A330's EL/AC and EL/DC pages: it now shows the AC page, then the DC page, then returns to automatic (`laminar/A333/button/ecam/elec_mode`).
- Tooltips: the ECAM APU key was labelled "Eng", the two wiper knobs "Strobe Light Switch".
- **SEAT BELTS / NO SMOKING / STROBE / DOME / NAV & LOGO / EMER EXIT LT switches:** the up/down clickable areas sat on the labels around the lever, so the lever itself could not be clicked. They now cover the lever like the LAND switches (upper half up, lower half down).
- **DOME light switch** had no clickable area. It now has up/down areas like the STROBE switch (`laminar/A333/toggle_switch/dome_bright_up` / `_dn`, OFF / DIM / BRT).
- **Roll trim removed**, as the A320 has none (fly-by-wire). X-Plane's roll trim commands do nothing and the roll trim is held at zero. With roll trim the ailerons hardly moved: the fly-by-wire holds the bank, so the trim shifted the bank instead of deflecting the ailerons.
- **Tablet power button:** the on/off clickable area sat on the USB port below the button, so only the USB port switched the tablet. It now covers only the power button above it. The F/O tablet area was 4.5 cm inside the tablet body; it is now the mirror image of the captain one.
- **Tablet BRT / DIM buttons** (below the power and USB buttons, both tablets) step the AviTab brightness by 0.1, down to 0.1 (`laminar/A333/buttons/tablet_brightness_up` / `_dn`, writing `avitab/brightness`).
- Removed the red "Max. UP TRIM LIMITATION: 2.5°" placard on the pedestal in front of the thrust levers: its area of `fd_other.png` (used only by that placard) is painted the pedestal grey, RGB 70/81/90. Hiding the placard instead left a black spot, as the pedestal under it is unpainted.
- **VR:** new `A320_vrconfig.txt` (X-Plane logged it as missing): pilot and copilot seat teleport hotspots at the acf eye point, and VR knob/switch settings for 12 controls taken from the Laminar A330 where the command is the same.
- **Overhead FIRE panel** got clickable areas, placed on the model surface: ENG 1 / APU / ENG 2 FIRE P/B, the three TEST buttons and the five AGENT buttons. The FIRE P/B guards are not animated in the model, so one click opens the guard and pushes the button (`laminar/A333/fire/switches/engine1_fire_pb`, `engine2_fire_pb`, `apu_fire_pb`). Both ENG TEST buttons run the A330's common engine fire test.
- **Rudder trim knob:** its clickable area called the ENG MODE selector commands (CRANK / NORM / IGN START). It now calls `sim/flight_controls/rudder_trim_right` / `_left`. The knob itself has no animation or trim display in the model.
- **Parking brake** is released only with its handle. Holding X-Plane's regular brakes (`brakes_regular`) released it while the handle stayed at ON, and the A330 logic released it on `brakes_toggle_regular`. `brakes_toggle_max` is X-Plane's parking brake toggle and still switches it. The acf had "toe brakes release the parking brake" set (`_hyd_park_brake_toe`), so full pedals released it and the handle jumped and clicked; it is now off.
- **Gear lever** is locked down while an extended main gear is on the ground (weight on wheels), as on the real aircraft. A gear-up landing does not move it. Before, gear up on the ground moved the lever and lit the red UNLK lights. `sim/flight_controls/landing_gear_up` / `_toggle` are replaced, and a lever moved up by anything else (hardware lever, plugins) is put back down.
- **LDG GEAR indicator:** the green triangles followed the gear lever and the red UNLK the generic gear-unsafe annunciator, also without electrical power. Each gear now has its own lights (`laminar/A333/annun/gear/*`): green when that gear is down and locked, red UNLK when it is not locked in the position the lever selects. They are dark without electrical power and all lit in ANN LT TEST.
- **LAND L / LAND R** switch separately. Before, one clickable area toggled all landing lights and both switches moved together.
  - LAND L drives X-Plane landing light 0 (left lights), LAND R landing light 2 (right lights). Landing light 1 stays the nose taxi/T.O. light of the A330 logic.
  - For key bindings use *Landing Light L (LAND L) toggle* / *Landing Light R (LAND R) toggle* (`laminar/A333/switch/lighting/landing_light_L_toggle` / `_R_toggle`). X-Plane's own "Landing light 02" command is the nose light, not LAND R; LAND R is "Landing light 03".
- **Red button on each thrust lever** (A/THR instinctive disconnect) is clickable and clicks: it disconnects the autothrust (`laminar/A333/autopilot/a_thr_off_eng1` / `_eng2`, the A330's existing commands). The clickable area moves with the lever.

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

## 3.2 Hydraulics: A330 leftovers

The acf and pump logic follow the A320 (2.3), but parts of the A330 logic remain:
- The ECAM HYD page is the A330 drawing: it still shows an ENG 1 blue and an ENG 2 green pump (always off) and a green electric pump.
- The PTU, RAT MAN ON and BLUE PUMP OVRD pushbuttons are not in the model; the PTU is always in AUTO.
- Some ECAM hydraulic checklists keep A330 lines (e.g. "YELLOW ENG 2 PUMP OFF").
- The FCTL ECAM page and the unused `A333.controlSurface` power factors still use A330 surface assignments.

## 3.3 Spoilers and thrust reversers

- **Spoilers:** the model has two animated groups per wing (an inner panel and the outer panels on one hinge), while the flight model has five spoilers per wing.
- **Thrust reversers** use the A330 hydraulic assignment from the acf: REV 1 blue, REV 2 yellow (A320: green and yellow).

## 3.4 Cockpit buttons

See `docs/cockpit-inventory.md`.

- Some FCU buttons use X-Plane autopilot commands that only approximate the Airbus function (e.g. EXPED calls altitude hold, the HDG knob calls GPSS).
- The cockpit inventory lists about 60 Lua commands as having a model part but no clickable area. That match is by name only: checked by geometry, the DOME switch was the only animated 3D control without one (fixed). The rest are X-Plane commands used instead (e.g. APU, 3.5), panel graphics, or parts missing from the model. New 3D parts need the Blender source, which is not in this repository.

## 3.5 APU

The cockpit uses the X-Plane APU commands, which the Lua scripts wrap. Do not switch them to `laminar/A333/buttons/APU_master`: that command also requires the A330's separate APU battery, which this cockpit does not have.

## 3.6 Sounds

- The aircraft's own FMOD bank has no Airbus aural alerts. They come from the **Laminar A330 bank that ships with X-Plane 12** (`REQUIRES_BANK ../../Laminar Research/Airbus A330-300/fmod/Master Bank.bank` in `A320.snd`, event GUIDs in `GUIDs.txt`). Nothing of the A330 is copied into this repository.
  - Needs the default A330 at `Aircraft/Laminar Research/Airbus A330-300` and this aircraft directly in `Aircraft/`.
  - Covered: CRC and single chime, cavalry charge, C-chord, triple click, engine fire, cabin dong, CPDLC, HUNDRED ABOVE, MINIMUMS, WINDSHEAR, BANK ANGLE, PRIORITY LEFT/RIGHT, DUAL INPUT, all TCAS callouts.
- Not wired, because the datarefs that drive them do not exist in this aircraft: cabin call ding-dong, cockpit door buzzer, ELT tone.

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

`make pre_commit_tests`. Needs `pre-commit`, `luacheck` (e.g. `luarocks install luacheck`) and `luajit` in `PATH`.

### 4.2.2 Windows

Run `powershell -ExecutionPolicy Bypass -File tools\setup-windows.ps1` once. It installs Python, `pre-commit`, the standalone `luacheck.exe`, LuaJIT and the git hook for the current user. Then, in a new terminal, run `pre-commit run --all-files`.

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
- [ ] **A/THR disconnect button on the thrust levers:** in flight with A/THR engaged, click the red button on either lever.
  Expected: A/THR disconnects (FMA and the FCU A/THR light go off); the button clicks and can be clicked wherever the lever is.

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
