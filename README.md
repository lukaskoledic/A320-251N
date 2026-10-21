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
- Thrust reversers work as on the A320. They deploy only on the ground (a main gear compressed and the radio altimeter below 6 ft), with the engine running (N2 above 50%) and 1500 psi in the reverser's hydraulic system. Otherwise reverse is locked out (`reverse_lockout`): the lever in the reverse range gives idle and the reverser stays stowed. Before, X-Plane let them open in flight and without hydraulics. A reverser that is out can always be stowed (no auto-stow), unless its hydraulic system has no pressure.
- The ailerons no longer deflect up with the speedbrake on the ground (acf `_ailn1_sbrk` / `_ailn2_sbrk` -35° → 0, an A330 setting). X-Plane applied that deflection even without hydraulic pressure.
- **SEC 3 pushbutton** (FLT CTL panel, F/O side): the A330 base has only two SECs, so the A320's SEC 3 button had no function. It now has its own dataref and command (`laminar/A333/buttons/fcc_sec3_pos`, `laminar/A333/buttons/fcc/sec3_toggle`), an OFF light, a click sound, and it is switched on by the autostart and in the ready-to-fly state. SEC 1 and SEC 3 both off inhibit the speedbrakes (see the flight control computers entry). The F/O-side OFF lights (ELAC 2, SEC 2, FAC 2) were driven by the button position and so were lit with the computer ON; they now follow the annunciators like the captain side.
- **ECAM UPPER / LOWER DISPLAY knobs** (beside the ECAM control panel keys) had no clickable area and did not turn. Drag with the left mouse button (right brighter, left dimmer; 5 cm for the whole range) or use the mouse wheel, 0.05 per step (`laminar/A333/ecam/upper_display_knob` / `lower_display_knob`, 0 OFF .. 1; commands for hardware: `laminar/A333/knobs/ecam_upper_brt_up` / `_dn`, `ecam_lower_brt_up` / `_dn`). The knob and its white index line turn 300° (`objects/FDButtons.obj`, `objects/FDMain.obj`). `A333.lighting` sets what the display units show, as on the A320:
  - A DU that is OFF is dark: `Cockpit.obj` covers it with a black copy of the screen (`laminar/A333/ecam/upper_du_off`, `lower_du_off`).
  - With the upper DU OFF the EWD goes to the lower DU (a copy of the lower screen textured with the EWD's panel area, `laminar/A333/ecam/ewd_on_lower`); the SD is then only on an ND through ECAM/ND XFR.
  - The EWD and SD pictures take their brightness from the DU they are on (`instrument_brightness_ratio[2]` / `[3]`); the SD on an ND (ECAM/ND XFR) takes that ND's brightness, so it also works with the lower DU OFF.
- **ECAM control panel keys** (ENG ... F/CTL, ALL, CLR, STS, RCL, T.O CONFIG, EMER CANC) go in when pressed (`objects/FDButtons.obj`, labels in `objects/FDMain.obj`). Their lights were always on (static geometry); now they follow the ECAM. A page key is lit while its page is shown because it was selected or because of a failure, not for the automatic flight phase pages; pressing it again goes back to automatic. CLR lights when there is something to clear, STS with the status page. ELEC calls the ELEC page (the A330 had an AC and a DC page and two keys).
- **Fuel system like the A320neo's** (`A333.systems` `A333_fuel_system`, `A333.annunciators_3`, `A320.acf`, ECAM). It was the A330's: trim tank transfer, aux tanks, standby pumps, and centre tank pumps feeding through X-Plane's transfer pumps.
  - Tanks (acf): left / right inner cell 5436 kg, centre 6476 kg, left / right outer cell 691 kg; 18 730 kg in all, was 27 200 kg with the A330's aux and trim tanks.
  - L TK PUMPS 1, 2 / R TK PUMPS 1, 2 run their own tank's pumps. The middle two buttons were crossed: L TK 2 ran the right tank, R TK 1 the left. The engines feed from the inner cells; X FEED connects both sides.
  - Centre tank: L / R XFR move its fuel into their wing tank; they need that wing's pumps running (jet pumps). MODE SEL (it drove the A330 trim tank transfer) AUTO transfers with the slats retracted while the wing tank is underfull (from 250 kg below full until full); MAN transfers while XFR is on, until the wing tank is full. About 60 kg/min per side.
  - Outer cells: their transfer valves open when the inner cell reaches 750 kg and stay open until the outer cell is refuelled (about 100 kg/min).
  - Lights: wing pump FAULT with no pressure (empty inner cell), OFF when off. XFR FAULT with more than 250 kg in the centre tank and less than 5000 kg in its wing tank. MODE SEL FAULT likewise in AUTO; MAN when pressed.
  - ECAM: wing tank low level at 750 kg (was 1100). The pump low-pressure and both-pumps-fault inputs work: they tested a pressure that is never below zero, and the right side read the centre tank. The FUEL page lost the A330's standby pumps, trim tank (quantity, box, temperature, ISOL valve, transfer arrows) and the second wing quantity. Wing quantities are amber below 750 kg; the outer cells show where the aux tanks were; the centre tank shows its XFR jet pumps (LO only when that wing's pumps are off, as they drive them) and transfer arrows.
- **Fire panel TEST pushbuttons** (ENG 1, APU, ENG 2) go in while held (`objects/FDButtons.obj`; `laminar/A333/fire/engine1_test_on` / `engine2_test_on`, `fire/buttons/apu_test_pos`).
- **Overhead HYD panel like the A320's** (`A333.switches`, `A333.annunciators_2`).
  - PTU pushbutton: it was wired to the A330's green electric pump, which the A320 does not have. AUTO arms the PTU and OFF switches it off. It is inhibited during the first engine start (on the ground, parking brake set, one engine running). FAULT for a green or yellow reservoir fault or a PTU failure.
  - RAT MAN ON: a guarded pushbutton. Click the guard to open or close it; it swings open on its aft hinge. With the guard open, the button (momentary) deploys the RAT. The RAT also deploys by itself with AC BUS 1 and 2 lost in flight above 100 kt. Neither makes a sound. X-Plane's own RAT deployment on a hydraulic loss (e.g. the blue pump off on the ground) is undone; on the A320 the RAT deploys only for those two reasons.
  - YELLOW ELEC PUMP: its ON light was driven by the A330 OFF light, so it showed ON with the pump off. It now shows the pushbutton selected ON. On the HYD page the pump's triangle is white when it is selected OFF (its normal state), amber when selected ON but not running, and green while running.
  - BLUE ELEC PUMP is guarded too: the guard opens and closes when clicked (no sound), and the pushbutton works only with it open (the autostart opens it).
  - FAULT lights: ENG 1 / ENG 2 PUMP and BLUE / YELLOW ELEC PUMP also show their reservoir's low level, LO AIR PRESS and overheat; with the pushbutton OFF only the overheat stays. The electric pumps also show low pressure while they run.
- **ECAM HYD page is the A320's** (`A320.acf`, `A333.systems`). It was the A330's: four columns with a second green column for ENG 2, a green electric pump, a blue ENG 1 pump and fire valve, and the RAT on green.
  - GREEN: ENG 1 pump, fire valve, reservoir.
  - BLUE: the electric pump in the pump box with ELEC beside it, no fire valve, and the RAT with its RPM.
  - YELLOW: ENG 2 pump, fire valve, the electric pump (ELEC arrow), reservoir.
  - PTU between green and yellow (`ptu.png`, `laminar/A333/ecam/hyd/ptu_enum`). A green arrow shows the direction of transfer when only one side has its own pump; the PTU is amber with neither system pressurised.
  - Engine numbers 1 / 2 beside their pumps. The yellow electric pump (ELEC with a mirrored arrow) is right of the yellow line; it overlapped the RAT label.
  - Reservoirs: amber LO AIR / PRESS and OVHT beside each one, with ECAM cautions HYD G (B) (Y) RSVR LO AIR PR / RSVR OVHT. X-Plane models neither, so `A333.systems` does. HP bleed air (any duct) keeps the reservoirs pressurised; without it the pressure leaks away in about two hours. A pump running with under 25% fluid (e.g. X-Plane's hydraulic leak failure) heats its reservoir to OVHT within a few minutes.
- **Overhead ELEC panel like the A320's** (`A333.switches`, `A333.annunciators_2`, new `A333.elec`).
  - IDG 1 / IDG 2: guarded pushbuttons. The guards were static and the pushbuttons had no clickable area. Click a guard to open or close it; it swings open on its aft hinge like the BLUE ELEC PUMP guard, no sound (`laminar/A333/buttons/elec/idg1_guard_toggle` / `idg2`, `.../idg1_guard_pos`). With the guard open the pushbutton disconnects the IDG, only with its engine turning (N2 above 14%); it cannot be reconnected in flight (*Fix all systems* reconnects it). The IDG FAULT light was the generator failure; it now comes on with an IDG oil overheat (above 185 °C, engine turning), and goes off once the IDG is disconnected. IDG oil temperature follows the generator load against the 575 A generator (it used 333 A and reached 185 °C at a normal load).
  - GEN 1 / GEN 2: the pushbutton handlers wrote a misspelt variable (`simDR_simDR_generator1`), so the buttons only worked through X-Plane's own toggle. GEN FAULT: pushbutton ON, ENG MASTER ON, engine at idle, generator not supplying (for 3 s), or a voltage protection trip. Before, it was also lit with the engine shut down.
  - GALY & CAB and COMMERCIAL now switch electrical loads (`plugin_bus_load_amps` on AC 1 and AC 2: galleys 40 A, cabin 15 A, commercial 10 A per bus). COMMERCIAL OFF switches off all of them, GALY & CAB OFF the galleys and the cabin. In AUTO the galleys are shed in flight with only one generator, and on the ground with only one engine generator and neither APU GEN nor EXT PWR (`laminar/A333/elec/galley_shed`, GALLEY SHED memo). GALY & CAB FAULT (a new legend on the pushbutton, copied from the GEN FAULT legend): a generator above its rated load (100 % on the ECAM).
  - BAT 1 / BAT 2 voltmeters: both showed one A330 display (BAT 1, BAT 2 or APU BAT chosen by a selector the A320 does not have). The BAT 2 display now has its own panel texture area (`Cockpit.obj` UVs, `A320.acf` instruments), and each shows its own battery all the time.
  - EMER ELEC PWR panel: it had no clickable areas and no lights. New legends on the pushbuttons (white OFF on GEN 1 LINE, red FAULT on RAT & EMER GEN, from the legend texture), clickable areas in `Cockpit.obj`, and the guards of EMER GEN TEST and MAN ON swing open on their aft hinge (the panel is tilted, so they turn about its own axis); the pushbuttons go in while pressed.
    - GEN 1 LINE: OFF opens the generator 1 line contactor (`laminar/A333/buttons/elec/gen1_line`, 0 = OFF): generator 1 keeps running with GEN 1 ON but is off the line, and AC 1 comes from GEN 2 through the bus tie. The GEN 1 / GEN 2 OFF lights now follow the pushbuttons, and the GEN pushbuttons keep their own position.
    - EMER GEN TEST (guarded, held): with the blue hydraulics pressurised the emergency generator takes AC ESS and DC ESS (through the ESS TR), otherwise the static inverter; the ECAM ELEC page comes up for the test and goes back afterwards.
    - RAT & EMER GEN MAN ON (guarded): deploys the RAT, like RAT MAN ON. FAULT (red): the emergency generator not supplying with AC 1 and AC 2 lost, in flight.
  - ECAM cautions ELEC IDG 1 (2) OIL OVHT and ELEC GEN 1 (2) FAULT with their procedures. `A333.ecam_fws100` declared GEN 1 LINE CNTOR OFF twice and never GEN 2's.
- **Overhead GPWS panel like the A320's** (`A333.gpws`, `A333.switches`, `A333.annunciators_2`, ECAM). The GPWS script did not look at the pushbuttons at all.
  - SYS OFF inhibits the basic modes 1 to 5 (SINK RATE, PULL UP, TOO LOW GEAR / FLAPS / TERRAIN, GLIDESLOPE); the bank angle callout stays.
  - G/S MODE OFF inhibits GLIDESLOPE; FLAP MODE OFF inhibits TOO LOW FLAPS (memo GPWS FLAP MODE OFF).
  - LDG FLAP 3 had no clickable area and its ON legend was always lit. It now switches (`laminar/A333/buttons/gpws/ldg_flap3_toggle`, `ldg_flap3_status`), clicks, lights ON, makes CONF 3 the landing configuration for TOO LOW FLAPS and shows the GPWS FLAP 3 memo (it followed the A330 flap lever logic). Before, CONF 3 always counted as landing flaps; now it is FULL, CONF 3 only with LDG FLAP 3 ON.
  - TERR OFF inhibits the terrain functions (TAD / TCF), which this GPWS does not have, so it only switches its lights.
  - FAULT legends on TERR and SYS (new, from the GEN FAULT legend). SYS FAULT: X-Plane's GPWS failed annunciator; TERR FAULT: the same, or no IR position in flight. Not with the pushbutton OFF. ECAM cautions NAV GPWS FAULT (-GPWS SYS OFF) and NAV GPWS TERR DET FAULT (-GPWS TERR OFF).
- **Overhead RCDR panel like the A320's** (`A333.switches`, `Cockpit.obj`, `A320.snd`). None of its pushbuttons had a clickable area; GND CTL could only be switched on, and its ON light was lit only with the engines shut down.
  - GND CTL: alternate action, ON light while ON (`laminar/A333/buttons/rcdr/ground_control_push`). ON: the CVR and DFDR are energized on the ground too. AUTO: they run in flight, with an engine running, for the first 5 minutes after the aircraft is powered and for 5 minutes after the last engine shutdown (`laminar/A333/rcdr/energized`; `laminar/A333/buttons/rcdr/active_mode` 1 GND CTL ON, 2 running in AUTO, 0 off).
  - CVR ERASE: held for 2 s on the ground with the parking brake set and the recorders energized erases the CVR (`laminar/A333/rcdr/cvr_erased`, until the next flight).
  - CVR TEST: held under the same conditions, the test tone is on (`laminar/A333/rcdr/cvr_test_tone`). The sound banks have no 600 Hz test tone, so it is not heard.
  - All three click. Not animated.
- **Overhead ENG panel** (new `A333.engpanel`, `objects/FDButtons.obj`, `objects/FDMain.obj`, `Cockpit.obj`, `A320.snd`). MAN START 1 / 2 and N1 MODE 1 / 2 had no function, no clickable area and no lights.
  - The N1 MODE pushbuttons had a hole in the panel where the MAN START ones have their raised bezel; the MAN START 1 bezel (68 triangles of the `FDMain.obj` panel mesh) is copied to both N1 MODE positions.
  - All four are guarded: the guards (the IDG guard mesh) swing open on their aft hinge, no sound (`laminar/A333/buttons/eng/<name>_guard_toggle`, `<name>_guard_pos`); with the guard open the pushbutton goes in, clicks and switches ON / OFF with a white ON light (new legend; `laminar/A333/buttons/eng/<name>_toggle`, state `laminar/A333/eng/<name>`), names `man_start1`, `man_start2`, `n1_mode1`, `n1_mode2`.
  - MAN START ON with ENG MODE IGN/START (or CRANK) and the ENG MASTER OFF: the start valve opens and the starter motors the engine dry, without fuel or ignition (`laminar/A333/eng/dry_motoring1` / `2`): that engine's firewall (LP) valve is held closed (`sim/cockpit2/fuel/firewall_closed_left` / `_right`) while X-Plane's starter runs. ENG MASTER ON opens the fuel and the start goes on. Verified live on engine 2: N2 rose from 12 % to 31 % with no fuel, then it lit up and ran at idle after ENG MASTER ON. The starter needs bleed air on that side (APU bleed or X BLEED open), as on the aircraft.
  - N1 MODE ON (IAE): the engine is in N1 rated mode. The A/THR is not available while an engine is in N1 mode: it disconnects, and neither the A/THR pushbutton nor FLX / TOGA arms it (`A333.autopilot`; X-Plane's own TOGA engagement is undone before the flight model and the A/THR light follows N1 MODE), so its light no longer flashes on for a moment (verified live with the pushbutton and TOGA). The EWD keeps its EPR indications.
- **Overhead VENTILATION panel** (`A333.switches`, `A333.annunciators`, `objects/FDButtons.obj`, `Cockpit.obj`, ECAM). Only CAB FANS had a clickable area.
  - BLOWER had no function, and its OVRD light was driven by EXTRACT. It now has its own pushbutton (`laminar/A333/buttons/ventilation_blower_ovrd_tog`, `ventilation_blower_ovrd_pos`: 1 AUTO, 0 OVRD) and OVRD light.
  - BLOWER and EXTRACT are clickable and click. EXTRACT already switched AUTO / OVRD, but the ECAM read it the wrong way round (OVRD with the pushbutton in AUTO).
  - FAULT legends (new, from the GEN FAULT legend) on BLOWER and EXTRACT: lit with avionics smoke (X-Plane's cockpit / avionics smoke failure), as on the A320; ANN LT TEST lights them.
  - CAB FANS was already working: OFF stops the cabin fans (X-Plane fan setting) and lights OFF.
- **Overhead CARGO SMOKE panel** (`A333.fire`, `A333.annunciators_3`, `objects/FDButtons.obj`, `Cockpit.obj`, `A320.snd`). None of its pushbuttons had a clickable area.
  - TEST goes in, clicks and runs the existing smoke detection test: held for 3 s it lights SMOKE and DISCH, brings up FWD / AFT CARGO SMOKE with MASTER WARN and closes the cargo isolation valves (see CARGO VENT).
  - FWD / AFT DISCH are guarded: the red guards (the EMER ELEC PWR MAN ON guard mesh, mirrored on this side) swing open on their aft hinge, no sound (`laminar/A333/fire/buttons/cargo_fwd_guard_toggle`, `cargo_aft_guard_toggle`). With the guard open the pushbutton goes in, clicks and discharges the cargo bottle into that compartment (`laminar/A333/fire/buttons/cargo_fwd_disch`, `cargo_aft_disch`): its DISCH light comes on. The A320 has one bottle for both compartments, so the second DISCH does nothing (`laminar/A333/fire/status/cargo_bottle_full`). *Fix all systems* refills it.
  - There is no cargo fire in the simulation; the SMOKE lights and warnings come only from the test.
  - Both SMOKE / DISCH indicators were labelled FWD on the panel texture; the right one (the aft compartment) now reads AFT (`objects/fd_main.png` and `fd_main_LIT.png`, made from the panel's own letters).
- **Overhead CARGO VENT panel** (`A333.annunciators`, `objects/FDButtons.obj`). The two pushbuttons (FWD and AFT ISOL VALVE; they drive the A330's cargo isolation valve datarefs) only switched their OFF lights.
  - AUTO opens the cargo inlet / outlet isolation valves, OFF closes them (3 s travel; `laminar/A333/cargo/fwd_isol_valve`, `aft_isol_valve`). The aft extraction fan runs with the aft valves open (`laminar/A333/cargo/aft_extract_fan`).
  - Cargo smoke closes the valves and stops the fan; there is no cargo fire in the simulation, so the CARGO SMOKE TEST does it, as on the aircraft.
  - FAULT legends (new, from the GEN FAULT legend): a valve not where it is commanded after 10 s; lit in ANN LT TEST. The ECAM COND page is still the A330's (cargo temperature), without the A320's cargo valve symbols.
- **Overhead WIPER panels** (`A333.switches`, `objects/FDButtons.obj`, `Cockpit.obj`, `A320.snd`).
  - WIPER selectors (OFF / SLOW / FAST) were already working: they turn, run the wipers at X-Plane's 50 % / 100 % speed and park them when OFF.
  - RAIN RPLNT had no clickable area and no function (the A330 base marked it deactivated). Both now go in while pressed and click (`laminar/A333/buttons/misc/rain_repellent_capt`, `_fo`). One push sprays repellent on that windshield, which then works for 2 minutes (X-Plane `rain_repellent_switch[0]` / `[1]`); inhibited on the ground with both engines stopped.
- **Overhead CALLS panel** (`A333.switches`, `objects/FDButtons.obj`, `Cockpit.obj`, `A320.snd`). Only EMER had a clickable area.
  - MECH, ALL, FWD, AFT are clickable, go in while pressed and click (`laminar/A333/buttons/call/mech_push`, `all_push`, `fwd_push`, `aft_push`; `..._pos`). On the aircraft MECH sounds the ground crew horn in the nose gear bay and ALL / FWD / AFT chime the cabin attendants; the cabin and the ground crew are not simulated and the sound banks have neither sound, so in the cockpit they only click, as in the real cockpit.
  - EMER is guarded: the guard (the IDG guard mesh) swings open on its aft hinge, no sound (`laminar/A333/buttons/call/emer_guard_toggle`, `emer_guard_pos`), and the pushbutton works only with it open. It stays in while ON; ON and CALL flash until it is pressed again.
- **Overhead OXYGEN panel like the A320's** (`A333.switches`, `Cockpit.obj`, `A320.snd`). It has MASK MAN ON (red guard), the PASSENGER SYS ON light and CREW SUPPLY.
  - MASK MAN ON had no clickable area. Its red guard (the EMER ELEC PWR MAN ON guard mesh) now swings open on its aft hinge when clicked, no sound (`laminar/A333/buttons/oxy/mask_guard_toggle`, `mask_guard_pos`); with it open the pushbutton goes in, clicks and drops the passenger masks (`laminar/A333/buttons/oxy/mask_man_on`, `sim/oxy/passenger_o2_on`). PASSENGER SYS ON is a light, not a pushbutton.
  - AUTO (guard closed): the masks drop by themselves above 14000 ft cabin altitude.
  - PASSENGER SYS ON is lit while the passenger oxygen is on (X-Plane's `rel_pass_o2_on`; *Fix all systems* resets it, as TMR RESET on the maintenance panel would).
  - CREW SUPPLY was already working: OFF closes the crew oxygen valve (`sim/oxy/crew_valve_toggle`) and lights OFF.
- **Overhead EVAC panel like the A320's** (`A333.switches`, `objects/FDButtons.obj`, `Cockpit.obj`). Only COMMAND had a clickable area.
  - COMMAND is guarded: the guard (the IDG guard mesh) swings open on its aft hinge, no sound (`laminar/A333/buttons/evac_guard_toggle`, `evac_guard_pos`), and the pushbutton works only with it open. It stays in while ON. ON lights ON, flashes EVAC and turns the horn on (`laminar/A333/sounds/evac_horn_on`); OFF now also stops the horn.
  - HORN SHUT OFF goes in while pressed and silences the horn (`laminar/A333/buttons/evac_horn_off_push`).
  - CAPT & PURS / CAPT: the toggle lever is clickable and moves (20° forward for CAPT & PURS, 20° aft for CAPT, about a pivot behind the panel so the stem stays in the slot of its bezel; `laminar/A333/buttons/evac_capt_purs_toggle`, `laminar/A333/switches/evac_capt_purs_anim`). The cabin (purser) side is not modelled, so it only moves.
  - HORN SHUT OFF and the lever click. The sound banks have no evacuation horn, so the horn itself is not heard.
- **ECAM ELEC page is the A320's** (`A320.acf` group `ELEC A320`, images in `cockpit_3d/generic/ECAM SECONDARY/ELEC_A320`, logic in `A333.elec`, `laminar/A333/ecam/elec320/*`). It was the A330's two pages: AC (with EXT A / EXT B, APU TR and three cross bars) and DC (with APU BAT and DC APU). One page now shows, as on the A320:
  - BAT 1 and BAT 2 (V, A) either side of DC BAT, with a green arrow to the battery while it charges and an amber arrow to DC BAT while it discharges; OFF with the battery switched off.
  - DC 1, DC ESS, DC 2. DC BAT is fed from DC 1 (from DC 2 when TR 1 is lost) or the batteries; DC ESS from DC BAT, or from the ESS TR.
  - TR 1, ESS TR, EMER GEN, TR 2 (V, A / V, HZ). The ESS TR supplies DC ESS when TR 1 or TR 2 is lost; EMER GEN runs with the RAT out above 100 kt and AC 1 and AC 2 lost, otherwise the STAT INV takes AC ESS in flight, with AC ESS and DC ESS SHED.
  - AC 1, AC ESS, AC 2. AC ESS from AC 1, AC 2 with AC ESS FEED ALTN, or EMER GEN.
  - GEN 1, APU GEN (with the APU MASTER SW), EXT PWR (with ground power available), GEN 2 (load, V, HZ), with the bus tie line showing which source feeds which AC bus (own generator, then EXT PWR, then APU, then the other generator). Labels amber when a generator is not supplying, OFF with its pushbutton off; values amber out of limits.
  - IDG 1 / IDG 2 oil temperature (amber from 185 °C) and DISC, and GALLEY SHED.
  - The A330 AC and DC page groups are kept in the acf but never shown; the ECAM shows the ELEC page for both of the A330 page numbers.
  - The labels are drawn with B612 Mono (X-Plane's Airbus cockpit font); the values use the A330's LED digit instruments.
- **ADIRS like the A320's** (new `A333.adirs`). The A330 code aligned IR 1 / 2 in a fixed 60 s, treated ATT like NAV, left the ADR on with the selector at OFF, and ignored ADIRU 3.
  - Mode selectors: OFF switches the whole ADIRU off (ADR and IR). NAV aligns in 5 minutes at the equator up to 10 minutes from 60° latitude. ATT gives attitude after 20 s. NAV → ATT keeps the IR; ATT → NAV realigns, on the ground only. A flight started with the ADIRS on starts aligned.
  - Power: ADIRU 1 and 3 on AC ESS, ADIRU 2 on AC 2, with battery backup (ADIRU 2 for 5 minutes, on the ground). ON BAT lights on batteries and for 5 s when an ADIRU starts.
  - Lights: OFF lights follow the pushbuttons. FAULT lights come on when an ADIRU is selected on but has no power; ADR 3 / IR 3 FAULT now work too.
  - SWITCHING panel: ATT HDG and AIR DATA selectors (CAPT 3 / NORM / F/O 3) are clickable, turn and click (`laminar/A333/switching/att_hdg`, `air_data`; -1 CAPT 3, 0 NORM, 1 F/O 3). Their white index line (`objects/FDMain.obj`) now turns with the knob; before, it stayed at NORM. They put IR 3 / ADR 3 on one side. The captain's displays use IR 1 / ADR 1, the F/O's IR 2 / ADR 2. A side without a source loses it through X-Plane's failures, which `A333.adirs` now owns: `rel_g_arthorz(_2)`, `rel_adc_comp(_2)`.
  - SWITCHING panel: EIS DMC (CAPT 3 / NORM / F/O 3) and ECAM/ND XFR (CAPT / NORM / F/O) were static. They now turn with their index lines, are clickable and click (`laminar/A333/switching/eis_dmc`, `ecam_nd`; -1 / 0 / 1; commands `laminar/A333/knobs/switching/eis_dmc_left` / `_right`, `ecam_nd_left` / `_right`). ECAM/ND XFR shows the SD (lower ECAM) on the CAPT or F/O ND: `Cockpit.obj` has a copy of each ND screen a little in front of it, shown by the selector, whose texture is the SD's area of the panel, so it shows whatever the SD shows, at the ND's brightness, also with the lower DU OFF. EIS DMC only moves: the DMCs are not modelled and do not fail.
  - PFD: red ATT (with HDG) when a side's IR source is lost; the horizon, flight director, V/S and heading scale disappear. Red SPD and ALT when its ADR source is lost; the speed and altitude scales disappear.
  - Control laws (in flight): 2 ADRs or 2 IRs lost → ALTN, 3 ADRs → ALTN 2, 3 IRs → direct.
  - ECAM: NAV ADR 1(2)(3) FAULT, ADR 1+2 / 1+3 / 2+3 / 1+2+3 FAULT, NAV IR 1(2)(3) FAULT, IR 1+2 / 1+3 / 2+3 FAULT. Their actions (switching, P/B OFF) disappear once done. The memo shows IRS IN ALIGN > 7 MN … 1 MN while aligning.
  - ALIGN lights on the IR pushbuttons, in the OFF legend's place; the texture's ALIGN legend was unused. Steady while an IR aligns, flashing on an alignment fault.
  - Alignment faults: the aircraft moving faster than about 2 kt during a NAV alignment stops it; set the selector OFF and back to NAV to restart. A NAV alignment also needs the present position: the FROM/TO entered on the MCDU INIT page, read from the MCDU screens because X-Plane's FMS has no IRS INIT. Without it the alignment does not finish, and ALIGN flashes after 10 minutes. The memo then shows IRS IN ALIGN.
  - Not modelled: the ADIRS ground horn. Neither this aircraft's FMOD banks nor X-Plane's A330 have a horn sound, and adding one needs FMOD Studio.
- **Tablet buttons move.** On both tablets the power, BRT and DIM buttons go in when pressed. They were cut out of the tablet mesh (`objects/FDOther.obj`) and have exact click areas (`Cockpit.obj`; the old ones sat up to 9 mm off the buttons). Each tablet has its own commands (`laminar/A333/buttons/tablet_capt|fo_power|brt|dim`), but there is only one AviTab, so power and brightness are shared. The other three bezel buttons have no function and stay still.
- **MCDU keys move.** On both MCDUs every key with a function goes in 0.8 mm while pressed (`objects/FDMain.obj`): the letters, numbers, line select keys, page keys (INIT too), slew keys, CLR, OVFY, SP, and BRT / DIM. This covers 136 keys plus BRT / DIM. X-Plane's FMS commands are wrapped in `A333.lighting` to set `laminar/A333/buttons/mcdu1|2/<key>`, so keyboard bindings move the keys too. Keys without a function in this aircraft (SEC F-PLN, ATC COMM, the blank key) have no click area and stay still.
- **MCDU BRT / DIM keys** (both MCDUs) now work. Each press is one step; held down, they keep changing the brightness, down to a minimum, not fully dark. The keys go in when pressed (`objects/FDMain.obj`) and have exact click areas (`Cockpit.obj`). They use the existing `laminar/A333/buttons/fms1|2_brightness_up|dn` commands; `laminar/A333/buttons/fms1|2_brt|dim_pos` are the key positions.
- **MCDU scratchpad line** (`objects/FMS.obj`): both MCDU screens cut off the bottom 12% of X-Plane's MCDU image. Only the top half of the scratchpad line was visible, so an I looked like a T. The screens now show the whole image down to the bottom line.
- **Tiller click areas** (`Cockpit.obj`): the PEDALS DISC button's click area floated 2 cm above the button and did not turn with the tiller, and the tiller's drag area lay over the button, so the button had to be clicked beside it. Both now use the real shapes. The tiller drag area is the tiller handle at neutral, so dragging stays left / right. The button click area turns with the tiller and sits just above the button.
- **RUD TRIM RESET pushbutton** (pedestal) now works. It is clickable, goes in when pressed and clicks. The rudder trim runs back to zero at the normal trim rate, as on the aircraft, instead of jumping; X-Plane's rudder trim center command does the same. Turning the knob stops the reset, and it needs a FAC.
- **Flight control computers** (FLT CTL panels, `A333.fctl`): ELAC 1/2, SEC 1/2/3 and FAC 1/2 now work like the A320's. The A330 base had PRIM/SEC buttons that only lit their OFF lights. X-Plane flies the surfaces (Airbus fly-by-wire), so a computer switched off is modelled with X-Plane's control laws and surface failures. These are set only by this script and cleared only if it set them, so failures from X-Plane's failure menu are left alone.
  - ELAC 1 + 2 off: the ailerons go to damping mode (held at neutral), pitch is by the SECs and roll by the spoilers only. The law becomes ALTN, roll direct.
  - SEC 1 off: spoilers 3 + 4 stay retracted. SEC 2 off: spoiler 5. SEC 3 off: spoilers 1 (+2), which X-Plane can only freeze, so this waits until they are retracted. SEC 1 + 3 off: no speedbrakes. All three SECs off: ALTN law.
  - FAC 1 + 2 off: no yaw damper and no rudder trim (the knob turns but does not trim), ALTN law.
  - ELAC 1 + 2 and SEC 1 + 2 off: mechanical backup, with no pitch from the sidesticks (pitch trim wheel and rudder only) and direct law. The elevators are held at neutral. X-Plane's no-authority failures alone still moved them with the sidestick.
  - ALTN law with the landing gear down becomes direct law. Outside normal law the autopilot disconnects and cannot be engaged.
  - ECAM: F/CTL ELAC 1(2), SEC 1(2)(3), FAC 1(2) and FAC 1+2 FAULT, ALTN LAW and DIRECT LAW, with their procedures.
  - ELAC 1 got its own pushbutton (`laminar/A333/buttons/fcc_elac1_pos`, `fcc/elac1_toggle`): its OFF light, a click sound, autostart. That button used to toggle X-Plane's yaw damper; on the A320 the yaw damper belongs to the FACs.
  - The A330 dataref names are kept: PRIM 2 is ELAC 2, PRIM 1 / PRIM 3 are FAC 1 / FAC 2.
  - Spoiler 5 has its own animation (`objects/Fuselage.obj`, X-Plane's roll spoiler 2 group), so a SEC 2 failure is visible on the wing.
  - Power: a computer works only with its bus powered. ELAC 1 and SEC 1 are on DC ESS; ELAC 2, SEC 2 and SEC 3 on DC 2; FAC 1 on AC ESS + DC ESS; FAC 2 on AC 2 + DC 2. The hot-bus backups are not modelled.
  - FAULT lights (amber, `objects/FDButtons.obj`): on while the pushbutton is ON but the computer does not work, for example with no power. They also come on in the annunciator light test.
  - Rudder travel limiter (FACs): 25° up to 160 kt, down to 3.4° at 380 kt, applied to X-Plane's rudder travel. With both FACs lost it stays where it was; full travel comes back with the slats out. The F/CTL page limit marks follow it.
  - PFD:
    - The alternate law attitude marks now also show in ALTN law. The A330 code took law 1 for direct law; X-Plane's values are 0 normal, 1 ALTN, 2 ALTN 2, 3 direct.
    - The alpha prot band is shown only in normal law.
    - Without a FAC the characteristic speeds disappear (VLS, alpha prot / max, S, F, green dot, VFE next, VMAX) and a red SPD LIM flag shows.
    - USE MAN PITCH TRIM (amber) shows in direct law; MAN PITCH TRIM ONLY (red) in mechanical backup.
  - F/CTL page: ELAC 1 2 and SEC 1 2 3 (was PRIM 1 2 3, SEC 1 2), amber when a computer does not work. It shows five spoilers per wing (was six), amber when the spoiler's hydraulic system or SEC is lost (1+2 SEC 3, 3+4 SEC 1, 5 SEC 2; hydraulics G Y B Y G). Ailerons are amber without an ELAC, elevators amber in mechanical backup. The hydraulic letters are the A320's: L AIL B G, R AIL G B, L ELEV B G, R ELEV Y B (was G Y), PITCH TRIM G Y (was B Y), RUD G B Y. The A330's outer aileron boxes and second pointers and the spoilers' G B Y box are gone. Before that, both aileron pointers per side showed the A320's single aileron; the A330's outer-aileron pointer read a wing with no aileron, so it moved with the sidestick even with the ailerons held at neutral.
- **Speedbrake inhibition** as on the A320 (`A333.switches`): the speedbrakes retract and cannot be extended with flaps FULL, a thrust lever above MCT (FADEC in the TOGA range, e.g. a go-around), alpha floor / alpha protection (X-Plane's Airbus low-speed condition), an elevator fault or SEC 1 and SEC 3 both off. The A330 logic for this (`A333.controlSurface`) only drove animation values that X-Plane overwrites. On the aircraft the lever stays out while the surfaces retract; in X-Plane they are one, so the lever goes back to RET. ARMED (ground spoilers) is not affected. There is no speed limit on the speedbrakes (none on the A320 either, up to VMO / MMO). Verified live: retracted and held in with flaps FULL, ARMED kept.
- **Limit speeds are the A320's** (they were the A330's): VFE CONF 1 230, 1+F 215, 2 200, 3 185, FULL 177 kt; VLE 280 kt / M0.67; VMO / MMO 350 kt / M0.82 — the same as the cockpit placard and the acf. They drive the PFD red speed band and next-flap-speed mark (`A333.systems`), the flap logic (`A333.controlSurface`), the OVER SPEED warnings (VFE + 4 kt: 234 / 219 / 204 / 189 / 181 kt, VLE 280 kt; `ecam_fws210`) and their ECAM texts (`ecam_fws150`). The A330's 1* / 2* configurations get the next configuration's VFE. Verified live: the red band is at 280 (gear down, clean), 215 / 200 / 185 / 177 kt with flaps 1+F / 2 / 3 / FULL.
- **E/WD flap lever label** (cyan, under the flap / slat display) only ever showed 0 or FULL: `A333.systems` compared the flap handle ratio with 0.25 / 0.5 / 0.75 exactly, but the float is never exactly that in the middle detents. The handle is now rounded to the nearest detent first, so 1, 1+F, 2 and 3 show too. The GPWS landing-flap-3 condition (`ecam_fws200`) had the same exact compare and now uses a small tolerance.
- **N1 turned red at TOGA** (E/WD, the readout under the N1 dial, 99.0 %): its red threshold and the acf N1 / N2 limits were the A330's 99 %. The readout now turns red above 101 % (where the dial's red arc starts, the LEAP-1A N1 limit), `_red_hi_N1` is 101 % and `_red_hi_N2` 105 % (N2, shown as N3, reaches 99.7 % at TOGA). A broken show condition on the engine 2 red readout (`SHOW_LESS 99 [1]`, no dataref) is removed.
- **N1 turned red at TOGA** (E/WD, the readout under the N1 dial showed a red 99.0): the N1 needle and readout turned red above the A330's 99 %, and the acf N1 / N2 limits were 99 % too. The needle and readout now turn red above 101 % (where the dial's red arc starts, the LEAP-1A N1 limit; all three copies of the display), `_red_hi_N1` is 101 % and `_red_hi_N2` 105 % (N2, shown as N3, reaches 99.7 % at TOGA). A broken show condition on the engine 2 red readout (`SHOW_LESS 99 [1]`, no dataref) is removed.
- **Radio altitude** read -3.8 ft on the ground (PFD, both sides) and jumped between -0, 0 and 1 at rotation. The acf radio altimeter sensor was the A330's, 140 ft aft of the nose, i.e. behind the A320's tail (main gear at 56 ft), so it dipped as the tail went down. The sensor is now under the forward fuselage (between the nose gear and the wing, z 30 ft, y -5.5 ft) and the offset is -7.17 ft (set from a live reading on the ground), so it reads about +0.3 ft (shown 0) on the ground and rises at rotation. At exactly 0 the PFD showed "-0", hence the 0.3 ft margin.
- **Autopilot ALT hold and A/THR speed hold** are stable. Measured at 220 kt / 4000 ft with ALT and A/THR engaged, 90 s each:
  - Before: altitude ±290 ft in a 57 s phugoid (±1900 fpm, pitch -1.4° to +8°), and the A/THR followed it between idle and almost full thrust (speed ±6 kt).
  - After: altitude ±12 ft, speed ±2 kt, thrust 0.17 to 0.50.
  - The acf autopilot tuning (Plane Maker *Autopilot* constants) is set to the Laminar A330 values. Pitch: `_ott_the_deg_off_for_full_def` 50 → 5.5 (the autopilot needed 50° of pitch error for full elevator, so it barely held altitude), `_ott_the_sec_to_trim` 1 → 0.5, `_ott_the_sec_into_future` 2.8 → 2.5, `_ott_the_sec_to_tune` 3 → 3.5, `_ott_the_deg_per_kt` 0.28 → 0.25. A/THR: `_ott_asi_kts_off_for_full_def` 20 → 45 and `_ott_asi_sec_into_future` 25 → 12 (it gave full thrust for 20 kt of error and predicted the speed 25 s ahead).

## 2.4 Ground power, landing lights and cockpit sounds

- **Ground power (GPU):** EXT PWR showed AVAIL whenever the aircraft stood still, anywhere. A GPU now has to be connected first:
  - X-Plane *Flight → Ground services* ground power request (`sim/ground_ops/toggle_gpu_request`), or
  - the `laminar/A333/ground/GPU_connect_toggle` command (bindable to a key).
  - It can only be connected while parked and disconnects when the aircraft moves. The autostart "autoboard" sequence connects it.
- **Airbus aural alerts** (CRC, single chime, cavalry charge, C-chord, TCAS, MINIMUMS, ...) from the Laminar A330 bank, see 3.6.
- **MASTER WARN / MASTER CAUT pushbuttons** click when pressed.
- **SEAT BELTS, NO SMOKING, EMER EXIT LT and DOME switches** click like the LAND switches on every position change.
- **ENG MODE selector, both WIPER selectors and the ADIRS IR 1 / 2 / 3 mode selectors (OFF / NAV / ATT)** click like the EFIS ROSE / range knobs on every position change.
- **F/O EFIS mode (ROSE / ARC / ...) and range knobs** click like the captain ones.
- **FCU AP 2 and A/THR pushbuttons** click like AP 1, once per press.
- **No click at lift-off:** the STROBE switch clicked on the strobe light itself (`sim/cockpit2/switches/strobe_lights_on`), which comes on by itself at lift-off with the switch in AUTO (found by logging every click dataref through a takeoff). It now clicks on the switch position (`laminar/a333/switches/strobe_pos`), and NAV & LOGO on `laminar/a333/switches/nav_pos` (it did not click between its two ON positions). The click on `sim/cockpit/autopilot/altitude_mode` / `airspeed_mode` is removed too, as those change by themselves; the FCU SPD / HDG / ALT / V/S knobs click on their own push / pull positions instead.
- **F/O FD, LS (both sides), LOC and APPR pushbuttons** click like AP 1, once per press. The captain FD already clicked.
- **BAT 2 switch** clicks like BAT 1. The click was tied to `sim/cockpit/electrical/battery_on`, which follows only the first battery; `sim/cockpit2/electrical/battery_on[1]` is added.
- **WING / ENG 1 / ENG 2 anti-ice, APU MASTER SW, APU START, APU BLEED and APU GEN pushbuttons** click like the battery switches.
- **TERR ON ND (both sides), BRAKE FAN and AUTO/BRK LO / MED / MAX pushbuttons** click like the battery switches, once per press.
- **PROBE/WINDOW HEAT, CAB FANS, ENG 1 / ENG 2 BLEED, PACK 1 / PACK 2 and CREW SUPPLY pushbuttons** click like the battery switches, once per press.
- **GPWS FLAP MODE / G/S MODE / SYS / TERR, EVAC COMMAND, SEC 1 / FAC 1 and ADIRS ADR 1-3 / IR 1-3 pushbuttons** click like the battery switches, once per press.
- **CARGO VENT, AFT ISOL VALVE and ELAC 2 / SEC 2 / FAC 2 pushbuttons** click like the battery switches, once per press.
- **BUS TIE, EXT PWR, GALY & CAB, COMMERCIAL and AC ESS FEED pushbuttons** click like the battery switches, once per press.
- **HOT AIR and the fuel panel pushbuttons (L TK 1 / 2, CTR L / R XFR, MODE SEL, R TK 1 / 2, X FEED)** click like the battery switches, once per press.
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
- **Rudder trim knob:** its clickable area called the ENG MODE selector commands (CRANK / NORM / IGN START). It now calls `sim/flight_controls/rudder_trim_right` / `_left`. The knob is turned with the mouse: drag left / right or use the mouse wheel (new `laminar/A333/flt_ctrls/rudder_trim/knob_input`, -1 .. 1). While it is turned, rudder trim runs that way at a rate proportional to the turn (full turn = the acf trim speed, 20 s end to end, as the trim commands); spring-loaded, it returns to centre 0.3 s after you let go. The knob turns 25° left / right and springs back, as on the A320 (`laminar/A333/flt_ctrls/rudder_trim/sel_dial_pos`, which the A330 logic already set but nothing used). Verified live: 2 s at full right trimmed 0.006 → 0.202. Its `A320_vrconfig.txt` entry (for the old command knob) is removed. The model has no rudder trim position display.
- **Parking brake** is released only with its handle. Holding X-Plane's regular brakes (`brakes_regular`) released it while the handle stayed at ON, and the A330 logic released it on `brakes_toggle_regular`. `brakes_toggle_max` is X-Plane's parking brake toggle and still switches it. The acf had "toe brakes release the parking brake" set (`_hyd_park_brake_toe`), so full pedals released it and the handle jumped and clicked; it is now off.
- **Gear lever** is locked down while an extended main gear is on the ground (weight on wheels), as on the real aircraft. A gear-up landing does not move it. Before, gear up on the ground moved the lever and lit the red UNLK lights. `sim/flight_controls/landing_gear_up` / `_toggle` are replaced, and a lever moved up by anything else (hardware lever, plugins) is put back down.
- **LDG GEAR indicator:** the green triangles followed the gear lever and the red UNLK the generic gear-unsafe annunciator, also without electrical power. Each gear now has its own lights (`laminar/A333/annun/gear/*`): green when that gear is down and locked, red UNLK when it is not locked in the position the lever selects. They are dark without electrical power and all lit in ANN LT TEST.
- **Nose wheel steering** works as on the A320 (`A333.switches`, `override_wheel_steer`). It is available with A/SKID & N/W STRG on, on the ground, yellow hydraulics (1500 psi or more) and at least one engine running; otherwise X-Plane has the nose wheel (free castor with N/W STRG off, towing / pushback with the engines off). It is also left to X-Plane while the autopilot is engaged on the ground (roll-out). The towing lever is not modelled.
  - **Tillers** (steering hand wheels) can be turned with the mouse: drag left / right or use the mouse wheel (5° per step). The two are not linked, as on the aircraft: each has its own dataref and animation (`laminar/A333/controls/tiller_capt_deg` / `tiller_fo_deg`, -75 left .. 75 right) and their inputs add up (`tiller_deg`, read only). Up to 75° up to 20 kt, fading to 0 at 70 kt. The nose wheel follows at up to 20°/s (hydraulic actuator; before, it jumped to the commanded angle at once). They are spring-loaded: a tiller not turned for 0.3 s returns to centre at 150°/s, so a turn needs a held drag or steady wheel steps. Verified live: 34° + -10° steered the nose wheel to 24°, both back at centre 0.5 s after release.
  - **Tiller scale plates** were a 27 × 27 px patch of `fd_other.png` (about 0.3 px per mm), so the marks and numbers could not be read, and they turned with the tiller. Each plate (30 top and 64 side-wall triangles of the tiller mesh) is now a fixed part in the tiller's neutral orientation (with the side wall still turning, the black edge between the plate and the console changed as the tiller turned), mapped onto a new sharp 256 × 256 px scale (0 / 25 / 50 / 75 each side, marks every 5°) in an unused block of `fd_other.png` (x 0–256, y 3136–3392). The pointer is the small fin on the side of each tiller's dome (at 110.9° from forward, towards the pilot, measured from the mesh); each plate's mapping is turned so that its 0 is under the fin in the neutral position.
  - **Pedals** steer up to 6°, fading to 0 between 40 and 130 kt. Before, X-Plane let the pedals steer up to 72° (acf low-speed steering angle), so the tiller is now needed for tight turns.
  - **PEDALS DISC** pushbutton on the hub of each tiller (`laminar/A333/buttons/pedals_disc_capt` / `_fo`): while either is held, the pedals do not steer the nose wheel (rudder check on the ground). Each clicks, and only its own cap goes in 3 mm while held (`pedals_disc_capt_pos` / `_fo_pos`; the cap's 106 triangles were split out of each tiller mesh in `FDOther.obj`).
  - **A/SKID & N/W STRG** switch: off, X-Plane has the nose wheel again (free castor), the anti-skid is off (`sim/aircraft/gear/acf_has_abs`), autobrake cannot be armed (the LO / MED / MAX buttons only move; before, they lit briefly and the A330 logic switched autobrake off again), and the new ECAM caution BRAKES ANTI SKID/NWS OFF comes up (single chime, WHEEL page, MAX BRK PR 1000 PSI; also the STATUS MAX BRK PR line). Verified live. The real aircraft also changes over to the alternate (yellow) brakes; X-Plane has no dataref for that, so the brakes keep their acf sources. The switch lever is now animated (`sim/cockpit2/controls/nosewheel_steer_on`; the model has it in the centre position, ON is 24° up and OFF 24° down); before, only its clickable area worked.
  - The nose gear animation follows the actual nose wheel angle (`tire_steer_actual_deg[0]`) instead of the steering command, so it turns when the aircraft turns, also with N/W STRG off (castoring). Its keyframes were out of order (0, -75, 0, 75); they are now -75 / 0 / 75 (1:1 with the wheel angle). Verified live: full pedal steers the nose wheel to 6.0°, reached in 0.3 s.
- **Seat armrests** (both seats, inboard and outboard) fold up and down: click anywhere on an armrest (`laminar/A333/seats/armrest_capt_in_toggle` / `capt_out` / `fo_in` / `fo_out`). Each turns 85° in about a second about the rod on the seat it is mounted on (inboard: the round boss beside the seat back, outboard: the cross rod; y 0.175, z 2.925 / 2.929) (`laminar/A333/seats/armrest_*_pos`). The armrests were part of a shared mesh in `FDOther.obj`; their triangles were split out, the outboard ones in two halves with the beige release handle (the seat-back knobs under them stay fixed), and an invisible copy of each armrest in `Cockpit.obj` is its clickable area, so the whole armrest is clickable, down or up. Verified live: up in about 1 s, down again on the next click.
- **Speedbrake lever** was static in the model. It now follows `sim/cockpit2/controls/speedbrake_ratio`: it tilts aft about a pivot 7 cm below the pedestal, under the 1/2 mark (positions read from the pedestal texture): upright at 1/2 (21° from RET), 37° at FULL so the stem stops before the aft end of the slot. As it turns it also sinks along its stem (up to 5.4 mm at 1/2), so the same length shows above the flat pedestal as at RET and the white band on the stem only shows when ARMED, and rises 8 mm when ARMED (-0.5). Its clickable area moves with it.
- **Sidesticks:**
  - F/O: the three boot rings around the stick only followed roll, so in pitch only the stick moved. They now pitch with the stick like the captain's (3°, 8° and 13.6° at full deflection), and the F/O stick pitch travel is ±15° like the captain's (was ±10°).
  - Roll travel was ±2° (captain) and ±4° (F/O); the real stick deflects about ±20°. Both sides now roll ±20°, and the boot follows in steps like in pitch: the rings roll 4°, 10° and 17°, the stick 20°.
  - **Takeover pushbutton** (red, on top of each grip) works and is clickable on both sticks (`laminar/A333/buttons/capt_sidestick_pb` / `fo_sidestick_pb`): a press disconnects the autopilot (`sim/autopilot/servos_off_any`) and, while held, gives that stick priority (`sim/autopilot/priority_pb_left` / `_right`). The button goes in 2.5 mm while held and clicks; its clickable area follows the stick in pitch and roll. Before, it had no clickable area. Verified live (priority taken while held, released after); the AP disconnect was not tried in flight.
  - The radio PTT trigger at the front of both grips was red; it is now black like on the real stick (`fd_other.png`, only the trigger's texture area, used by nothing else). The red takeover pushbutton on top stays red.
- **F/O EFIS mode and range knobs** were static in the model, so only the captain knobs turned. They are now animated like the captain ones (same knob mesh and rotation keys, own pivot), driven by `laminar/A333/knobs/EFIS_mode_pos_fo` and `sim/cockpit2/EFIS/map_range_nm_copilot`.
- **EFIS range knobs stop at 320 NM**, the A320 ND's largest range. The A330 logic has a 640 NM step, so one more click turned the knob past its last position. The range is limited to 320 NM right after `sim/instruments/map_zoom_out` / `map_copilot_zoom_out` and every frame.
- **FCU HDG, ALT and V/S knobs:** the mouse wheel sets the value, a click pulls the knob. Before, clicking the left or right half of the knob changed the value.
  - HDG: a click is selected heading (`heading_knob_pull`); the small area at the top of the knob pushes it (managed NAV, `heading_knob_push`). Before, those small areas called `sim/autopilot/heading` and `sim/autopilot/gpss` directly.
  - V/S: a click engages V/S mode (`laminar/A333/autopilot/vertical_knob_pull`). The two small areas on the knob also pull it now instead of toggling V/S (`sim/autopilot/alt_vs`).
  - ALT: a click is OPEN CLB / DES (`altitude_knob_pull`); the small area at the top of the knob pushes it (managed CLB / DES, `altitude_knob_push`). Before, those small areas called `sim/autopilot/level_change` and `sim/autopilot/FMS` directly.
  - X-Plane has no manipulator with one command for a click and others for the wheel, so each knob is a `command_knob` with two new commands (`laminar/A333/autopilot/hdg_knob_up` / `_dn`, `alt_knob_up` / `_dn`, `vs_knob_up` / `_dn`). A wheel step is a press of about one frame (measured: 0.0 s, one phase-1 frame); anything held for 0.08 s or longer counts as a click. The last press is shown in `laminar/A333/autopilot/knobs/fcu_knob_last_press_sec` / `_frames`.
  - `A320_vrconfig.txt` refers to the new knobs (X-Plane reported the old V/S entry as a missing manipulator).
- **LAND L / LAND R** switch separately. Before, one clickable area toggled all landing lights and both switches moved together.
  - LAND L drives X-Plane landing light 0 (left lights), LAND R landing light 2 (right lights). Landing light 1 stays the nose taxi/T.O. light of the A330 logic.
  - For key bindings use *Landing Light L (LAND L) toggle* / *Landing Light R (LAND R) toggle* (`laminar/A333/switch/lighting/landing_light_L_toggle` / `_R_toggle`). X-Plane's own "Landing light 02" command is the nose light, not LAND R; LAND R is "Landing light 03".
- **Red button on each thrust lever** (A/THR instinctive disconnect) is clickable and clicks: it disconnects the autothrust (`laminar/A333/autopilot/a_thr_off_eng1` / `_eng2`, the A330's existing commands). The clickable area moves with the lever, and the button goes in 2 mm while held (`laminar/A333/autopilot/a_thr_thr1_discon_pos` / `thr2`).

- **RETARD callout:** `Master Bank.bank` already had a RETARD event (`/Warning/Retrd`), but `A320.snd` never played it. It now plays while the FWS script asks for it (`laminar/A333/fws/aco_retard`), i.e. on landing until the thrust levers are at idle.
- **Overspeed aural alert:** the bank's `/Warning/OSpeed` event was unused too. It now plays with the OVER SPEED VMO/MMO warning (`laminar/A333/fws/overspeed`). The warning threshold was the A330's 330 kt with no Mach limit; it is now the A320's VMO 350 kt / MMO 0.82 (see also the limit speeds entry above).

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
- BLUE PUMP OVRD (maintenance panel) is not in the model.
- Some ECAM hydraulic checklists keep A330 lines (e.g. "YELLOW ENG 2 PUMP OFF").
- The unused `A333.controlSurface` power factors still use A330 surface assignments.

## 3.3 Spoilers

- **Spoilers:** the model has three animated groups per wing (spoiler 1, spoilers 2–4 on one hinge, and spoiler 5), while the flight model has five spoilers per wing.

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
  Expected: rudder trim changes; the ENG MODE selector is not affected. The knob turns while trimming and springs back to centre.
- [ ] **MASTER WARN / MASTER CAUT:** press them.
  Expected: they click.
- [ ] **Nose wheel steering:** taxi slowly; drag either tiller left and right and let go; use the pedals with and without PEDALS DISC held; switch A/SKID & N/W STRG off.
  Expected: only the tiller you turn moves, it returns to centre when let go, and the nose wheel follows (full 75° at walking speed, less above 20 kt, none above 70 kt); the pedals turn it only a little (6°), and not at all while PEDALS DISC is held; with N/W STRG off the nose wheel castors and the switch lever is down.
- [ ] **A/THR disconnect button on the thrust levers:** in flight with A/THR engaged, click the red button on either lever.
  Expected: A/THR disconnects (FMA and the FCU A/THR light go off); the button clicks and can be clicked wherever the lever is.
- [ ] **ELEC panel and page:** engines running; press ELEC on the ECAM control panel; open the IDG 2 guard and press IDG 2; switch GALY & CAB and COMMERCIAL off and on; *Fix all systems* afterwards.
  Expected: the ELEC page (BAT, DC, TR, AC, GEN rows) instead of ELEC AC; IDG 2 shows DISC, GEN 2 FAULT and ELEC GEN 2 FAULT come up, the bus tie line feeds AC 2 from GEN 1 (or APU / EXT PWR) and GALLEY SHED shows; the IDG guards swing open on their aft hinge and the buttons do nothing with the guard closed; both BAT voltmeters show their own battery.
- [ ] **EMER ELEC PWR panel:** engines running. Press GEN 1 LINE, then again; open the EMER GEN TEST guard and hold the button; open the MAN ON guard.
  Expected: GEN 1 LINE shows OFF, AC 1 stays powered through the bus tie (ELEC page: GEN 1 box white with 0 %, tie line to AC 1), back to normal with the second press. While EMER GEN TEST is held the ELEC page shows EMER GEN supplying AC ESS and the ESS TR supplying DC ESS. The guards swing open on their aft hinge; MAN ON deploys the RAT. ANN LT TEST lights GALY & CAB FAULT, GEN 1 LINE OFF and the red RAT & EMER GEN FAULT.
- [ ] **SWITCHING panel EIS DMC and ECAM/ND XFR:** turn both; set ECAM/ND XFR to CAPT, then F/O, then NORM.
  Expected: the knobs and their white lines turn and click; with CAPT the captain ND shows the SD page, with F/O the F/O ND, with NORM both NDs are back.
- [ ] **ECAM UPPER / LOWER DISPLAY knobs:** drag them left and right with the left mouse button held, and use the mouse wheel.
  Expected: the knob and its white line turn. Upper fully left: the upper DU goes dark and the EWD moves to the lower DU. Lower fully left: the lower DU goes dark; with ECAM/ND XFR on CAPT or F/O the SD is on that ND.
- [ ] **GPWS panel:** press each pushbutton; on an approach with SYS, G/S MODE or FLAP MODE OFF, or LDG FLAP 3 ON in CONF 3.
  Expected: OFF / ON lights follow the pushbuttons; the inhibited callouts are not heard; with LDG FLAP 3 ON there is no TOO LOW FLAPS in CONF 3 and the GPWS FLAP 3 memo is shown; ANN LT TEST lights the TERR / SYS FAULT legends.
- [ ] **RCDR panel:** press GND CTL twice; hold CVR ERASE 2 s and CVR TEST with the parking brake set.
  Expected: GND CTL toggles its ON light; the buttons click; `laminar/A333/rcdr/cvr_erased` becomes 1 after 2 s, `cvr_test_tone` is 1 while TEST is held.
- [ ] **OXYGEN panel:** open the MASK MAN ON guard and press the pushbutton; climb with the cabin unpressurised.
  Expected: the masks drop and PASSENGER SYS ON lights (also by itself above 14000 ft cabin altitude); *Fix all systems* resets it.
- [ ] **ENG panel:** open each guard and press MAN START 1 / 2 and N1 MODE 1 / 2.
  Expected: the guards swing open on their aft hinge; the buttons go in, click and light ON; nothing happens with the guard closed; the N1 MODE buttons sit in a bezel like MAN START.
- [ ] **VENTILATION panel:** press BLOWER, EXTRACT and CAB FANS; set the cockpit smoke failure.
  Expected: each OVRD / OFF light follows its own pushbutton; with smoke BLOWER and EXTRACT FAULT come on.
- [ ] **CARGO SMOKE panel:** hold TEST 3 s; open the FWD DISCH guard and press DISCH; then the AFT one.
  Expected: the test lights SMOKE / DISCH with the ECAM warnings; the guards swing open; FWD DISCH lights its DISCH light, AFT DISCH afterwards does nothing (one bottle); *Fix all systems* resets it.
- [ ] **CARGO VENT panel:** switch both pushbuttons OFF and AUTO; run the CARGO SMOKE TEST.
  Expected: OFF lights follow; `laminar/A333/cargo/*_isol_valve` close / open in 3 s; during the smoke test the valves close and the aft fan stops; ANN LT TEST lights both FAULT legends.
- [ ] **WIPER panels:** in rain, push RAIN RPLNT on each side; turn the WIPER selectors.
  Expected: the button goes in and clicks; the rain beads off that windshield for 2 minutes (not on the ground with the engines stopped); the wipers run SLOW / FAST and park at OFF.
- [ ] **CALLS panel:** press MECH, ALL, FWD, AFT; open the EMER guard and press EMER twice.
  Expected: the buttons go in and click; EMER does nothing with the guard closed, with it open ON and CALL flash until the second press.
- [ ] **EVAC panel:** press COMMAND with the guard closed, then open the guard and press it; press HORN SHUT OFF; press COMMAND again; flip CAPT & PURS / CAPT.
  Expected: nothing with the guard closed; with it open COMMAND stays in, ON lit and EVAC flashing until pressed again. HORN SHUT OFF goes in while pressed. The guard swings open on its aft hinge; the lever flips forward and aft with its stem inside the bezel slot and clicks.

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
