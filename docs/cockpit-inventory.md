# Cockpit gomb-leltár

Generálta: `tools/cockpit_inventory.py`. Ne szerkeszd kézzel, futtasd újra a szkriptet.

Forrás: `FA_A320/Cockpit.obj` (kattintható területek), `FA_A320/plugins/xlua/scripts` (Lua parancsok), az összes `.obj` és az `A320.acf` (datarefek használata).

> A beépített `sim/...` parancsok **nincsenek ellenőrizve**, mert hiányzik az X-Plane `Commands.txt`. Futtasd így: `python3 tools/cockpit_inventory.py --commands-txt "<X-Plane 12>/Resources/plugins/Commands.txt"`.

## Összesítés

- Kattintható területek: **335**
  - X-Plane: 177
  - Lua: 101
  - X-Plane + Lua: 54
  - X-Plane dataref: 2
  - AviTab plugin: 1
- Lua parancsok, amelyeket egyetlen gomb sem hív: **214**

**Oszlopok:**

- *Forrás*: honnan jön a parancs (Lua modul, X-Plane beépített, plugin, vagy HIÁNYZIK). `X-Plane + Lua` = beépített parancs, amelyet egy szkript `replace_command`-dal felülír vagy `wrap_command`-dal kiegészít.
- *Visszajelzés*: a Lua handler által állított datarefet használja-e valamelyik `.obj` vagy az `.acf` (animáció, fény, kijelző). `valószínű` = nem a handler datarefje, de egy hasonló nevű (pl. `annun/...`) igen. Ez név alapú becslés, X-Plane-ben kell megerősíteni.
- *Javítás*:
  - `Szöveg (obj)`: elég a `Cockpit.obj` szöveges szerkesztése (parancsnév csere).
  - `Ellenőrizni`: a tooltip és a parancs nem illik össze, valószínűleg rossz parancs van a gombon.
  - `Lua`: a szkriptet kell módosítani.
  - `X-Plane-ben ellenőrizni`: a gomb nem mozgat semmit az OBJ-okban. Ha a modellen sincs animáció vagy lámpa, az Blender munka; ha a hatás máshol látszik (pl. ECAM oldalváltás a kijelzőn), akkor rendben lehet.

## Teendők (89 gomb)

| # | Terület | Panel | Tooltip | Parancs | Probléma | Javítás | Sor |
|---|---|---|---|---|---|---|---|
| 134 | Overhead | FLT CTL | Fac 2 | `laminar/A333/buttons/fcc/prim3_toggle` | tooltip és parancs nem egyezik | Ellenőrizni | [5037](../FA_A320/Cockpit.obj#L5037) |
| 135 | Overhead | FLT CTL | Elac 2 | `laminar/A333/buttons/fcc/prim2_toggle` | tooltip és parancs nem egyezik | Ellenőrizni | [5039](../FA_A320/Cockpit.obj#L5039) |
| 281 | Overhead | LIGHTS / SIGNS | NoSmoke Switch Down | `laminar/A333/switches/smoking_signs_dn` | tooltip és parancs nem egyezik | Ellenőrizni; X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [5332](../FA_A320/Cockpit.obj#L5332) |
| 282 | Overhead | LIGHTS / SIGNS | NoSmoke Switch Up | `laminar/A333/switches/smoking_signs_up` | tooltip és parancs nem egyezik | Ellenőrizni; X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [5334](../FA_A320/Cockpit.obj#L5334) |
| 4 | Glareshield (FCU/EFIS) | FCU / EFIS | Vertical Speed Hold | `sim/autopilot/alt_vs` | tooltip és parancs nem egyezik | Ellenőrizni | [4705](../FA_A320/Cockpit.obj#L4705) |
| 5 | Glareshield (FCU/EFIS) | FCU / EFIS | Exped | `sim/autopilot/altitude_hold` | tooltip és parancs nem egyezik | Ellenőrizni; X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4707](../FA_A320/Cockpit.obj#L4707) |
| 9 | Glareshield (FCU/EFIS) | FCU / EFIS | AT Speed Mode | `sim/autopilot/autothrottle_on` | tooltip és parancs nem egyezik | Ellenőrizni | [4715](../FA_A320/Cockpit.obj#L4715) |
| 12 | Glareshield (FCU/EFIS) | FCU / EFIS | Localizer | `sim/autopilot/NAV` | tooltip és parancs nem egyezik | Ellenőrizni; X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4721](../FA_A320/Cockpit.obj#L4721) |
| 15 | Glareshield (FCU/EFIS) | FCU / EFIS | Heading Mode | `sim/autopilot/gpss` | tooltip és parancs nem egyezik | Ellenőrizni | [4727](../FA_A320/Cockpit.obj#L4727) |
| 18 | Glareshield (FCU/EFIS) | FCU / EFIS | AT Vnav Mode | `sim/autopilot/spd_intv` | tooltip és parancs nem egyezik | Ellenőrizni | [4733](../FA_A320/Cockpit.obj#L4733) |
| 90 | Glareshield (FCU/EFIS) | FCU / EFIS | MFD Mode Up/Down | `laminar/A333/knobs/fo_EFIS_knob_right`<br>`laminar/A333/knobs/fo_EFIS_knob_left` | tooltip és parancs nem egyezik | Ellenőrizni; X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4925](../FA_A320/Cockpit.obj#L4925) |
| 93 | Glareshield (FCU/EFIS) | FCU / EFIS | MFD Mode Up/Down | `laminar/A333/knobs/capt_EFIS_knob_right`<br>`laminar/A333/knobs/capt_EFIS_knob_left` | tooltip és parancs nem egyezik | Ellenőrizni | [4931](../FA_A320/Cockpit.obj#L4931) |
| 88 | Main panel | FCU / EFIS | Terrain MFD On/Off | `sim/instruments/EFIS_terr` | tooltip és parancs nem egyezik | Ellenőrizni; X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4921](../FA_A320/Cockpit.obj#L4921) |
| 92 | Main panel | FCU / EFIS | Terrain MFD On/Off | `sim/instruments/EFIS_copilot_terr` | tooltip és parancs nem egyezik | Ellenőrizni; X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4929](../FA_A320/Cockpit.obj#L4929) |
| 279 | Main panel | GEAR / BRAKES | Nosewheel Steering On/Off | `sim/flight_controls/nwheel_steer_on`<br>`sim/flight_controls/nwheel_steer_off` | tooltip és parancs nem egyezik | Ellenőrizni | [5328](../FA_A320/Cockpit.obj#L5328) |
| 107 | Pedestal | ENG | Engine Mode | `laminar/A333/switch/eng_mode_right`<br>`laminar/A333/switch/eng_mode_left` | tooltip és parancs nem egyezik | Ellenőrizni | [4959](../FA_A320/Cockpit.obj#L4959) |
| 311 | Pedestal | GEAR / BRAKES | Speedbrake | `sim/flight_controls/speed_brakes_up_one`<br>`sim/flight_controls/speed_brakes_down_one` | tooltip és parancs nem egyezik | Ellenőrizni | [5425](../FA_A320/Cockpit.obj#L5425) |
| 100 | Overhead | AIR COND / BLEED | Engine 1 Bleed Air | `sim/bleed_air/engine_1_toggle` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4945](../FA_A320/Cockpit.obj#L4945) |
| 103 | Overhead | AIR COND / BLEED | Engine 2 Bleed Air | `sim/bleed_air/engine_2_toggle` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4951](../FA_A320/Cockpit.obj#L4951) |
| 132 | Overhead | AIR COND / BLEED | Cargo Ventilation | `laminar/A333/buttons/cargo_cond/fwd_isol_valve_tog` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [5033](../FA_A320/Cockpit.obj#L5033) |
| 133 | Overhead | AIR COND / BLEED | Aft Iso Valve | `laminar/A333/buttons/cargo_cond/bulk_isol_valve_tog` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [5035](../FA_A320/Cockpit.obj#L5035) |
| 303 | Overhead | ANTI ICE | Probe and Window Heat | `laminar/A333/buttons/probe_window_heat_toggle` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [5401](../FA_A320/Cockpit.obj#L5401) |
| 95 | Overhead | CALLS / EVAC | Emergency Call On/Off | `laminar/A333/buttons/call/emergency_toggle` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4935](../FA_A320/Cockpit.obj#L4935) |
| 108 | Overhead | CALLS / EVAC | Captain Evac Command | `laminar/A333/buttons/evac_command_tog` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4961](../FA_A320/Cockpit.obj#L4961) |
| 1 | Overhead | ELEC | Ac Ess Feed Alternate | `laminar/A333/buttons/ACESSFeed_toggle` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4699](../FA_A320/Cockpit.obj#L4699) |
| 66 | Overhead | ELEC | Cross Tie electrical busses | `sim/electrical/cross_tie_toggle` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4829](../FA_A320/Cockpit.obj#L4829) |
| 129 | Overhead | ELEC | Engine 1 Generator On/Off | `sim/electrical/generator_1_toggle` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [5027](../FA_A320/Cockpit.obj#L5027) |
| 130 | Overhead | ELEC | Engine 2 Generator On/Off | `sim/electrical/generator_2_toggle` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [5029](../FA_A320/Cockpit.obj#L5029) |
| 296 | Overhead | FIRE | ENG 1 AGENT 1 | `laminar/A333/fire/buttons/eng1_agent1_push` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [5387](../FA_A320/Cockpit.obj#L5387) |
| 297 | Overhead | FIRE | ENG 1 AGENT 2 | `laminar/A333/fire/buttons/eng1_agent2_push` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [5389](../FA_A320/Cockpit.obj#L5389) |
| 298 | Overhead | FIRE | APU AGENT | `laminar/A333/fire/buttons/apu_agent_push` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [5391](../FA_A320/Cockpit.obj#L5391) |
| 299 | Overhead | FIRE | ENG 2 AGENT 1 | `laminar/A333/fire/buttons/eng2_agent1_push` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [5393](../FA_A320/Cockpit.obj#L5393) |
| 300 | Overhead | FIRE | ENG 2 AGENT 2 | `laminar/A333/fire/buttons/eng2_agent2_push` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [5395](../FA_A320/Cockpit.obj#L5395) |
| 118 | Overhead | FUEL | Center Left Fuel Pump On/Off | `laminar/A333/switches/center_left_pump_toggle` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4997](../FA_A320/Cockpit.obj#L4997) |
| 119 | Overhead | FUEL | Center Right Fuel Pump On/Off | `laminar/A333/switches/center_right_pump_toggle` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4999](../FA_A320/Cockpit.obj#L4999) |
| 120 | Overhead | FUEL | Right 1 Fuel Pump On/Off | `laminar/A333/switches/right1_pump_toggle` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [5001](../FA_A320/Cockpit.obj#L5001) |
| 121 | Overhead | FUEL | Left 1 Fuel Pump On/Off | `laminar/A333/switches/left1_pump_toggle` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [5003](../FA_A320/Cockpit.obj#L5003) |
| 122 | Overhead | FUEL | Right 2 Fuel Pump On/Off | `laminar/A333/switches/right2_pump_toggle` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [5005](../FA_A320/Cockpit.obj#L5005) |
| 123 | Overhead | FUEL | Left 2 Fuel Pump On/Off | `laminar/A333/switches/left2_pump_toggle` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [5007](../FA_A320/Cockpit.obj#L5007) |
| 124 | Overhead | FUEL | Trim Fuel tank fwd xfer On/Off | `laminar/A333/switches/trim_xfr_toggle` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [5009](../FA_A320/Cockpit.obj#L5009) |
| 126 | Overhead | GPWS | GPWS GS Mode | `laminar/A333/buttons/gpws/gs_mode_toggle` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [5013](../FA_A320/Cockpit.obj#L5013) |
| 101 | Overhead | HYD | Engine 1 Hydraulic Pump On/Off | `sim/flight_controls/hydraulic_eng1A_tog` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4947](../FA_A320/Cockpit.obj#L4947) |
| 104 | Overhead | HYD | Engine 2 Hydraulic Pump On/Off | `sim/flight_controls/hydraulic_eng2B_tog` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4953](../FA_A320/Cockpit.obj#L4953) |
| 315 | Overhead | LIGHTS / SIGNS | Dome Light Switch Down | `laminar/A333/toggle_switch/dome_bright_dn` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [5433](../FA_A320/Cockpit.obj#L5433) |
| 316 | Overhead | LIGHTS / SIGNS | Dome Light Switch Up | `laminar/A333/toggle_switch/dome_bright_up` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [5435](../FA_A320/Cockpit.obj#L5435) |
| 65 | Overhead | OXY | Crew Oxygen On/Off | `sim/oxy/crew_valve_toggle` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4827](../FA_A320/Cockpit.obj#L4827) |
| 2 | Glareshield (FCU/EFIS) | FCU / EFIS | AP1 Switch | `sim/autopilot/servos_toggle` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4701](../FA_A320/Cockpit.obj#L4701) |
| 3 | Glareshield (FCU/EFIS) | FCU / EFIS | AP2 Switch | `sim/autopilot/servos2_toggle` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4703](../FA_A320/Cockpit.obj#L4703) |
| 6 | Glareshield (FCU/EFIS) | FCU / EFIS | Select Alt | `sim/autopilot/altitude_up`<br>`sim/autopilot/altitude_down` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4709](../FA_A320/Cockpit.obj#L4709) |
| 17 | Glareshield (FCU/EFIS) | FCU / EFIS | Knots / Mach mode | `sim/autopilot/knots_mach_toggle` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4731](../FA_A320/Cockpit.obj#L4731) |
| 19 | Glareshield (FCU/EFIS) | FCU / EFIS | Approach Mode | `sim/autopilot/approach` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4735](../FA_A320/Cockpit.obj#L4735) |
| 42 | Glareshield (FCU/EFIS) | FCU / EFIS | Baro Up/Down | `sim/instruments/barometer_up`<br>`sim/instruments/barometer_down` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4781](../FA_A320/Cockpit.obj#L4781) |
| 43 | Glareshield (FCU/EFIS) | FCU / EFIS | Baro Up/Down | `sim/instruments/barometer_copilot_up`<br>`sim/instruments/barometer_copilot_down` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4783](../FA_A320/Cockpit.obj#L4783) |
| 312 | Glareshield (FCU/EFIS) | FCU / EFIS | Select Speed | `sim/autopilot/airspeed_up`<br>`sim/autopilot/airspeed_down` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [5427](../FA_A320/Cockpit.obj#L5427) |
| 277 | Glareshield (FCU/EFIS) | LIGHTS / SIGNS |  | `sim/annunciator/clear_master_caution` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [5324](../FA_A320/Cockpit.obj#L5324) |
| 278 | Glareshield (FCU/EFIS) | LIGHTS / SIGNS |  | `sim/annunciator/clear_master_warning` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [5326](../FA_A320/Cockpit.obj#L5326) |
| 48 | Main panel | GEAR / BRAKES | Brake Cooling Fan | `laminar/A333/buttons/gear/brake_fan_tog` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4793](../FA_A320/Cockpit.obj#L4793) |
| 301 | Main panel | LIGHTS / SIGNS | Tablet BRT | `laminar/A333/buttons/tablet_brightness_up` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [5397](../FA_A320/Cockpit.obj#L5397) |
| 302 | Main panel | LIGHTS / SIGNS | Tablet DIM | `laminar/A333/buttons/tablet_brightness_dn` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [5399](../FA_A320/Cockpit.obj#L5399) |
| 322 | Pedestal | ATC / XPDR | 0 | `sim/transponder/transponder_digit_0` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [5466](../FA_A320/Cockpit.obj#L5466) |
| 323 | Pedestal | ATC / XPDR | 1 | `sim/transponder/transponder_digit_1` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [5468](../FA_A320/Cockpit.obj#L5468) |
| 324 | Pedestal | ATC / XPDR | 2 | `sim/transponder/transponder_digit_2` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [5470](../FA_A320/Cockpit.obj#L5470) |
| 325 | Pedestal | ATC / XPDR | 3 | `sim/transponder/transponder_digit_3` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [5472](../FA_A320/Cockpit.obj#L5472) |
| 326 | Pedestal | ATC / XPDR | 4 | `sim/transponder/transponder_digit_4` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [5474](../FA_A320/Cockpit.obj#L5474) |
| 327 | Pedestal | ATC / XPDR | 5 | `sim/transponder/transponder_digit_5` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [5476](../FA_A320/Cockpit.obj#L5476) |
| 328 | Pedestal | ATC / XPDR | 6 | `sim/transponder/transponder_digit_6` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [5478](../FA_A320/Cockpit.obj#L5478) |
| 329 | Pedestal | ATC / XPDR | 7 | `sim/transponder/transponder_digit_7` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [5480](../FA_A320/Cockpit.obj#L5480) |
| 330 | Pedestal | ATC / XPDR | CLR | `sim/transponder/transponder_CLR` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [5482](../FA_A320/Cockpit.obj#L5482) |
| 332 | Pedestal | ATC / XPDR | IDENT | `sim/transponder/transponder_ident` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [5486](../FA_A320/Cockpit.obj#L5486) |
| 70 | Pedestal | ECAM CP | All | `laminar/A333/button/ecam/all_mode` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4885](../FA_A320/Cockpit.obj#L4885) |
| 71 | Pedestal | ECAM CP | APU | `laminar/A333/button/ecam/apu_mode` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4887](../FA_A320/Cockpit.obj#L4887) |
| 72 | Pedestal | ECAM CP | Bleed | `laminar/A333/button/ecam/bleed_mode` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4889](../FA_A320/Cockpit.obj#L4889) |
| 73 | Pedestal | ECAM CP | Clr Capt | `laminar/A333/button/ecam/clr_capt` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4891](../FA_A320/Cockpit.obj#L4891) |
| 74 | Pedestal | ECAM CP | Clr FO | `laminar/A333/button/ecam/clr_fo` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4893](../FA_A320/Cockpit.obj#L4893) |
| 75 | Pedestal | ECAM CP | Cond | `laminar/A333/button/ecam/cond_mode` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4895](../FA_A320/Cockpit.obj#L4895) |
| 76 | Pedestal | ECAM CP | Door | `laminar/A333/button/ecam/door_mode` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4897](../FA_A320/Cockpit.obj#L4897) |
| 77 | Pedestal | ECAM CP | Elec | `laminar/A333/button/ecam/elec_mode` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4899](../FA_A320/Cockpit.obj#L4899) |
| 78 | Pedestal | ECAM CP | Emer Cancel | `laminar/A333/button/ecam/emer_cancel` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4901](../FA_A320/Cockpit.obj#L4901) |
| 79 | Pedestal | ECAM CP | Eng | `laminar/A333/button/ecam/eng_mode` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4903](../FA_A320/Cockpit.obj#L4903) |
| 80 | Pedestal | ECAM CP | F/Ctl | `laminar/A333/button/ecam/f_ctl_mode` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4905](../FA_A320/Cockpit.obj#L4905) |
| 81 | Pedestal | ECAM CP | Fuel | `laminar/A333/button/ecam/fuel_mode` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4907](../FA_A320/Cockpit.obj#L4907) |
| 82 | Pedestal | ECAM CP | Hyd | `laminar/A333/button/ecam/hyd_mode` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4909](../FA_A320/Cockpit.obj#L4909) |
| 83 | Pedestal | ECAM CP | Press | `laminar/A333/button/ecam/press_mode` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4911](../FA_A320/Cockpit.obj#L4911) |
| 84 | Pedestal | ECAM CP | RCL | `laminar/A333/button/ecam/rcl_mode` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4913](../FA_A320/Cockpit.obj#L4913) |
| 85 | Pedestal | ECAM CP | STS | `laminar/A333/button/ecam/sts_mode` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4915](../FA_A320/Cockpit.obj#L4915) |
| 86 | Pedestal | ECAM CP | TO Config | `laminar/A333/button/ecam/to_config_test` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4917](../FA_A320/Cockpit.obj#L4917) |
| 87 | Pedestal | ECAM CP | Wheel | `laminar/A333/button/ecam/wheel_mode` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4919](../FA_A320/Cockpit.obj#L4919) |
| 67 | Other | GEAR / BRAKES | Parking Brake On/Off | `sim/flight_controls/brakes_toggle_max` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4837](../FA_A320/Cockpit.obj#L4837) |
| 128 | Other | LIGHTS / SIGNS | Gear Up/Down | `sim/flight_controls/landing_gear_toggle` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [5024](../FA_A320/Cockpit.obj#L5024) |

## Összes kattintható terület, terület és panel szerint

### Overhead (90)

| # | Panel | Tooltip | Típus | Parancs / dataref | Forrás | Visszajelzés | Javítás | Sor |
|---|---|---|---|---|---|---|---|---|
| 24 | ADIRS | Adir 2 Toggle | command | `laminar/A333/buttons/adirs/adr2_toggle` | Lua: A333.switches | valószínű, kapcsolódó dataref (objects/FDButtons.obj) | – | [4745](../FA_A320/Cockpit.obj#L4745) |
| 27 | ADIRS | Adir 3 Toggle | command | `laminar/A333/buttons/adirs/adr3_toggle` | Lua: A333.switches | valószínű, kapcsolódó dataref (objects/FDButtons.obj) | – | [4751](../FA_A320/Cockpit.obj#L4751) |
| 21 | ADIRS | Adir 1 Toggle | command | `laminar/A333/buttons/adirs/adr1_toggle` | Lua: A333.switches | valószínű, kapcsolódó dataref (objects/FDButtons.obj) | – | [4739](../FA_A320/Cockpit.obj#L4739) |
| 26 | ADIRS | Adir 2 Knob | knob | `laminar/A333/knobs/adirs/ir2_knob_right`<br>`laminar/A333/knobs/adirs/ir2_knob_left` | Lua: A333.switches | igen (objects/FDButtons.obj) | – | [4749](../FA_A320/Cockpit.obj#L4749) |
| 29 | ADIRS | Adir 3 Knob | knob | `laminar/A333/knobs/adirs/ir3_knob_right`<br>`laminar/A333/knobs/adirs/ir3_knob_left` | Lua: A333.switches | igen (objects/FDButtons.obj) | – | [4755](../FA_A320/Cockpit.obj#L4755) |
| 23 | ADIRS | Adir 1 Knob | knob | `laminar/A333/knobs/adirs/ir1_knob_right`<br>`laminar/A333/knobs/adirs/ir1_knob_left` | Lua: A333.switches | igen (objects/FDButtons.obj) | – | [4743](../FA_A320/Cockpit.obj#L4743) |
| 25 | ADIRS | Ir 2 Toggle | command | `laminar/A333/buttons/adirs/ir2_toggle` | Lua: A333.switches | valószínű, kapcsolódó dataref (objects/FDButtons.obj) | – | [4747](../FA_A320/Cockpit.obj#L4747) |
| 28 | ADIRS | Ir 3 Toggle | command | `laminar/A333/buttons/adirs/ir3_toggle` | Lua: A333.switches | valószínű, kapcsolódó dataref (objects/FDButtons.obj) | – | [4753](../FA_A320/Cockpit.obj#L4753) |
| 22 | ADIRS | Ir 1 Toggle | command | `laminar/A333/buttons/adirs/ir1_toggle` | Lua: A333.switches | valószínű, kapcsolódó dataref (objects/FDButtons.obj) | – | [4741](../FA_A320/Cockpit.obj#L4741) |
| 100 | AIR COND / BLEED | Engine 1 Bleed Air | command | `sim/bleed_air/engine_1_toggle` | X-Plane + Lua: felülírja (A333.switches) | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4945](../FA_A320/Cockpit.obj#L4945) |
| 307 | AIR COND / BLEED | Ram Air | command | `laminar/A333/switches/ram_air_toggle` | Lua: A333.switches | igen (A320.acf) | – | [5409](../FA_A320/Cockpit.obj#L5409) |
| 103 | AIR COND / BLEED | Engine 2 Bleed Air | command | `sim/bleed_air/engine_2_toggle` | X-Plane + Lua: felülírja (A333.switches) | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4951](../FA_A320/Cockpit.obj#L4951) |
| 49 | AIR COND / BLEED | Cabine Fans On/Off | command | `laminar/A333/buttons/cabin_fan_tog` | Lua: A333.switches | valószínű, kapcsolódó dataref (A320.acf) | – | [4795](../FA_A320/Cockpit.obj#L4795) |
| 286 | AIR COND / BLEED | Pack 1 On/Off | command | `sim/bleed_air/pack_left_toggle` | X-Plane + Lua: kiegészíti (A333.switches) | igen (A320.acf) | – | [5367](../FA_A320/Cockpit.obj#L5367) |
| 285 | AIR COND / BLEED | Pack 2 On/Off | command | `sim/bleed_air/pack_right_toggle` | X-Plane + Lua: kiegészíti (A333.switches) | igen (A320.acf) | – | [5365](../FA_A320/Cockpit.obj#L5365) |
| 131 | AIR COND / BLEED | Hot Air On/Off | command | `laminar/A333/switches/hot_air1_toggle` | Lua: A333.switches | valószínű, kapcsolódó dataref (objects/FDButtons.obj) | – | [5031](../FA_A320/Cockpit.obj#L5031) |
| 132 | AIR COND / BLEED | Cargo Ventilation | command | `laminar/A333/buttons/cargo_cond/fwd_isol_valve_tog` | Lua: A333.switches | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [5033](../FA_A320/Cockpit.obj#L5033) |
| 133 | AIR COND / BLEED | Aft Iso Valve | command | `laminar/A333/buttons/cargo_cond/bulk_isol_valve_tog` | Lua: A333.switches | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [5035](../FA_A320/Cockpit.obj#L5035) |
| 304 | ANTI ICE | Wing Heat | command | `sim/ice/wing_tai_tog` | X-Plane: nem ellenőrzött | X-Plane | – | [5403](../FA_A320/Cockpit.obj#L5403) |
| 305 | ANTI ICE | Engine 1 Heat | command | `sim/ice/inlet_eai0_tog` | X-Plane: nem ellenőrzött | X-Plane | – | [5405](../FA_A320/Cockpit.obj#L5405) |
| 306 | ANTI ICE | Engine 1 Heat | command | `sim/ice/inlet_eai1_tog` | X-Plane: nem ellenőrzött | X-Plane | – | [5407](../FA_A320/Cockpit.obj#L5407) |
| 303 | ANTI ICE | Probe and Window Heat | command | `laminar/A333/buttons/probe_window_heat_toggle` | Lua: A333.switches | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [5401](../FA_A320/Cockpit.obj#L5401) |
| 33 | APU | APU Starter | command | `sim/electrical/APU_start` | X-Plane + Lua: kiegészíti (A333.switches) | igen (A320.acf) | – | [4763](../FA_A320/Cockpit.obj#L4763) |
| 32 | APU | APU Master | switch_ud | `sim/electrical/APU_on`<br>`sim/electrical/APU_off` | X-Plane + Lua: kiegészíti (A333.switches) | igen (A320.acf) | – | [4761](../FA_A320/Cockpit.obj#L4761) |
| 30 | APU | APU Bleed | command | `sim/bleed_air/apu_toggle` | X-Plane + Lua: felülírja (A333.switches) | igen (A320.acf) | – | [4757](../FA_A320/Cockpit.obj#L4757) |
| 31 | APU | Apu Generator On/Off | command | `laminar/A333/buttons/APU_gen_toggle` | Lua: A333.switches | igen (A320.acf) | – | [4759](../FA_A320/Cockpit.obj#L4759) |
| 95 | CALLS / EVAC | Emergency Call On/Off | command | `laminar/A333/buttons/call/emergency_toggle` | Lua: A333.switches | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4935](../FA_A320/Cockpit.obj#L4935) |
| 108 | CALLS / EVAC | Captain Evac Command | command | `laminar/A333/buttons/evac_command_tog` | Lua: A333.switches | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4961](../FA_A320/Cockpit.obj#L4961) |
| 129 | ELEC | Engine 1 Generator On/Off | command | `sim/electrical/generator_1_toggle` | X-Plane + Lua: kiegészíti (A333.switches) | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [5027](../FA_A320/Cockpit.obj#L5027) |
| 109 | ELEC | External GPU Power | command | `laminar/A333/buttons/external_powerA_toggle` | Lua: A333.switches | igen (A320.acf) | – | [4963](../FA_A320/Cockpit.obj#L4963) |
| 130 | ELEC | Engine 2 Generator On/Off | command | `sim/electrical/generator_2_toggle` | X-Plane + Lua: kiegészíti (A333.switches) | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [5029](../FA_A320/Cockpit.obj#L5029) |
| 66 | ELEC | Cross Tie electrical busses | command | `sim/electrical/cross_tie_toggle` | X-Plane + Lua: kiegészíti (A333.switches) | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4829](../FA_A320/Cockpit.obj#L4829) |
| 127 | ELEC | Galley & Cabine Elec | command | `laminar/A333/buttons/galley_toggle` | Lua: A333.switches | valószínű, kapcsolódó dataref (objects/FDButtons.obj) | – | [5015](../FA_A320/Cockpit.obj#L5015) |
| 1 | ELEC | Ac Ess Feed Alternate | command | `laminar/A333/buttons/ACESSFeed_toggle` | Lua: A333.switches | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4699](../FA_A320/Cockpit.obj#L4699) |
| 44 | ELEC | Battery 1 Switch | command | `sim/electrical/battery_1_toggle` | X-Plane + Lua: kiegészíti (A333.switches) | igen (A320.acf) | – | [4785](../FA_A320/Cockpit.obj#L4785) |
| 45 | ELEC | Battery 2 Switch | command | `sim/electrical/battery_2_toggle` | X-Plane + Lua: kiegészíti (A333.switches) | igen (A320.acf) | – | [4787](../FA_A320/Cockpit.obj#L4787) |
| 64 | ELEC | Commercial Elec | command | `laminar/A333/buttons/commercial_toggle` | Lua: A333.switches | valószínű, kapcsolódó dataref (objects/FDButtons.obj) | – | [4825](../FA_A320/Cockpit.obj#L4825) |
| 321 | FCU / EFIS | GPWS Terrain | command | `laminar/A333/buttons/gpws/terr_toggle` | Lua: A333.switches | valószínű, kapcsolódó dataref (objects/FDButtons.obj) | – | [5445](../FA_A320/Cockpit.obj#L5445) |
| 298 | FIRE | APU AGENT | command | `laminar/A333/fire/buttons/apu_agent_push` | Lua: A333.fire | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [5391](../FA_A320/Cockpit.obj#L5391) |
| 294 | FIRE | APU FIRE TEST | command | `laminar/A333/fire/buttons/apu_fire_test_push` | Lua: A333.fire | igen (objects/FDButtons.obj) | – | [5383](../FA_A320/Cockpit.obj#L5383) |
| 295 | FIRE | ENG 2 FIRE TEST | command | `laminar/A333/fire/buttons/eng2_fire_test_push` | Lua: A333.fire | X-Plane parancsot hív | – | [5385](../FA_A320/Cockpit.obj#L5385) |
| 293 | FIRE | ENG 1 FIRE TEST | command | `laminar/A333/fire/buttons/eng1_fire_test_push` | Lua: A333.fire | X-Plane parancsot hív | – | [5381](../FA_A320/Cockpit.obj#L5381) |
| 290 | FIRE | ENG 1 FIRE P/B | command | `laminar/A333/fire/switches/engine1_fire_pb` | Lua: A333.switches | X-Plane parancsot hív | – | [5375](../FA_A320/Cockpit.obj#L5375) |
| 292 | FIRE | ENG 2 FIRE P/B | command | `laminar/A333/fire/switches/engine2_fire_pb` | Lua: A333.switches | X-Plane parancsot hív | – | [5379](../FA_A320/Cockpit.obj#L5379) |
| 291 | FIRE | APU FIRE P/B | command | `laminar/A333/fire/switches/apu_fire_pb` | Lua: A333.switches | X-Plane parancsot hív | – | [5377](../FA_A320/Cockpit.obj#L5377) |
| 296 | FIRE | ENG 1 AGENT 1 | command | `laminar/A333/fire/buttons/eng1_agent1_push` | Lua: A333.fire | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [5387](../FA_A320/Cockpit.obj#L5387) |
| 297 | FIRE | ENG 1 AGENT 2 | command | `laminar/A333/fire/buttons/eng1_agent2_push` | Lua: A333.fire | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [5389](../FA_A320/Cockpit.obj#L5389) |
| 299 | FIRE | ENG 2 AGENT 1 | command | `laminar/A333/fire/buttons/eng2_agent1_push` | Lua: A333.fire | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [5393](../FA_A320/Cockpit.obj#L5393) |
| 300 | FIRE | ENG 2 AGENT 2 | command | `laminar/A333/fire/buttons/eng2_agent2_push` | Lua: A333.fire | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [5395](../FA_A320/Cockpit.obj#L5395) |
| 112 | FLAPS / SPEEDBRAKE | GPWS Flap Mode | command | `laminar/A333/buttons/gpws/flap_mode_toggle` | Lua: A333.switches | valószínű, kapcsolódó dataref (objects/FDButtons.obj) | – | [4969](../FA_A320/Cockpit.obj#L4969) |
| 135 | FLT CTL | Elac 2 | command | `laminar/A333/buttons/fcc/prim2_toggle` | Lua: A333.switches | igen (A320.acf, objects/FDButtons.obj) | Ellenőrizni | [5039](../FA_A320/Cockpit.obj#L5039) |
| 136 | FLT CTL | Sec 2 | command | `laminar/A333/buttons/fcc/sec2_toggle` | Lua: A333.switches | igen (A320.acf, objects/FDButtons.obj) | – | [5041](../FA_A320/Cockpit.obj#L5041) |
| 134 | FLT CTL | Fac 2 | command | `laminar/A333/buttons/fcc/prim3_toggle` | Lua: A333.switches | igen (A320.acf, objects/FDButtons.obj) | Ellenőrizni | [5037](../FA_A320/Cockpit.obj#L5037) |
| 115 | FLT CTL | Flight Computer Prim 1 On/Off | command | `laminar/A333/buttons/fcc/prim1_toggle` | Lua: A333.switches | igen (A320.acf) | – | [4991](../FA_A320/Cockpit.obj#L4991) |
| 114 | FLT CTL | Flight Computer Sec 1 On/Off | command | `laminar/A333/buttons/fcc/sec1_toggle` | Lua: A333.switches | igen (A320.acf) | – | [4989](../FA_A320/Cockpit.obj#L4989) |
| 335 | FLT CTL | Yaw Damper On/Off | command | `sim/systems/yaw_damper_toggle` | X-Plane + Lua: kiegészíti (A333.switches) | igen (objects/FDButtons.obj) | – | [5508](../FA_A320/Cockpit.obj#L5508) |
| 121 | FUEL | Left 1 Fuel Pump On/Off | command | `laminar/A333/switches/left1_pump_toggle` | Lua: A333.switches | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [5003](../FA_A320/Cockpit.obj#L5003) |
| 120 | FUEL | Right 1 Fuel Pump On/Off | command | `laminar/A333/switches/right1_pump_toggle` | Lua: A333.switches | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [5001](../FA_A320/Cockpit.obj#L5001) |
| 118 | FUEL | Center Left Fuel Pump On/Off | command | `laminar/A333/switches/center_left_pump_toggle` | Lua: A333.switches | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4997](../FA_A320/Cockpit.obj#L4997) |
| 124 | FUEL | Trim Fuel tank fwd xfer On/Off | command | `laminar/A333/switches/trim_xfr_toggle` | Lua: A333.switches | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [5009](../FA_A320/Cockpit.obj#L5009) |
| 119 | FUEL | Center Right Fuel Pump On/Off | command | `laminar/A333/switches/center_right_pump_toggle` | Lua: A333.switches | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4999](../FA_A320/Cockpit.obj#L4999) |
| 123 | FUEL | Left 2 Fuel Pump On/Off | command | `laminar/A333/switches/left2_pump_toggle` | Lua: A333.switches | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [5007](../FA_A320/Cockpit.obj#L5007) |
| 122 | FUEL | Right 2 Fuel Pump On/Off | command | `laminar/A333/switches/right2_pump_toggle` | Lua: A333.switches | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [5005](../FA_A320/Cockpit.obj#L5005) |
| 125 | FUEL | Wing XFeed On/Off | command | `laminar/A333/switches/wing_x_feed_toggle` | Lua: A333.switches | valószínű, kapcsolódó dataref (objects/FDButtons.obj) | – | [5011](../FA_A320/Cockpit.obj#L5011) |
| 317 | GPWS | GPWS Sys | command | `laminar/A333/buttons/gpws/sys_toggle` | Lua: A333.switches | valószínű, kapcsolódó dataref (objects/FDButtons.obj) | – | [5437](../FA_A320/Cockpit.obj#L5437) |
| 126 | GPWS | GPWS GS Mode | command | `laminar/A333/buttons/gpws/gs_mode_toggle` | Lua: A333.switches | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [5013](../FA_A320/Cockpit.obj#L5013) |
| 101 | HYD | Engine 1 Hydraulic Pump On/Off | command | `sim/flight_controls/hydraulic_eng1A_tog` | X-Plane + Lua: kiegészíti (A333.switches) | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4947](../FA_A320/Cockpit.obj#L4947) |
| 106 | HYD | Blue Electric Hydraulic Pump On/Off | command | `laminar/A330/buttons/hyd/elec_blue_toggle` | Lua: A333.switches | valószínű, kapcsolódó dataref (A320.acf, objects/FDButtons.obj) | – | [4957](../FA_A320/Cockpit.obj#L4957) |
| 104 | HYD | Engine 2 Hydraulic Pump On/Off | command | `sim/flight_controls/hydraulic_eng2B_tog` | X-Plane + Lua: kiegészíti (A333.switches) | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4953](../FA_A320/Cockpit.obj#L4953) |
| 99 | HYD | Yellow Electric Hydraulic Pump On/Off | command | `laminar/A330/buttons/hyd/elec_yellow_toggle` | Lua: A333.switches | valószínű, kapcsolódó dataref (A320.acf, objects/FDButtons.obj) | – | [4943](../FA_A320/Cockpit.obj#L4943) |
| 98 | HYD | Green Electric Hydraulic Pump On/Off | command | `laminar/A330/buttons/hyd/elec_green_toggle` | Lua: A333.switches | valószínű, kapcsolódó dataref (A320.acf, objects/FDButtons.obj) | – | [4941](../FA_A320/Cockpit.obj#L4941) |
| 96 | LIGHTS / SIGNS | Emer Exit Light Down | command | `laminar/A333/toggle_switch/emer_exit_lt_dn` | Lua: A333.lighting | igen (objects/FDButtons.obj) | – | [4937](../FA_A320/Cockpit.obj#L4937) |
| 309 | LIGHTS / SIGNS | Seatbelt Switch Down | command | `laminar/A333/switches/seatbelt_signs_dn` | Lua: A333.switches | igen (objects/FDButtons.obj) | – | [5421](../FA_A320/Cockpit.obj#L5421) |
| 281 | LIGHTS / SIGNS | NoSmoke Switch Down | command | `laminar/A333/switches/smoking_signs_dn` | Lua: A333.switches | nincs: a datarefjeit egy OBJ sem használja | Ellenőrizni; X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [5332](../FA_A320/Cockpit.obj#L5332) |
| 320 | LIGHTS / SIGNS | Landing Light L | command | `sim/lights/landing_01_light_tog` | X-Plane: nem ellenőrzött | X-Plane | – | [5443](../FA_A320/Cockpit.obj#L5443) |
| 319 | LIGHTS / SIGNS | Landing Light R | command | `sim/lights/landing_03_light_tog` | X-Plane: nem ellenőrzött | X-Plane | – | [5441](../FA_A320/Cockpit.obj#L5441) |
| 318 | LIGHTS / SIGNS | Taxi Light Switch | command | `sim/lights/taxi_lights_toggle` | X-Plane: nem ellenőrzött | X-Plane | – | [5439](../FA_A320/Cockpit.obj#L5439) |
| 97 | LIGHTS / SIGNS | Emer Exit Light Up | command | `laminar/A333/toggle_switch/emer_exit_lt_up` | Lua: A333.lighting | igen (objects/FDButtons.obj) | – | [4939](../FA_A320/Cockpit.obj#L4939) |
| 310 | LIGHTS / SIGNS | Seatbelt Switch Up | command | `laminar/A333/switches/seatbelt_signs_up` | Lua: A333.switches | igen (objects/FDButtons.obj) | – | [5423](../FA_A320/Cockpit.obj#L5423) |
| 282 | LIGHTS / SIGNS | NoSmoke Switch Up | command | `laminar/A333/switches/smoking_signs_up` | Lua: A333.switches | nincs: a datarefjeit egy OBJ sem használja | Ellenőrizni; X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [5334](../FA_A320/Cockpit.obj#L5334) |
| 47 | LIGHTS / SIGNS | Nav and Logo Light Switch | command | `laminar/A333/toggle_switch/nav_light_pos_dn` | Lua: A333.lighting | igen (objects/FDButtons.obj) | – | [4791](../FA_A320/Cockpit.obj#L4791) |
| 313 | LIGHTS / SIGNS | Strobe Light Switch | command | `laminar/A333/toggle_switch/strobe_pos_dn` | Lua: A333.lighting | igen (objects/FDButtons.obj) | – | [5429](../FA_A320/Cockpit.obj#L5429) |
| 315 | LIGHTS / SIGNS | Dome Light Switch Down | command | `laminar/A333/toggle_switch/dome_bright_dn` | Lua: A333.lighting | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [5433](../FA_A320/Cockpit.obj#L5433) |
| 46 | LIGHTS / SIGNS | Beacon Light Switch | command | `sim/lights/beacon_lights_toggle` | X-Plane: nem ellenőrzött | X-Plane | – | [4789](../FA_A320/Cockpit.obj#L4789) |
| 280 | LIGHTS / SIGNS | Nav and Logo Light Switch | command | `laminar/A333/toggle_switch/nav_light_pos_up` | Lua: A333.lighting | igen (objects/FDButtons.obj) | – | [5330](../FA_A320/Cockpit.obj#L5330) |
| 314 | LIGHTS / SIGNS | Strobe Light Switch Up | command | `laminar/A333/toggle_switch/strobe_pos_up` | Lua: A333.lighting | igen (objects/FDButtons.obj) | – | [5431](../FA_A320/Cockpit.obj#L5431) |
| 316 | LIGHTS / SIGNS | Dome Light Switch Up | command | `laminar/A333/toggle_switch/dome_bright_up` | Lua: A333.lighting | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [5435](../FA_A320/Cockpit.obj#L5435) |
| 65 | OXY | Crew Oxygen On/Off | command | `sim/oxy/crew_valve_toggle` | X-Plane + Lua: kiegészíti (A333.switches) | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4827](../FA_A320/Cockpit.obj#L4827) |
| 334 | WIPERS | Wiper Right | knob | `sim/systems/wipers2_up`<br>`sim/systems/wipers2_dn` | X-Plane + Lua: felülírja (A333.switches) | igen (objects/FDButtons.obj) | – | [5506](../FA_A320/Cockpit.obj#L5506) |
| 333 | WIPERS | Wiper Left | knob | `sim/systems/wipers_up`<br>`sim/systems/wipers_dn` | X-Plane + Lua: felülírja (A333.switches) | igen (objects/FDButtons.obj) | – | [5488](../FA_A320/Cockpit.obj#L5488) |

### Glareshield (FCU/EFIS) (38)

| # | Panel | Tooltip | Típus | Parancs / dataref | Forrás | Visszajelzés | Javítás | Sor |
|---|---|---|---|---|---|---|---|---|
| 289 | AVITAB | Turn Tablet On / Off | toggle | `avitab/panel_powered` | AviTab plugin |  | – | [5373](../FA_A320/Cockpit.obj#L5373) |
| 51 | CLOCK | Chrono Cycle | command | `sim/instruments/chrono3_cycle` | X-Plane: nem ellenőrzött | X-Plane | – | [4799](../FA_A320/Cockpit.obj#L4799) |
| 50 | CLOCK | Chrono Cycle | command | `sim/instruments/chrono2_cycle` | X-Plane: nem ellenőrzött | X-Plane | – | [4797](../FA_A320/Cockpit.obj#L4797) |
| 17 | FCU / EFIS | Knots / Mach mode | command | `sim/autopilot/knots_mach_toggle` | X-Plane + Lua: kiegészíti (A333.autopilot) | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4731](../FA_A320/Cockpit.obj#L4731) |
| 2 | FCU / EFIS | AP1 Switch | command | `sim/autopilot/servos_toggle` | X-Plane + Lua: kiegészíti (A333.autopilot) | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4701](../FA_A320/Cockpit.obj#L4701) |
| 3 | FCU / EFIS | AP2 Switch | command | `sim/autopilot/servos2_toggle` | X-Plane + Lua: kiegészíti (A333.autopilot) | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4703](../FA_A320/Cockpit.obj#L4703) |
| 38 | FCU / EFIS | Baro InHg / Hpa | knob | `laminar/A333/knob/baro/capt_inHg`<br>`laminar/A333/knob/baro/capt_hPa` | Lua: A333.switches | igen (A320.acf) | – | [4773](../FA_A320/Cockpit.obj#L4773) |
| 39 | FCU / EFIS | Baro InHg / Hpa | knob | `laminar/A333/knob/baro/capt_hPa`<br>`laminar/A333/knob/baro/capt_inHg` | Lua: A333.switches | igen (A320.acf) | – | [4775](../FA_A320/Cockpit.obj#L4775) |
| 12 | FCU / EFIS | Localizer | command | `sim/autopilot/NAV` | X-Plane + Lua: kiegészíti (A333.autopilot) | nincs: a datarefjeit egy OBJ sem használja | Ellenőrizni; X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4721](../FA_A320/Cockpit.obj#L4721) |
| 37 | FCU / EFIS | Auto Throttle Switch | command | `laminar/A333/autopilot/a_thr_toggle` | Lua: A333.autopilot | igen (A320.acf) | – | [4771](../FA_A320/Cockpit.obj#L4771) |
| 5 | FCU / EFIS | Exped | command | `sim/autopilot/altitude_hold` | X-Plane + Lua: kiegészíti (A333.autopilot) | nincs: a datarefjeit egy OBJ sem használja | Ellenőrizni; X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4707](../FA_A320/Cockpit.obj#L4707) |
| 19 | FCU / EFIS | Approach Mode | command | `sim/autopilot/approach` | X-Plane + Lua: kiegészíti (A333.autopilot) | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4735](../FA_A320/Cockpit.obj#L4735) |
| 110 | FCU / EFIS | FD bars On/Off | command | `sim/autopilot/fdir_command_bars_toggle` | X-Plane + Lua: kiegészíti (A333.switches) | igen (objects/FDButtons.obj) | – | [4965](../FA_A320/Cockpit.obj#L4965) |
| 111 | FCU / EFIS | FD 2 bars On/Off | command | `sim/autopilot/fdir2_command_bars_toggle` | X-Plane + Lua: kiegészíti (A333.switches) | igen (objects/FDButtons.obj) | – | [4967](../FA_A320/Cockpit.obj#L4967) |
| 10 | FCU / EFIS | Glidescope Mode Toggle | command | `laminar/A333/buttons/capt_ils_bars_push` | Lua: A333.switches | igen (A320.acf) | – | [4717](../FA_A320/Cockpit.obj#L4717) |
| 11 | FCU / EFIS | Glidescope Mode Toggle | command | `laminar/A333/buttons/fo_ils_bars_push` | Lua: A333.switches | igen (A320.acf) | – | [4719](../FA_A320/Cockpit.obj#L4719) |
| 93 | FCU / EFIS | MFD Mode Up/Down | knob | `laminar/A333/knobs/capt_EFIS_knob_right`<br>`laminar/A333/knobs/capt_EFIS_knob_left` | Lua: A333.switches | igen (objects/FDButtons.obj) | Ellenőrizni | [4931](../FA_A320/Cockpit.obj#L4931) |
| 94 | FCU / EFIS | MFD Zoom In/Out | knob | `sim/instruments/map_zoom_out`<br>`sim/instruments/map_zoom_in` | X-Plane: nem ellenőrzött | X-Plane | – | [4933](../FA_A320/Cockpit.obj#L4933) |
| 91 | FCU / EFIS | MFD Zoom In/Out | knob | `sim/instruments/map_copilot_zoom_out`<br>`sim/instruments/map_copilot_zoom_in` | X-Plane: nem ellenőrzött | X-Plane | – | [4927](../FA_A320/Cockpit.obj#L4927) |
| 90 | FCU / EFIS | MFD Mode Up/Down | knob | `laminar/A333/knobs/fo_EFIS_knob_right`<br>`laminar/A333/knobs/fo_EFIS_knob_left` | Lua: A333.switches | nincs: a datarefjeit egy OBJ sem használja | Ellenőrizni; X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4925](../FA_A320/Cockpit.obj#L4925) |
| 20 | FCU / EFIS | Select Vertical Speed | switch_lr | `sim/autopilot/vertical_speed_up`<br>`sim/autopilot/vertical_speed_down` | X-Plane + Lua: kiegészíti (A333.autopilot) | igen (A320.acf) | – | [4737](../FA_A320/Cockpit.obj#L4737) |
| 14 | FCU / EFIS | Select Heading | switch_lr | `sim/autopilot/heading_up`<br>`sim/autopilot/heading_down` | X-Plane + Lua: kiegészíti (A333.autopilot) | igen (A320.acf) | – | [4725](../FA_A320/Cockpit.obj#L4725) |
| 16 | FCU / EFIS | VS / FPA Mode | command | `sim/autopilot/alt_vs` | X-Plane: nem ellenőrzött | X-Plane | – | [4729](../FA_A320/Cockpit.obj#L4729) |
| 312 | FCU / EFIS | Select Speed | switch_lr | `sim/autopilot/airspeed_up`<br>`sim/autopilot/airspeed_down` | X-Plane + Lua: kiegészíti (A333.autopilot) | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [5427](../FA_A320/Cockpit.obj#L5427) |
| 6 | FCU / EFIS | Select Alt | switch_lr | `sim/autopilot/altitude_up`<br>`sim/autopilot/altitude_down` | X-Plane + Lua: kiegészíti (A333.autopilot) | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4709](../FA_A320/Cockpit.obj#L4709) |
| 18 | FCU / EFIS | AT Vnav Mode | command | `sim/autopilot/spd_intv` | X-Plane: nem ellenőrzött | X-Plane | Ellenőrizni | [4733](../FA_A320/Cockpit.obj#L4733) |
| 7 | FCU / EFIS | FMS Mode | command | `sim/autopilot/FMS` | X-Plane: nem ellenőrzött | X-Plane | – | [4711](../FA_A320/Cockpit.obj#L4711) |
| 4 | FCU / EFIS | Vertical Speed Hold | command | `sim/autopilot/alt_vs` | X-Plane: nem ellenőrzött | X-Plane | Ellenőrizni | [4705](../FA_A320/Cockpit.obj#L4705) |
| 9 | FCU / EFIS | AT Speed Mode | command | `sim/autopilot/autothrottle_on` | X-Plane: nem ellenőrzött | X-Plane | Ellenőrizni | [4715](../FA_A320/Cockpit.obj#L4715) |
| 13 | FCU / EFIS | Heading Mode | command | `sim/autopilot/heading` | X-Plane: nem ellenőrzött | X-Plane | – | [4723](../FA_A320/Cockpit.obj#L4723) |
| 15 | FCU / EFIS | Heading Mode | command | `sim/autopilot/gpss` | X-Plane: nem ellenőrzött | X-Plane | Ellenőrizni | [4727](../FA_A320/Cockpit.obj#L4727) |
| 42 | FCU / EFIS | Baro Up/Down | knob | `sim/instruments/barometer_up`<br>`sim/instruments/barometer_down` | X-Plane + Lua: felülírja (A333.switches) | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4781](../FA_A320/Cockpit.obj#L4781) |
| 43 | FCU / EFIS | Baro Up/Down | knob | `sim/instruments/barometer_copilot_up`<br>`sim/instruments/barometer_copilot_down` | X-Plane + Lua: felülírja (A333.switches) | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4783](../FA_A320/Cockpit.obj#L4783) |
| 40 | FCU / EFIS | Baro STD | command | `sim/instruments/barometer_std` | X-Plane: nem ellenőrzött | X-Plane | – | [4777](../FA_A320/Cockpit.obj#L4777) |
| 41 | FCU / EFIS | Baro STD | command | `sim/instruments/barometer_copilot_std` | X-Plane: nem ellenőrzött | X-Plane | – | [4779](../FA_A320/Cockpit.obj#L4779) |
| 8 | FCU / EFIS | Level Change | command | `sim/autopilot/level_change` | X-Plane: nem ellenőrzött | X-Plane | – | [4713](../FA_A320/Cockpit.obj#L4713) |
| 278 | LIGHTS / SIGNS |  | command | `sim/annunciator/clear_master_warning` | X-Plane + Lua: kiegészíti (A333.ecam_fws) | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [5326](../FA_A320/Cockpit.obj#L5326) |
| 277 | LIGHTS / SIGNS |  | command | `sim/annunciator/clear_master_caution` | X-Plane + Lua: kiegészíti (A333.ecam_fws) | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [5324](../FA_A320/Cockpit.obj#L5324) |

### Main panel (19)

| # | Panel | Tooltip | Típus | Parancs / dataref | Forrás | Visszajelzés | Javítás | Sor |
|---|---|---|---|---|---|---|---|---|
| 55 | CLOCK | Chrono Reset | command | `sim/instruments/chrono1_reset` | X-Plane: nem ellenőrzött | X-Plane | – | [4807](../FA_A320/Cockpit.obj#L4807) |
| 56 | CLOCK | Chrono Start/Stop | command | `sim/instruments/chrono1_start_stop` | X-Plane: nem ellenőrzött | X-Plane | – | [4809](../FA_A320/Cockpit.obj#L4809) |
| 52 | CLOCK | Chrono Date Show | command | `sim/instruments/timer_show_date` | X-Plane: nem ellenőrzött | X-Plane | – | [4801](../FA_A320/Cockpit.obj#L4801) |
| 54 | CLOCK | Chrono Start/Stop | command | `laminar/A333/clock/ET_run_stop_reset_dn` | Lua: A333.chronos | igen (A320.acf) | – | [4805](../FA_A320/Cockpit.obj#L4805) |
| 53 | CLOCK | Chrono Start/Stop | command | `laminar/A333/clock/ET_run_stop_reset_up` | Lua: A333.chronos | igen (A320.acf) | – | [4803](../FA_A320/Cockpit.obj#L4803) |
| 92 | FCU / EFIS | Terrain MFD On/Off | command | `sim/instruments/EFIS_copilot_terr` | X-Plane + Lua: felülírja (A333.switches) | nincs: a datarefjeit egy OBJ sem használja | Ellenőrizni; X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4929](../FA_A320/Cockpit.obj#L4929) |
| 89 | FCU / EFIS | Stby Baro Change | knob | `sim/instruments/barometer_stby_up`<br>`sim/instruments/barometer_stby_down` | X-Plane: nem ellenőrzött | X-Plane | – | [4923](../FA_A320/Cockpit.obj#L4923) |
| 88 | FCU / EFIS | Terrain MFD On/Off | command | `sim/instruments/EFIS_terr` | X-Plane + Lua: felülírja (A333.switches) | nincs: a datarefjeit egy OBJ sem használja | Ellenőrizni; X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4921](../FA_A320/Cockpit.obj#L4921) |
| 48 | GEAR / BRAKES | Brake Cooling Fan | command | `laminar/A333/buttons/gear/brake_fan_tog` | Lua: A333.switches | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4793](../FA_A320/Cockpit.obj#L4793) |
| 279 | GEAR / BRAKES | Nosewheel Steering On/Off | switch_ud | `sim/flight_controls/nwheel_steer_on`<br>`sim/flight_controls/nwheel_steer_off` | X-Plane: nem ellenőrzött | X-Plane | Ellenőrizni | [5328](../FA_A320/Cockpit.obj#L5328) |
| 36 | GEAR / BRAKES | AutoBrake Lo | command | `sim/flight_controls/brakes_1_auto` | X-Plane + Lua: felülírja (A333.switches) | igen (A320.acf) | – | [4769](../FA_A320/Cockpit.obj#L4769) |
| 35 | GEAR / BRAKES | AutoBrake Med | command | `sim/flight_controls/brakes_2_auto` | X-Plane + Lua: felülírja (A333.switches) | igen (A320.acf) | – | [4767](../FA_A320/Cockpit.obj#L4767) |
| 34 | GEAR / BRAKES | AutoBrake Max | command | `sim/flight_controls/brakes_rto_auto` | X-Plane + Lua: felülírja (A333.switches) | igen (A320.acf) | – | [4765](../FA_A320/Cockpit.obj#L4765) |
| 283 | LIGHTS / SIGNS | PFD Brightness Down | command | `laminar/A333/buttons/capt_pfd_brightness_dn` | Lua: A333.lighting | igen (objects/FDButtons.obj, objects/FDMain.obj) | – | [5361](../FA_A320/Cockpit.obj#L5361) |
| 284 | LIGHTS / SIGNS | PFD Brightness Up | command | `laminar/A333/buttons/capt_pfd_brightness_up` | Lua: A333.lighting | igen (objects/FDButtons.obj, objects/FDMain.obj) | – | [5363](../FA_A320/Cockpit.obj#L5363) |
| 302 | LIGHTS / SIGNS | Tablet DIM | command | `laminar/A333/buttons/tablet_brightness_dn` | Lua: A333.lighting | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [5399](../FA_A320/Cockpit.obj#L5399) |
| 301 | LIGHTS / SIGNS | Tablet BRT | command | `laminar/A333/buttons/tablet_brightness_up` | Lua: A333.lighting | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [5397](../FA_A320/Cockpit.obj#L5397) |
| 288 | LIVERY | Next Livery | command | `sim/operation/next_livery` | X-Plane: nem ellenőrzött | X-Plane | – | [5371](../FA_A320/Cockpit.obj#L5371) |
| 287 | LIVERY | Previous Livery | command | `sim/operation/prev_livery` | X-Plane: nem ellenőrzött | X-Plane | – | [5369](../FA_A320/Cockpit.obj#L5369) |

### Pedestal (183)

| # | Panel | Tooltip | Típus | Parancs / dataref | Forrás | Visszajelzés | Javítás | Sor |
|---|---|---|---|---|---|---|---|---|
| 323 | ATC / XPDR | 1 | command | `sim/transponder/transponder_digit_1` | X-Plane + Lua: kiegészíti (A333.transponder) | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [5468](../FA_A320/Cockpit.obj#L5468) |
| 324 | ATC / XPDR | 2 | command | `sim/transponder/transponder_digit_2` | X-Plane + Lua: kiegészíti (A333.transponder) | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [5470](../FA_A320/Cockpit.obj#L5470) |
| 325 | ATC / XPDR | 3 | command | `sim/transponder/transponder_digit_3` | X-Plane + Lua: kiegészíti (A333.transponder) | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [5472](../FA_A320/Cockpit.obj#L5472) |
| 332 | ATC / XPDR | IDENT | command | `sim/transponder/transponder_ident` | X-Plane + Lua: kiegészíti (A333.transponder) | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [5486](../FA_A320/Cockpit.obj#L5486) |
| 326 | ATC / XPDR | 4 | command | `sim/transponder/transponder_digit_4` | X-Plane + Lua: kiegészíti (A333.transponder) | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [5474](../FA_A320/Cockpit.obj#L5474) |
| 327 | ATC / XPDR | 5 | command | `sim/transponder/transponder_digit_5` | X-Plane + Lua: kiegészíti (A333.transponder) | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [5476](../FA_A320/Cockpit.obj#L5476) |
| 328 | ATC / XPDR | 6 | command | `sim/transponder/transponder_digit_6` | X-Plane + Lua: kiegészíti (A333.transponder) | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [5478](../FA_A320/Cockpit.obj#L5478) |
| 322 | ATC / XPDR | 0 | command | `sim/transponder/transponder_digit_0` | X-Plane + Lua: kiegészíti (A333.transponder) | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [5466](../FA_A320/Cockpit.obj#L5466) |
| 330 | ATC / XPDR | CLR | command | `sim/transponder/transponder_CLR` | X-Plane + Lua: kiegészíti (A333.transponder) | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [5482](../FA_A320/Cockpit.obj#L5482) |
| 329 | ATC / XPDR | 7 | command | `sim/transponder/transponder_digit_7` | X-Plane + Lua: kiegészíti (A333.transponder) | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [5480](../FA_A320/Cockpit.obj#L5480) |
| 331 | ATC / XPDR | Transponder Mode Up/Down | knob | `sim/transponder/transponder_up`<br>`sim/transponder/transponder_dn` | X-Plane: nem ellenőrzött | X-Plane | – | [5484](../FA_A320/Cockpit.obj#L5484) |
| 57 | DOOR | Cockpit Door | switch_ud | `laminar/A333/switches/cockpit_door_lock_up`<br>`laminar/A333/switches/cockpit_door_lock_dn` | Lua: A333.switches | igen (objects/FDButtons.obj) | – | [4811](../FA_A320/Cockpit.obj#L4811) |
| 86 | ECAM CP | TO Config | command | `laminar/A333/button/ecam/to_config_test` | Lua: A333.switches | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4917](../FA_A320/Cockpit.obj#L4917) |
| 78 | ECAM CP | Emer Cancel | command | `laminar/A333/button/ecam/emer_cancel` | Lua: A333.switches | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4901](../FA_A320/Cockpit.obj#L4901) |
| 79 | ECAM CP | Eng | command | `laminar/A333/button/ecam/eng_mode` | Lua: A333.switches | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4903](../FA_A320/Cockpit.obj#L4903) |
| 72 | ECAM CP | Bleed | command | `laminar/A333/button/ecam/bleed_mode` | Lua: A333.switches | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4889](../FA_A320/Cockpit.obj#L4889) |
| 83 | ECAM CP | Press | command | `laminar/A333/button/ecam/press_mode` | Lua: A333.switches | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4911](../FA_A320/Cockpit.obj#L4911) |
| 77 | ECAM CP | Elec | command | `laminar/A333/button/ecam/elec_mode` | Lua: A333.switches | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4899](../FA_A320/Cockpit.obj#L4899) |
| 82 | ECAM CP | Hyd | command | `laminar/A333/button/ecam/hyd_mode` | Lua: A333.switches | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4909](../FA_A320/Cockpit.obj#L4909) |
| 81 | ECAM CP | Fuel | command | `laminar/A333/button/ecam/fuel_mode` | Lua: A333.switches | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4907](../FA_A320/Cockpit.obj#L4907) |
| 71 | ECAM CP | APU | command | `laminar/A333/button/ecam/apu_mode` | Lua: A333.switches | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4887](../FA_A320/Cockpit.obj#L4887) |
| 75 | ECAM CP | Cond | command | `laminar/A333/button/ecam/cond_mode` | Lua: A333.switches | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4895](../FA_A320/Cockpit.obj#L4895) |
| 76 | ECAM CP | Door | command | `laminar/A333/button/ecam/door_mode` | Lua: A333.switches | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4897](../FA_A320/Cockpit.obj#L4897) |
| 87 | ECAM CP | Wheel | command | `laminar/A333/button/ecam/wheel_mode` | Lua: A333.switches | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4919](../FA_A320/Cockpit.obj#L4919) |
| 80 | ECAM CP | F/Ctl | command | `laminar/A333/button/ecam/f_ctl_mode` | Lua: A333.switches | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4905](../FA_A320/Cockpit.obj#L4905) |
| 70 | ECAM CP | All | command | `laminar/A333/button/ecam/all_mode` | Lua: A333.switches | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4885](../FA_A320/Cockpit.obj#L4885) |
| 73 | ECAM CP | Clr Capt | command | `laminar/A333/button/ecam/clr_capt` | Lua: A333.switches | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4891](../FA_A320/Cockpit.obj#L4891) |
| 85 | ECAM CP | STS | command | `laminar/A333/button/ecam/sts_mode` | Lua: A333.switches | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4915](../FA_A320/Cockpit.obj#L4915) |
| 84 | ECAM CP | RCL | command | `laminar/A333/button/ecam/rcl_mode` | Lua: A333.switches | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4913](../FA_A320/Cockpit.obj#L4913) |
| 74 | ECAM CP | Clr FO | command | `laminar/A333/button/ecam/clr_fo` | Lua: A333.switches | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4893](../FA_A320/Cockpit.obj#L4893) |
| 102 | ENG | Engine 1 Start / Shutdown | knob | `sim/starters/engage_starter_1`<br>`sim/starters/shut_down_1` | X-Plane + Lua: kiegészíti (A333.switches) | igen (objects/FDMain.obj) | – | [4949](../FA_A320/Cockpit.obj#L4949) |
| 105 | ENG | Engine 2 Start / Shutdown | knob | `sim/starters/engage_starter_2`<br>`sim/starters/shut_down_2` | X-Plane + Lua: kiegészíti (A333.switches) | igen (objects/FDMain.obj) | – | [4955](../FA_A320/Cockpit.obj#L4955) |
| 107 | ENG | Engine Mode | knob | `laminar/A333/switch/eng_mode_right`<br>`laminar/A333/switch/eng_mode_left` | Lua: A333.switches | igen (objects/FDButtons.obj) | Ellenőrizni | [4959](../FA_A320/Cockpit.obj#L4959) |
| 311 | GEAR / BRAKES | Speedbrake | knob | `sim/flight_controls/speed_brakes_up_one`<br>`sim/flight_controls/speed_brakes_down_one` | X-Plane: nem ellenőrzött | X-Plane | Ellenőrizni | [5425](../FA_A320/Cockpit.obj#L5425) |
| 116 | LIGHTS / SIGNS | FloodLight Main Panel | drag_axis | `sim/cockpit2/switches/panel_brightness_ratio[1]` | X-Plane dataref | X-Plane | – | [4993](../FA_A320/Cockpit.obj#L4993) |
| 117 | LIGHTS / SIGNS | FloodLight Pedestal | drag_axis | `sim/cockpit2/switches/panel_brightness_ratio[2]` | X-Plane dataref | X-Plane | – | [4995](../FA_A320/Cockpit.obj#L4995) |
| 140 | MCDU 1 | L1 | command | `sim/FMS/ls_1l` | X-Plane: nem ellenőrzött | X-Plane | – | [5049](../FA_A320/Cockpit.obj#L5049) |
| 146 | MCDU 1 | R1 | command | `sim/FMS/ls_1r` | X-Plane: nem ellenőrzött | X-Plane | – | [5061](../FA_A320/Cockpit.obj#L5061) |
| 141 | MCDU 1 | L2 | command | `sim/FMS/ls_2l` | X-Plane: nem ellenőrzött | X-Plane | – | [5051](../FA_A320/Cockpit.obj#L5051) |
| 147 | MCDU 1 | R2 | command | `sim/FMS/ls_2r` | X-Plane: nem ellenőrzött | X-Plane | – | [5063](../FA_A320/Cockpit.obj#L5063) |
| 142 | MCDU 1 | L3 | command | `sim/FMS/ls_3l` | X-Plane: nem ellenőrzött | X-Plane | – | [5053](../FA_A320/Cockpit.obj#L5053) |
| 148 | MCDU 1 | R3 | command | `sim/FMS/ls_3r` | X-Plane: nem ellenőrzött | X-Plane | – | [5065](../FA_A320/Cockpit.obj#L5065) |
| 137 | MCDU 1 | Popup MCDU | command | `sim/FMS/CDU_popup` | X-Plane: nem ellenőrzött | X-Plane | – | [5043](../FA_A320/Cockpit.obj#L5043) |
| 143 | MCDU 1 | L4 | command | `sim/FMS/ls_4l` | X-Plane: nem ellenőrzött | X-Plane | – | [5055](../FA_A320/Cockpit.obj#L5055) |
| 149 | MCDU 1 | R4 | command | `sim/FMS/ls_4r` | X-Plane: nem ellenőrzött | X-Plane | – | [5067](../FA_A320/Cockpit.obj#L5067) |
| 144 | MCDU 1 | L5 | command | `sim/FMS/ls_5l` | X-Plane: nem ellenőrzött | X-Plane | – | [5057](../FA_A320/Cockpit.obj#L5057) |
| 150 | MCDU 1 | R5 | command | `sim/FMS/ls_5r` | X-Plane: nem ellenőrzött | X-Plane | – | [5069](../FA_A320/Cockpit.obj#L5069) |
| 145 | MCDU 1 | L6 | command | `sim/FMS/ls_6l` | X-Plane: nem ellenőrzött | X-Plane | – | [5059](../FA_A320/Cockpit.obj#L5059) |
| 151 | MCDU 1 | R6 | command | `sim/FMS/ls_6r` | X-Plane: nem ellenőrzött | X-Plane | – | [5071](../FA_A320/Cockpit.obj#L5071) |
| 164 | MCDU 1 | DIR | command | `sim/FMS/dir_intc` | X-Plane: nem ellenőrzött | X-Plane | – | [5097](../FA_A320/Cockpit.obj#L5097) |
| 165 | MCDU 1 | PROG | command | `sim/FMS/prog` | X-Plane: nem ellenőrzött | X-Plane | – | [5099](../FA_A320/Cockpit.obj#L5099) |
| 166 | MCDU 1 | PERF | command | `sim/FMS/perf` | X-Plane: nem ellenőrzött | X-Plane | – | [5101](../FA_A320/Cockpit.obj#L5101) |
| 167 | MCDU 1 | INIT | command | `sim/FMS/index` | X-Plane: nem ellenőrzött | X-Plane | – | [5103](../FA_A320/Cockpit.obj#L5103) |
| 168 | MCDU 1 | DATA | command | `sim/FMS/data` | X-Plane: nem ellenőrzött | X-Plane | – | [5105](../FA_A320/Cockpit.obj#L5105) |
| 169 | MCDU 1 | FPLN | command | `sim/FMS/legs` | X-Plane: nem ellenőrzött | X-Plane | – | [5107](../FA_A320/Cockpit.obj#L5107) |
| 170 | MCDU 1 | RAD NAV | command | `sim/FMS/navrad` | X-Plane: nem ellenőrzött | X-Plane | – | [5109](../FA_A320/Cockpit.obj#L5109) |
| 171 | MCDU 1 | FUEL PRED | command | `sim/FMS/fuel_pred` | X-Plane: nem ellenőrzött | X-Plane | – | [5111](../FA_A320/Cockpit.obj#L5111) |
| 172 | MCDU 1 | MCDU Menu | command | `sim/FMS/menu` | X-Plane: nem ellenőrzött | X-Plane | – | [5113](../FA_A320/Cockpit.obj#L5113) |
| 177 | MCDU 1 | AIRPORT | command | `sim/FMS/airport` | X-Plane: nem ellenőrzött | X-Plane | – | [5123](../FA_A320/Cockpit.obj#L5123) |
| 231 | MCDU 1 | A | command | `sim/FMS/key_A` | X-Plane: nem ellenőrzött | X-Plane | – | [5231](../FA_A320/Cockpit.obj#L5231) |
| 229 | MCDU 1 | B | command | `sim/FMS/key_B` | X-Plane: nem ellenőrzött | X-Plane | – | [5227](../FA_A320/Cockpit.obj#L5227) |
| 230 | MCDU 1 | C | command | `sim/FMS/key_C` | X-Plane: nem ellenőrzött | X-Plane | – | [5229](../FA_A320/Cockpit.obj#L5229) |
| 232 | MCDU 1 | D | command | `sim/FMS/key_D` | X-Plane: nem ellenőrzött | X-Plane | – | [5233](../FA_A320/Cockpit.obj#L5233) |
| 233 | MCDU 1 | E | command | `sim/FMS/key_E` | X-Plane: nem ellenőrzött | X-Plane | – | [5235](../FA_A320/Cockpit.obj#L5235) |
| 174 | MCDU 1 | PREV | command | `sim/FMS/prev` | X-Plane: nem ellenőrzött | X-Plane | – | [5117](../FA_A320/Cockpit.obj#L5117) |
| 173 | MCDU 1 | UP | command | `sim/FMS/up` | X-Plane: nem ellenőrzött | X-Plane | – | [5115](../FA_A320/Cockpit.obj#L5115) |
| 226 | MCDU 1 | F | command | `sim/FMS/key_F` | X-Plane: nem ellenőrzött | X-Plane | – | [5221](../FA_A320/Cockpit.obj#L5221) |
| 224 | MCDU 1 | G | command | `sim/FMS/key_G` | X-Plane: nem ellenőrzött | X-Plane | – | [5217](../FA_A320/Cockpit.obj#L5217) |
| 225 | MCDU 1 | H | command | `sim/FMS/key_H` | X-Plane: nem ellenőrzött | X-Plane | – | [5219](../FA_A320/Cockpit.obj#L5219) |
| 227 | MCDU 1 | I | command | `sim/FMS/key_I` | X-Plane: nem ellenőrzött | X-Plane | – | [5223](../FA_A320/Cockpit.obj#L5223) |
| 228 | MCDU 1 | J | command | `sim/FMS/key_J` | X-Plane: nem ellenőrzött | X-Plane | – | [5225](../FA_A320/Cockpit.obj#L5225) |
| 176 | MCDU 1 | NEXT | command | `sim/FMS/next` | X-Plane: nem ellenőrzött | X-Plane | – | [5121](../FA_A320/Cockpit.obj#L5121) |
| 175 | MCDU 1 | DOWN | command | `sim/FMS/down` | X-Plane: nem ellenőrzött | X-Plane | – | [5119](../FA_A320/Cockpit.obj#L5119) |
| 221 | MCDU 1 | K | command | `sim/FMS/key_K` | X-Plane: nem ellenőrzött | X-Plane | – | [5211](../FA_A320/Cockpit.obj#L5211) |
| 219 | MCDU 1 | L | command | `sim/FMS/key_L` | X-Plane: nem ellenőrzött | X-Plane | – | [5207](../FA_A320/Cockpit.obj#L5207) |
| 220 | MCDU 1 | M | command | `sim/FMS/key_M` | X-Plane: nem ellenőrzött | X-Plane | – | [5209](../FA_A320/Cockpit.obj#L5209) |
| 222 | MCDU 1 | N | command | `sim/FMS/key_N` | X-Plane: nem ellenőrzött | X-Plane | – | [5213](../FA_A320/Cockpit.obj#L5213) |
| 223 | MCDU 1 | O | command | `sim/FMS/key_O` | X-Plane: nem ellenőrzött | X-Plane | – | [5215](../FA_A320/Cockpit.obj#L5215) |
| 194 | MCDU 1 | 1 | command | `sim/FMS/key_1` | X-Plane: nem ellenőrzött | X-Plane | – | [5157](../FA_A320/Cockpit.obj#L5157) |
| 197 | MCDU 1 | 2 | command | `sim/FMS/key_2` | X-Plane: nem ellenőrzött | X-Plane | – | [5163](../FA_A320/Cockpit.obj#L5163) |
| 200 | MCDU 1 | 3 | command | `sim/FMS/key_3` | X-Plane: nem ellenőrzött | X-Plane | – | [5169](../FA_A320/Cockpit.obj#L5169) |
| 216 | MCDU 1 | P | command | `sim/FMS/key_P` | X-Plane: nem ellenőrzött | X-Plane | – | [5201](../FA_A320/Cockpit.obj#L5201) |
| 214 | MCDU 1 | Q | command | `sim/FMS/key_Q` | X-Plane: nem ellenőrzött | X-Plane | – | [5197](../FA_A320/Cockpit.obj#L5197) |
| 215 | MCDU 1 | R | command | `sim/FMS/key_R` | X-Plane: nem ellenőrzött | X-Plane | – | [5199](../FA_A320/Cockpit.obj#L5199) |
| 217 | MCDU 1 | S | command | `sim/FMS/key_S` | X-Plane: nem ellenőrzött | X-Plane | – | [5203](../FA_A320/Cockpit.obj#L5203) |
| 218 | MCDU 1 | T | command | `sim/FMS/key_T` | X-Plane: nem ellenőrzött | X-Plane | – | [5205](../FA_A320/Cockpit.obj#L5205) |
| 192 | MCDU 1 | 4 | command | `sim/FMS/key_4` | X-Plane: nem ellenőrzött | X-Plane | – | [5153](../FA_A320/Cockpit.obj#L5153) |
| 195 | MCDU 1 | 5 | command | `sim/FMS/key_5` | X-Plane: nem ellenőrzött | X-Plane | – | [5159](../FA_A320/Cockpit.obj#L5159) |
| 198 | MCDU 1 | 6 | command | `sim/FMS/key_6` | X-Plane: nem ellenőrzött | X-Plane | – | [5165](../FA_A320/Cockpit.obj#L5165) |
| 211 | MCDU 1 | U | command | `sim/FMS/key_U` | X-Plane: nem ellenőrzött | X-Plane | – | [5191](../FA_A320/Cockpit.obj#L5191) |
| 209 | MCDU 1 | V | command | `sim/FMS/key_V` | X-Plane: nem ellenőrzött | X-Plane | – | [5187](../FA_A320/Cockpit.obj#L5187) |
| 210 | MCDU 1 | W | command | `sim/FMS/key_W` | X-Plane: nem ellenőrzött | X-Plane | – | [5189](../FA_A320/Cockpit.obj#L5189) |
| 212 | MCDU 1 | X | command | `sim/FMS/key_X` | X-Plane: nem ellenőrzött | X-Plane | – | [5193](../FA_A320/Cockpit.obj#L5193) |
| 213 | MCDU 1 | Y | command | `sim/FMS/key_Y` | X-Plane: nem ellenőrzött | X-Plane | – | [5195](../FA_A320/Cockpit.obj#L5195) |
| 193 | MCDU 1 | 7 | command | `sim/FMS/key_7` | X-Plane: nem ellenőrzött | X-Plane | – | [5155](../FA_A320/Cockpit.obj#L5155) |
| 196 | MCDU 1 | 8 | command | `sim/FMS/key_8` | X-Plane: nem ellenőrzött | X-Plane | – | [5161](../FA_A320/Cockpit.obj#L5161) |
| 199 | MCDU 1 | 9 | command | `sim/FMS/key_9` | X-Plane: nem ellenőrzött | X-Plane | – | [5167](../FA_A320/Cockpit.obj#L5167) |
| 206 | MCDU 1 | Z | command | `sim/FMS/key_Z` | X-Plane: nem ellenőrzött | X-Plane | – | [5181](../FA_A320/Cockpit.obj#L5181) |
| 204 | MCDU 1 | SLASH | command | `sim/FMS/key_slash` | X-Plane: nem ellenőrzött | X-Plane | – | [5177](../FA_A320/Cockpit.obj#L5177) |
| 205 | MCDU 1 | SPACE | command | `sim/FMS/key_space` | X-Plane: nem ellenőrzött | X-Plane | – | [5179](../FA_A320/Cockpit.obj#L5179) |
| 207 | MCDU 1 | OVERFLY | command | `sim/FMS/key_overfly` | X-Plane: nem ellenőrzött | X-Plane | – | [5183](../FA_A320/Cockpit.obj#L5183) |
| 208 | MCDU 1 | CLR | command | `sim/FMS/key_clear` | X-Plane: nem ellenőrzött | X-Plane | – | [5185](../FA_A320/Cockpit.obj#L5185) |
| 203 | MCDU 1 | Period | command | `sim/FMS/key_period` | X-Plane: nem ellenőrzött | X-Plane | – | [5175](../FA_A320/Cockpit.obj#L5175) |
| 201 | MCDU 1 | 0 | command | `sim/FMS/key_0` | X-Plane: nem ellenőrzött | X-Plane | – | [5171](../FA_A320/Cockpit.obj#L5171) |
| 202 | MCDU 1 | Plus Minus | command | `sim/FMS/key_minus` | X-Plane: nem ellenőrzött | X-Plane | – | [5173](../FA_A320/Cockpit.obj#L5173) |
| 152 | MCDU 2 | L1 | command | `sim/FMS2/ls_1l` | X-Plane: nem ellenőrzött | X-Plane | – | [5073](../FA_A320/Cockpit.obj#L5073) |
| 158 | MCDU 2 | R1 | command | `sim/FMS2/ls_1r` | X-Plane: nem ellenőrzött | X-Plane | – | [5085](../FA_A320/Cockpit.obj#L5085) |
| 153 | MCDU 2 | L2 | command | `sim/FMS2/ls_2l` | X-Plane: nem ellenőrzött | X-Plane | – | [5075](../FA_A320/Cockpit.obj#L5075) |
| 159 | MCDU 2 | R2 | command | `sim/FMS2/ls_2r` | X-Plane: nem ellenőrzött | X-Plane | – | [5087](../FA_A320/Cockpit.obj#L5087) |
| 154 | MCDU 2 | L3 | command | `sim/FMS2/ls_3l` | X-Plane: nem ellenőrzött | X-Plane | – | [5077](../FA_A320/Cockpit.obj#L5077) |
| 160 | MCDU 2 | R3 | command | `sim/FMS2/ls_3r` | X-Plane: nem ellenőrzött | X-Plane | – | [5089](../FA_A320/Cockpit.obj#L5089) |
| 276 | MCDU 2 | Popup MCDU CoPilot | command | `sim/FMS2/CDU_popup` | X-Plane: nem ellenőrzött | X-Plane | – | [5321](../FA_A320/Cockpit.obj#L5321) |
| 155 | MCDU 2 | L4 | command | `sim/FMS2/ls_4l` | X-Plane: nem ellenőrzött | X-Plane | – | [5079](../FA_A320/Cockpit.obj#L5079) |
| 161 | MCDU 2 | R4 | command | `sim/FMS2/ls_4r` | X-Plane: nem ellenőrzött | X-Plane | – | [5091](../FA_A320/Cockpit.obj#L5091) |
| 156 | MCDU 2 | L5 | command | `sim/FMS2/ls_5l` | X-Plane: nem ellenőrzött | X-Plane | – | [5081](../FA_A320/Cockpit.obj#L5081) |
| 162 | MCDU 2 | R5 | command | `sim/FMS2/ls_5r` | X-Plane: nem ellenőrzött | X-Plane | – | [5093](../FA_A320/Cockpit.obj#L5093) |
| 157 | MCDU 2 | L6 | command | `sim/FMS2/ls_6l` | X-Plane: nem ellenőrzött | X-Plane | – | [5083](../FA_A320/Cockpit.obj#L5083) |
| 163 | MCDU 2 | R6 | command | `sim/FMS2/ls_6r` | X-Plane: nem ellenőrzött | X-Plane | – | [5095](../FA_A320/Cockpit.obj#L5095) |
| 178 | MCDU 2 | DIR | command | `sim/FMS2/dir_intc` | X-Plane: nem ellenőrzött | X-Plane | – | [5125](../FA_A320/Cockpit.obj#L5125) |
| 179 | MCDU 2 | PROG | command | `sim/FMS2/prog` | X-Plane: nem ellenőrzött | X-Plane | – | [5127](../FA_A320/Cockpit.obj#L5127) |
| 180 | MCDU 2 | PERF | command | `sim/FMS2/perf` | X-Plane: nem ellenőrzött | X-Plane | – | [5129](../FA_A320/Cockpit.obj#L5129) |
| 181 | MCDU 2 | INIT | command | `sim/FMS2/index` | X-Plane: nem ellenőrzött | X-Plane | – | [5131](../FA_A320/Cockpit.obj#L5131) |
| 182 | MCDU 2 | DATA | command | `sim/FMS2/data` | X-Plane: nem ellenőrzött | X-Plane | – | [5133](../FA_A320/Cockpit.obj#L5133) |
| 183 | MCDU 2 | FPLN | command | `sim/FMS2/legs` | X-Plane: nem ellenőrzött | X-Plane | – | [5135](../FA_A320/Cockpit.obj#L5135) |
| 184 | MCDU 2 | RAD NAV | command | `sim/FMS2/navrad` | X-Plane: nem ellenőrzött | X-Plane | – | [5137](../FA_A320/Cockpit.obj#L5137) |
| 185 | MCDU 2 | FUEL PRED | command | `sim/FMS2/fuel_pred` | X-Plane: nem ellenőrzött | X-Plane | – | [5139](../FA_A320/Cockpit.obj#L5139) |
| 186 | MCDU 2 | MCDU Menu | command | `sim/FMS2/menu` | X-Plane: nem ellenőrzött | X-Plane | – | [5141](../FA_A320/Cockpit.obj#L5141) |
| 191 | MCDU 2 | AIRPORT | command | `sim/FMS2/airport` | X-Plane: nem ellenőrzött | X-Plane | – | [5151](../FA_A320/Cockpit.obj#L5151) |
| 273 | MCDU 2 | A | command | `sim/FMS2/key_A` | X-Plane: nem ellenőrzött | X-Plane | – | [5315](../FA_A320/Cockpit.obj#L5315) |
| 271 | MCDU 2 | B | command | `sim/FMS2/key_B` | X-Plane: nem ellenőrzött | X-Plane | – | [5311](../FA_A320/Cockpit.obj#L5311) |
| 272 | MCDU 2 | C | command | `sim/FMS2/key_C` | X-Plane: nem ellenőrzött | X-Plane | – | [5313](../FA_A320/Cockpit.obj#L5313) |
| 274 | MCDU 2 | D | command | `sim/FMS2/key_D` | X-Plane: nem ellenőrzött | X-Plane | – | [5317](../FA_A320/Cockpit.obj#L5317) |
| 275 | MCDU 2 | E | command | `sim/FMS2/key_E` | X-Plane: nem ellenőrzött | X-Plane | – | [5319](../FA_A320/Cockpit.obj#L5319) |
| 188 | MCDU 2 | PREV | command | `sim/FMS2/prev` | X-Plane: nem ellenőrzött | X-Plane | – | [5145](../FA_A320/Cockpit.obj#L5145) |
| 187 | MCDU 2 | UP | command | `sim/FMS2/up` | X-Plane: nem ellenőrzött | X-Plane | – | [5143](../FA_A320/Cockpit.obj#L5143) |
| 268 | MCDU 2 | F | command | `sim/FMS2/key_F` | X-Plane: nem ellenőrzött | X-Plane | – | [5305](../FA_A320/Cockpit.obj#L5305) |
| 266 | MCDU 2 | G | command | `sim/FMS2/key_G` | X-Plane: nem ellenőrzött | X-Plane | – | [5301](../FA_A320/Cockpit.obj#L5301) |
| 267 | MCDU 2 | H | command | `sim/FMS2/key_H` | X-Plane: nem ellenőrzött | X-Plane | – | [5303](../FA_A320/Cockpit.obj#L5303) |
| 269 | MCDU 2 | I | command | `sim/FMS2/key_I` | X-Plane: nem ellenőrzött | X-Plane | – | [5307](../FA_A320/Cockpit.obj#L5307) |
| 270 | MCDU 2 | J | command | `sim/FMS2/key_J` | X-Plane: nem ellenőrzött | X-Plane | – | [5309](../FA_A320/Cockpit.obj#L5309) |
| 190 | MCDU 2 | NEXT | command | `sim/FMS2/next` | X-Plane: nem ellenőrzött | X-Plane | – | [5149](../FA_A320/Cockpit.obj#L5149) |
| 189 | MCDU 2 | DOWN | command | `sim/FMS2/down` | X-Plane: nem ellenőrzött | X-Plane | – | [5147](../FA_A320/Cockpit.obj#L5147) |
| 263 | MCDU 2 | K | command | `sim/FMS2/key_K` | X-Plane: nem ellenőrzött | X-Plane | – | [5295](../FA_A320/Cockpit.obj#L5295) |
| 261 | MCDU 2 | L | command | `sim/FMS2/key_L` | X-Plane: nem ellenőrzött | X-Plane | – | [5291](../FA_A320/Cockpit.obj#L5291) |
| 262 | MCDU 2 | M | command | `sim/FMS2/key_M` | X-Plane: nem ellenőrzött | X-Plane | – | [5293](../FA_A320/Cockpit.obj#L5293) |
| 264 | MCDU 2 | N | command | `sim/FMS2/key_N` | X-Plane: nem ellenőrzött | X-Plane | – | [5297](../FA_A320/Cockpit.obj#L5297) |
| 265 | MCDU 2 | O | command | `sim/FMS2/key_O` | X-Plane: nem ellenőrzött | X-Plane | – | [5299](../FA_A320/Cockpit.obj#L5299) |
| 236 | MCDU 2 | 1 | command | `sim/FMS2/key_1` | X-Plane: nem ellenőrzött | X-Plane | – | [5241](../FA_A320/Cockpit.obj#L5241) |
| 239 | MCDU 2 | 2 | command | `sim/FMS2/key_2` | X-Plane: nem ellenőrzött | X-Plane | – | [5247](../FA_A320/Cockpit.obj#L5247) |
| 242 | MCDU 2 | 3 | command | `sim/FMS2/key_3` | X-Plane: nem ellenőrzött | X-Plane | – | [5253](../FA_A320/Cockpit.obj#L5253) |
| 258 | MCDU 2 | P | command | `sim/FMS2/key_P` | X-Plane: nem ellenőrzött | X-Plane | – | [5285](../FA_A320/Cockpit.obj#L5285) |
| 256 | MCDU 2 | Q | command | `sim/FMS2/key_Q` | X-Plane: nem ellenőrzött | X-Plane | – | [5281](../FA_A320/Cockpit.obj#L5281) |
| 257 | MCDU 2 | R | command | `sim/FMS2/key_R` | X-Plane: nem ellenőrzött | X-Plane | – | [5283](../FA_A320/Cockpit.obj#L5283) |
| 259 | MCDU 2 | S | command | `sim/FMS2/key_S` | X-Plane: nem ellenőrzött | X-Plane | – | [5287](../FA_A320/Cockpit.obj#L5287) |
| 260 | MCDU 2 | T | command | `sim/FMS2/key_T` | X-Plane: nem ellenőrzött | X-Plane | – | [5289](../FA_A320/Cockpit.obj#L5289) |
| 234 | MCDU 2 | 4 | command | `sim/FMS2/key_4` | X-Plane: nem ellenőrzött | X-Plane | – | [5237](../FA_A320/Cockpit.obj#L5237) |
| 237 | MCDU 2 | 5 | command | `sim/FMS2/key_5` | X-Plane: nem ellenőrzött | X-Plane | – | [5243](../FA_A320/Cockpit.obj#L5243) |
| 240 | MCDU 2 | 6 | command | `sim/FMS2/key_6` | X-Plane: nem ellenőrzött | X-Plane | – | [5249](../FA_A320/Cockpit.obj#L5249) |
| 253 | MCDU 2 | U | command | `sim/FMS2/key_U` | X-Plane: nem ellenőrzött | X-Plane | – | [5275](../FA_A320/Cockpit.obj#L5275) |
| 251 | MCDU 2 | V | command | `sim/FMS2/key_V` | X-Plane: nem ellenőrzött | X-Plane | – | [5271](../FA_A320/Cockpit.obj#L5271) |
| 252 | MCDU 2 | W | command | `sim/FMS2/key_W` | X-Plane: nem ellenőrzött | X-Plane | – | [5273](../FA_A320/Cockpit.obj#L5273) |
| 254 | MCDU 2 | X | command | `sim/FMS2/key_X` | X-Plane: nem ellenőrzött | X-Plane | – | [5277](../FA_A320/Cockpit.obj#L5277) |
| 255 | MCDU 2 | Y | command | `sim/FMS2/key_Y` | X-Plane: nem ellenőrzött | X-Plane | – | [5279](../FA_A320/Cockpit.obj#L5279) |
| 235 | MCDU 2 | 7 | command | `sim/FMS2/key_7` | X-Plane: nem ellenőrzött | X-Plane | – | [5239](../FA_A320/Cockpit.obj#L5239) |
| 238 | MCDU 2 | 8 | command | `sim/FMS2/key_8` | X-Plane: nem ellenőrzött | X-Plane | – | [5245](../FA_A320/Cockpit.obj#L5245) |
| 241 | MCDU 2 | 9 | command | `sim/FMS2/key_9` | X-Plane: nem ellenőrzött | X-Plane | – | [5251](../FA_A320/Cockpit.obj#L5251) |
| 248 | MCDU 2 | Z | command | `sim/FMS2/key_Z` | X-Plane: nem ellenőrzött | X-Plane | – | [5265](../FA_A320/Cockpit.obj#L5265) |
| 246 | MCDU 2 | SLASH | command | `sim/FMS2/key_slash` | X-Plane: nem ellenőrzött | X-Plane | – | [5261](../FA_A320/Cockpit.obj#L5261) |
| 247 | MCDU 2 | SPACE | command | `sim/FMS2/key_space` | X-Plane: nem ellenőrzött | X-Plane | – | [5263](../FA_A320/Cockpit.obj#L5263) |
| 249 | MCDU 2 | OVERFLY | command | `sim/FMS2/key_overfly` | X-Plane: nem ellenőrzött | X-Plane | – | [5267](../FA_A320/Cockpit.obj#L5267) |
| 250 | MCDU 2 | CLR | command | `sim/FMS2/key_clear` | X-Plane: nem ellenőrzött | X-Plane | – | [5269](../FA_A320/Cockpit.obj#L5269) |
| 245 | MCDU 2 | Period | command | `sim/FMS2/key_period` | X-Plane: nem ellenőrzött | X-Plane | – | [5259](../FA_A320/Cockpit.obj#L5259) |
| 243 | MCDU 2 | 0 | command | `sim/FMS2/key_0` | X-Plane: nem ellenőrzött | X-Plane | – | [5255](../FA_A320/Cockpit.obj#L5255) |
| 244 | MCDU 2 | Plus Minus | command | `sim/FMS2/key_minus` | X-Plane: nem ellenőrzött | X-Plane | – | [5257](../FA_A320/Cockpit.obj#L5257) |
| 58 | RMP / RADIO | Standby Flip | command | `sim/radios/com1_standy_flip` | X-Plane: nem ellenőrzött | X-Plane | – | [4813](../FA_A320/Cockpit.obj#L4813) |
| 61 | RMP / RADIO | Stadby Flip | command | `sim/radios/com2_standy_flip` | X-Plane: nem ellenőrzött | X-Plane | – | [4819](../FA_A320/Cockpit.obj#L4819) |
| 59 | RMP / RADIO | Stby Comm Inner Change | knob | `sim/radios/stby_com1_fine_down_833`<br>`sim/radios/stby_com1_fine_up_833` | X-Plane: nem ellenőrzött | X-Plane | – | [4815](../FA_A320/Cockpit.obj#L4815) |
| 62 | RMP / RADIO | Stby Comm Inner Change | knob | `sim/radios/stby_com2_fine_down_833`<br>`sim/radios/stby_com2_fine_up_833` | X-Plane: nem ellenőrzött | X-Plane | – | [4821](../FA_A320/Cockpit.obj#L4821) |
| 60 | RMP / RADIO | Stby Comm Outer change | knob | `sim/radios/stby_com1_coarse_down`<br>`sim/radios/stby_com1_coarse_up` | X-Plane: nem ellenőrzött | X-Plane | – | [4817](../FA_A320/Cockpit.obj#L4817) |
| 63 | RMP / RADIO | Stby Comm Outer Change | knob | `sim/radios/stby_com2_coarse_down`<br>`sim/radios/stby_com2_coarse_up` | X-Plane: nem ellenőrzött | X-Plane | – | [4823](../FA_A320/Cockpit.obj#L4823) |
| 139 | TRIM | Pitch Trim Down | command | `sim/flight_controls/pitch_trim_down` | X-Plane: nem ellenőrzött | X-Plane | – | [5047](../FA_A320/Cockpit.obj#L5047) |
| 138 | TRIM | Pitch Trim UP | command | `sim/flight_controls/pitch_trim_up` | X-Plane: nem ellenőrzött | X-Plane | – | [5045](../FA_A320/Cockpit.obj#L5045) |
| 308 | TRIM | Rudder Trim | knob | `sim/flight_controls/rudder_trim_right`<br>`sim/flight_controls/rudder_trim_left` | X-Plane + Lua: kiegészíti (A333.switches) | ? (handler nem állít ismert datarefet) | – | [5419](../FA_A320/Cockpit.obj#L5419) |

### Other (5)

| # | Panel | Tooltip | Típus | Parancs / dataref | Forrás | Visszajelzés | Javítás | Sor |
|---|---|---|---|---|---|---|---|---|
| 68 | FCU / EFIS | A/THR Disconnect | command | `laminar/A333/autopilot/a_thr_off_eng1` | Lua: A333.autopilot | X-Plane parancsot hív | – | [4855](../FA_A320/Cockpit.obj#L4855) |
| 69 | FCU / EFIS | A/THR Disconnect | command | `laminar/A333/autopilot/a_thr_off_eng2` | Lua: A333.autopilot | X-Plane parancsot hív | – | [4873](../FA_A320/Cockpit.obj#L4873) |
| 113 | FLAPS / SPEEDBRAKE | Flaps Up/Down Notch | knob | `sim/flight_controls/flaps_down`<br>`sim/flight_controls/flaps_up` | X-Plane: nem ellenőrzött | X-Plane | – | [4986](../FA_A320/Cockpit.obj#L4986) |
| 67 | GEAR / BRAKES | Parking Brake On/Off | switch_lr2 | `sim/flight_controls/brakes_toggle_max` | X-Plane + Lua: kiegészíti (A333.switches) | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4837](../FA_A320/Cockpit.obj#L4837) |
| 128 | LIGHTS / SIGNS | Gear Up/Down | switch_ud2 | `sim/flight_controls/landing_gear_toggle` | X-Plane + Lua: felülírja (A333.switches) | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [5024](../FA_A320/Cockpit.obj#L5024) |

## Lua parancsok gomb nélkül (214)

Ezeket a Lua (az A330-ból örökölt) létrehozza, de a `Cockpit.obj` egyik kattintható területe sem hívja. Egy részük az A320-on nem létező kapcsoló.

### ? (28)

| Parancs | Leírás | Modul | Állapot |
|---|---|---|---|
| `laminar/A333/ai/audio_quick_start` | number | A333.audio | belső (AI / quick start), nem gomb |
| `laminar/A333/ai/autopilot_quick_start` | AI Autopilot | A333.autopilot | belső (AI / quick start), nem gomb |
| `laminar/A333/ai/comms_quick_start` | AI Comms | A333.comms | belső (AI / quick start), nem gomb |
| `laminar/A333/ai/switches_quick_start` | AI Switches | A333.switches | belső (AI / quick start), nem gomb |
| `laminar/A333/ai/systems_quick_start` | AI Systems | A333.systems | belső (AI / quick start), nem gomb |
| `laminar/A333/button_switch_coverNN` | Button Switch CoverNN (ciklusban létrehozva) | A333.switches | nincs hozzá modell-elem (nem vizsgált) |
| `laminar/A333/buttons/ditching_tog` | DITCHING ON/OFF | A333.switches | nincs hozzá modell-elem |
| `laminar/A333/buttons/external_powerB_toggle` | External Power B | A333.switches | nincs hozzá modell-elem |
| `laminar/A333/buttons/pax_IFEC_toggle` | Passenger In Flight Entertainment System ON/OFF | A333.switches | nincs hozzá modell-elem |
| `laminar/A333/buttons/pax_satcom_toggle` | Passenger SATCOM System ON/OFF | A333.switches | nincs hozzá modell-elem |
| `laminar/A333/buttons/pfd_nd_capt_swap` | PFD/ND Swap Captain Side | A333.switches | nincs hozzá modell-elem |
| `laminar/A333/buttons/pfd_nd_fo_swap` | PFD/ND Swap F/O Side | A333.switches | nincs hozzá modell-elem |
| `laminar/A333/buttons/ventilation_extract_ovrd_tog` | Ventilation Extract AUTO/OVRD | A333.switches | nincs hozzá modell-elem |
| `laminar/A333/elt_trigger` | ELT trigger | A333.systems | nincs hozzá modell-elem |
| `laminar/A333/guard_coverNN` | Guard CoverNN (ciklusban létrehozva) | A333.switches | nincs hozzá modell-elem (nem vizsgált) |
| `laminar/A333/switches/ELT_down` | ELT switch down | A333.systems | nincs hozzá modell-elem |
| `laminar/A333/switches/ELT_up` | ELT switch up | A333.systems | nincs hozzá modell-elem |
| `laminar/A333/switches/center_xfr_toggle` | Center XFR Pump | A333.switches | nincs hozzá modell-elem |
| `laminar/A333/switches/misc/capt_foot_warmer_dn` | Captain Foot Warmer OFF | A333.switches | nincs hozzá modell-elem |
| `laminar/A333/switches/misc/capt_foot_warmer_up` | Captain Foot Warmer ON | A333.switches | nincs hozzá modell-elem |
| `laminar/A333/switches/misc/fo_foot_warmer_dn` | F/O Foot Warmer OFF | A333.switches | nincs hozzá modell-elem |
| `laminar/A333/switches/misc/fo_foot_warmer_up` | F/O Foot Warmer ON | A333.switches | nincs hozzá modell-elem |
| `laminar/A333/switches/outer_tank_xfr_toggle` | Outer Tank XFR Pump | A333.switches | nincs hozzá modell-elem |
| `laminar/A333/switches/trim_tank_feed_dn` | Trim Tank Feed Mode Down | A333.switches | van hozzá animált/világító elem (név alapján): csak a kattintható terület hiányzik (Blender) (A320.acf) |
| `laminar/A333/switches/trim_tank_feed_up` | Trim Tank Feed Mode Up | A333.switches | van hozzá animált/világító elem (név alapján): csak a kattintható terület hiányzik (Blender) (A320.acf) |
| `laminar/A333/switches/weather_radar_left` | Weather Radar Left Switch | A333.switches | nincs hozzá modell-elem |
| `laminar/A333/switches/weather_radar_right` | Weather Radar Right Switch | A333.switches | nincs hozzá modell-elem |
| `laminar/A333/test/epr` | EPR TEST TOGGLE | A333.engine | nincs hozzá modell-elem |

### AIR COND / BLEED (8)

| Parancs | Leírás | Modul | Állapot |
|---|---|---|---|
| `laminar/A333/buttons/cargo_cond/cooling_knob_left` | Cargo Air Con Cooling Knob Left | A333.switches | nincs hozzá modell-elem |
| `laminar/A333/buttons/cargo_cond/cooling_knob_right` | Cargo Air Con Cooling Knob Right | A333.switches | nincs hozzá modell-elem |
| `laminar/A333/buttons/cargo_cond/hot_air_tog` | Cargo Air Con Hot Air ON/OFF | A333.switches | nincs hozzá modell-elem |
| `laminar/A333/knobs/press_isol_valve_left` | Bleed Duct Isolation Valve Knob Left | A333.switches | nincs hozzá modell-elem |
| `laminar/A333/knobs/press_isol_valve_right` | Bleed Duct Isolation Valve Knob Left | A333.switches | nincs hozzá modell-elem |
| `laminar/A333/knobs/press_press_flow_left` | Pack Flow Knob Left | A333.switches | nincs hozzá modell-elem |
| `laminar/A333/knobs/press_press_flow_right` | Pack Flow Knob Right | A333.switches | nincs hozzá modell-elem |
| `laminar/A333/switches/hot_air2_toggle` | Hot Air 2 Toggle | A333.switches | nincs hozzá modell-elem |

### APU (3)

| Parancs | Leírás | Modul | Állapot |
|---|---|---|---|
| `laminar/A333/buttons/APU_batt_toggle` | APU Battery Toggle | A333.switches | van hozzá animált/világító elem (név alapján): csak a kattintható terület hiányzik (Blender) (A320.acf) |
| `laminar/A333/buttons/APU_master` | APU Master Switch | A333.switches | van hozzá animált/világító elem (név alapján): csak a kattintható terület hiányzik (Blender) (A320.acf, objects/FDButtons.obj) |
| `laminar/A333/buttons/APU_start` | APU Starter Switch | A333.switches | van hozzá animált/világító elem (név alapján): csak a kattintható terület hiányzik (Blender) (A320.acf, objects/FDButtons.obj) |

### ATC / XPDR (11)

| Parancs | Leírás | Modul | Állapot |
|---|---|---|---|
| `laminar/A333/ai/transponder_quick_start` | AI Transponder | A333.transponder | belső (AI / quick start), nem gomb |
| `laminar/A333/transponder/alt_rpt_off` | Transponder Altitude Reporting Off | A333.transponder | nincs hozzá modell-elem |
| `laminar/A333/transponder/alt_rpt_on` | Transponder Altitude Reporting On | A333.transponder | nincs hozzá modell-elem |
| `laminar/A333/transponder/atc1` | Transponder ATC 1 | A333.transponder | nincs hozzá modell-elem |
| `laminar/A333/transponder/atc2` | Transponder ATC 2 | A333.transponder | nincs hozzá modell-elem |
| `laminar/A333/transponder/auto_on_off_left` | Transponder AUTO ON OFF knob Left | A333.transponder | nincs hozzá modell-elem |
| `laminar/A333/transponder/auto_on_off_right` | Transponder AUTO ON OFF knob Right | A333.transponder | nincs hozzá modell-elem |
| `laminar/A333/transponder/ta_ra_left` | Transponder STBY TA TA/RA Mode Left | A333.transponder | nincs hozzá modell-elem |
| `laminar/A333/transponder/ta_ra_right` | Transponder STBY TA TA/RA Mode Right | A333.transponder | nincs hozzá modell-elem |
| `laminar/A333/transponder/thrt_all_abv_blw_left` | TCAS Mode Threat ALL Above Below Left | A333.transponder | nincs hozzá modell-elem |
| `laminar/A333/transponder/thrt_all_abv_blw_right` | TCAS Mode Threat ALL Above Below Right | A333.transponder | nincs hozzá modell-elem |

### AUDIO (39)

| Parancs | Leírás | Modul | Állapot |
|---|---|---|---|
| `laminar/A333/audio/capt/listen_pressNN` | Captain Audio Mode LISTENINGNN (ciklusban létrehozva) | A333.audio | nincs hozzá modell-elem (nem vizsgált) |
| `laminar/A333/audio/capt/mic_push1` | Captain VHF1 Mic | A333.audio | nincs hozzá modell-elem |
| `laminar/A333/audio/capt/mic_push10` | Captain PA Mic | A333.audio | nincs hozzá modell-elem |
| `laminar/A333/audio/capt/mic_push2` | Captain VHF2 Mic | A333.audio | nincs hozzá modell-elem |
| `laminar/A333/audio/capt/mic_push3` | Captain VHF3 Mic | A333.audio | nincs hozzá modell-elem |
| `laminar/A333/audio/capt/mic_push4` | Captain HF1 Mic | A333.audio | nincs hozzá modell-elem |
| `laminar/A333/audio/capt/mic_push5` | Captain HF2 Mic | A333.audio | nincs hozzá modell-elem |
| `laminar/A333/audio/capt/mic_push6` | Captain INT Mic | A333.audio | nincs hozzá modell-elem |
| `laminar/A333/audio/capt/mic_push7` | Captain CAB Mic | A333.audio | nincs hozzá modell-elem |
| `laminar/A333/audio/capt/mic_push8` | Captain SAT1 Mic | A333.audio | nincs hozzá modell-elem |
| `laminar/A333/audio/capt/mic_push9` | Captain SAT2 Mic | A333.audio | nincs hozzá modell-elem |
| `laminar/A333/audio/capt/reset_push` | Captain CALL RESET | A333.audio | nincs hozzá modell-elem |
| `laminar/A333/audio/capt/voice_push` | Captain CALL VOICE | A333.audio | nincs hozzá modell-elem |
| `laminar/A333/audio/fo/listen_pressNN` | First Officer Audio Mode LISTENINGNN (ciklusban létrehozva) | A333.audio | nincs hozzá modell-elem (nem vizsgált) |
| `laminar/A333/audio/fo/mic_push1` | First Officer VHF1 Mic | A333.audio | nincs hozzá modell-elem |
| `laminar/A333/audio/fo/mic_push10` | First Officer PA Mic | A333.audio | nincs hozzá modell-elem |
| `laminar/A333/audio/fo/mic_push2` | First Officer VHF2 Mic | A333.audio | nincs hozzá modell-elem |
| `laminar/A333/audio/fo/mic_push3` | First Officer VHF3 Mic | A333.audio | nincs hozzá modell-elem |
| `laminar/A333/audio/fo/mic_push4` | First Officer HF1 Mic | A333.audio | nincs hozzá modell-elem |
| `laminar/A333/audio/fo/mic_push5` | First Officer HF2 Mic | A333.audio | nincs hozzá modell-elem |
| `laminar/A333/audio/fo/mic_push6` | First Officer INT Mic | A333.audio | nincs hozzá modell-elem |
| `laminar/A333/audio/fo/mic_push7` | First Officer CAB Mic | A333.audio | nincs hozzá modell-elem |
| `laminar/A333/audio/fo/mic_push8` | First Officer SAT1 Mic | A333.audio | nincs hozzá modell-elem |
| `laminar/A333/audio/fo/mic_push9` | First Officer SAT2 Mic | A333.audio | nincs hozzá modell-elem |
| `laminar/A333/audio/fo/reset_push` | First Officer CALL RESET | A333.audio | nincs hozzá modell-elem |
| `laminar/A333/audio/fo/voice_push` | First Officer CALL VOICE | A333.audio | nincs hozzá modell-elem |
| `laminar/A333/audio/obs/listen_pressNN` | Observer Audio Mode LISTENINGNN (ciklusban létrehozva) | A333.audio | nincs hozzá modell-elem (nem vizsgált) |
| `laminar/A333/audio/obs/mic_push1` | Observer VHF1 Mic | A333.audio | nincs hozzá modell-elem |
| `laminar/A333/audio/obs/mic_push10` | Observer PA Mic | A333.audio | nincs hozzá modell-elem |
| `laminar/A333/audio/obs/mic_push2` | Observer VHF2 Mic | A333.audio | nincs hozzá modell-elem |
| `laminar/A333/audio/obs/mic_push3` | Observer VHF3 Mic | A333.audio | nincs hozzá modell-elem |
| `laminar/A333/audio/obs/mic_push4` | Observer HF1 Mic | A333.audio | nincs hozzá modell-elem |
| `laminar/A333/audio/obs/mic_push5` | Observer HF2 Mic | A333.audio | nincs hozzá modell-elem |
| `laminar/A333/audio/obs/mic_push6` | Observer INT Mic | A333.audio | nincs hozzá modell-elem |
| `laminar/A333/audio/obs/mic_push7` | Observer CAB Mic | A333.audio | nincs hozzá modell-elem |
| `laminar/A333/audio/obs/mic_push8` | Observer SAT1 Mic | A333.audio | nincs hozzá modell-elem |
| `laminar/A333/audio/obs/mic_push9` | Observer SAT2 Mic | A333.audio | nincs hozzá modell-elem |
| `laminar/A333/audio/obs/reset_push` | Observer CALL RESET | A333.audio | nincs hozzá modell-elem |
| `laminar/A333/audio/obs/voice_push` | Observer CALL VOICE | A333.audio | nincs hozzá modell-elem |

### CALLS / EVAC (12)

| Parancs | Leírás | Modul | Állapot |
|---|---|---|---|
| `laminar/A333/buttons/call/aft_push` | AFT Station Call | A333.switches | nincs hozzá modell-elem |
| `laminar/A333/buttons/call/all_push` | ALL Call | A333.switches | nincs hozzá modell-elem |
| `laminar/A333/buttons/call/cab_rest_push` | Cabin Rest Call | A333.switches | nincs hozzá modell-elem |
| `laminar/A333/buttons/call/exit_push` | Exit Station Call | A333.switches | nincs hozzá modell-elem |
| `laminar/A333/buttons/call/flt_rest_push` | Flight Rest Call | A333.switches | nincs hozzá modell-elem |
| `laminar/A333/buttons/call/fwd_push` | FWD Station Call | A333.switches | nincs hozzá modell-elem |
| `laminar/A333/buttons/call/mech_push` | Mechanical Call | A333.switches | nincs hozzá modell-elem |
| `laminar/A333/buttons/call/mid_push` | MID Station Call | A333.switches | nincs hozzá modell-elem |
| `laminar/A333/buttons/call/purs_push` | Purser Call | A333.switches | nincs hozzá modell-elem |
| `laminar/A333/buttons/evac_capt_purs_dn` | EVAC Captain Priority | A333.switches | nincs hozzá modell-elem |
| `laminar/A333/buttons/evac_capt_purs_up` | EVAC Captain & Purser Priority | A333.switches | nincs hozzá modell-elem |
| `laminar/A333/buttons/evac_horn_off_push` | EVACUATION HORN OFF | A333.switches | nincs hozzá modell-elem |

### CLOCK (1)

| Parancs | Leírás | Modul | Állapot |
|---|---|---|---|
| `laminar/A333/ai/chrono_quick_start` | AI Chrono | A333.chronos | belső (AI / quick start), nem gomb |

### DOOR (1)

| Parancs | Leírás | Modul | Állapot |
|---|---|---|---|
| `laminar/A333/buttons/cockpit_door_keypad` | COCKPIT DOOR KEYPAD | A333.switches | van hozzá animált/világító elem (név alapján): csak a kattintható terület hiányzik (Blender) (objects/FDButtons.obj) |

### ECAM CP (3)

| Parancs | Leírás | Modul | Állapot |
|---|---|---|---|
| `laminar/A333/button/ecam/cbs_mode` | ECAM Circuit Breakers Screen | A333.switches | nincs hozzá modell-elem |
| `laminar/A333/button/ecam/el_ac_mode` | ECAM Electrical AC Screen | A333.switches | nincs hozzá modell-elem |
| `laminar/A333/button/ecam/el_dc_mode` | ECAM Electrical DC Screen | A333.switches | nincs hozzá modell-elem |

### ELEC (6)

| Parancs | Leírás | Modul | Állapot |
|---|---|---|---|
| `laminar/A333/buttons/IDG1_disconnect` | IDG1 Disconnect | A333.switches | van hozzá animált/világító elem (név alapján): csak a kattintható terület hiányzik (Blender) (A320.acf) |
| `laminar/A333/buttons/IDG2_disconnect` | IDG2 Disconnect | A333.switches | van hozzá animált/világító elem (név alapján): csak a kattintható terület hiányzik (Blender) (A320.acf) |
| `laminar/A333/buttons/pax_sys_toggle` | Passenger Electrical System ON/OFF | A333.switches | van hozzá animált/világító elem (név alapján): csak a kattintható terület hiányzik (Blender) (objects/FDButtons.obj) |
| `laminar/A333/ground/GPU_connect_toggle` | Ground Power Unit Connect / Disconnect | A333.switches | nincs hozzá modell-elem |
| `laminar/A333/switches/battery_display_dn` | Battery Display Select Down | A333.switches | van hozzá animált/világító elem (név alapján): csak a kattintható terület hiányzik (Blender) (A320.acf) |
| `laminar/A333/switches/battery_display_up` | Battery Display Select Up | A333.switches | van hozzá animált/világító elem (név alapján): csak a kattintható terület hiányzik (Blender) (A320.acf) |

### ENG (2)

| Parancs | Leírás | Modul | Állapot |
|---|---|---|---|
| `laminar/A333/buttons/fo_mast_caut_push` | F/O MASTER CAUTION | A333.ecam_fws | nincs hozzá modell-elem |
| `laminar/A333/buttons/fo_mast_warn_push` | F/O MASTER WARNING | A333.ecam_fws | nincs hozzá modell-elem |

### FCU / EFIS (22)

| Parancs | Leírás | Modul | Állapot |
|---|---|---|---|
| `laminar/A333/autopilot/alt_step_left` | Altitude Step 100 FT | A333.autopilot | nincs hozzá modell-elem |
| `laminar/A333/autopilot/alt_step_right` | Altitude Step 1000 FT | A333.autopilot | nincs hozzá modell-elem |
| `laminar/A333/autopilot/altitude_knob_pull` | Selected Altitude PULL | A333.autopilot | nincs hozzá modell-elem |
| `laminar/A333/autopilot/altitude_knob_push` | Managed Altitude PUSH | A333.autopilot | van hozzá animált/világító elem (név alapján): csak a kattintható terület hiányzik (Blender) (A320.acf) |
| `laminar/A333/autopilot/fpa_decrease` | FPA Decrease | A333.autopilot | van hozzá animált/világító elem (név alapján): csak a kattintható terület hiányzik (Blender) (A320.acf) |
| `laminar/A333/autopilot/fpa_increase` | FPA Increase | A333.autopilot | van hozzá animált/világító elem (név alapján): csak a kattintható terület hiányzik (Blender) (A320.acf) |
| `laminar/A333/autopilot/heading_knob_pull` | Selected Heading PULL | A333.autopilot | van hozzá animált/világító elem (név alapján): csak a kattintható terület hiányzik (Blender) (A320.acf) |
| `laminar/A333/autopilot/heading_knob_push` | Managed Heading PUSH | A333.autopilot | van hozzá animált/világító elem (név alapján): csak a kattintható terület hiányzik (Blender) (A320.acf) |
| `laminar/A333/autopilot/metric_alt_push` | Metric Altitude Toggle | A333.autopilot | nincs hozzá modell-elem |
| `laminar/A333/autopilot/speed_knob_pull` | Selected Speed PULL | A333.autopilot | van hozzá animált/világító elem (név alapján): csak a kattintható terület hiányzik (Blender) (A320.acf) |
| `laminar/A333/autopilot/speed_knob_push` | Managed Speed PUSH | A333.autopilot | van hozzá animált/világító elem (név alapján): csak a kattintható terület hiányzik (Blender) (A320.acf) |
| `laminar/A333/autopilot/vertical_knob_pull` | Selected Vertical Profile PULL | A333.autopilot | van hozzá animált/világító elem (név alapján): csak a kattintható terület hiányzik (Blender) (A320.acf) |
| `laminar/A333/autopilot/vertical_knob_push` | Level Off PUSH | A333.autopilot | van hozzá animált/világító elem (név alapján): csak a kattintható terület hiányzik (Blender) (A320.acf) |
| `laminar/A333/buttons/EFIS_tru_north` | True North Reference Button | A333.switches | van hozzá animált/világító elem (név alapján): csak a kattintható terület hiányzik (Blender) (A320.acf) |
| `laminar/A333/buttons/capt_EFIS_CSTR` | Captain EFIS Constraint Button | A333.switches | van hozzá animált/világító elem (név alapján): csak a kattintható terület hiányzik (Blender) (objects/FDButtons.obj) |
| `laminar/A333/buttons/fo_EFIS_CSTR` | F/O EFIS Constraint Button | A333.switches | van hozzá animált/világító elem (név alapján): csak a kattintható terület hiányzik (Blender) (Cockpit.obj) |
| `laminar/A333/knob/baro/fo_hPa` | F/O Baro hPa | A333.switches | van hozzá animált/világító elem (név alapján): csak a kattintható terület hiányzik (Blender) (A320.acf) |
| `laminar/A333/knob/baro/fo_inHg` | F/O Baro in Hg | A333.switches | van hozzá animált/világító elem (név alapján): csak a kattintható terület hiányzik (Blender) (A320.acf) |
| `laminar/A333/pull/baro/capt_std` | Captain Baro STANDARD PULL | A333.switches | van hozzá animált/világító elem (név alapján): csak a kattintható terület hiányzik (Blender) (A320.acf) |
| `laminar/A333/pull/baro/fo_std` | F/O Baro STANDARD PULL | A333.switches | van hozzá animált/világító elem (név alapján): csak a kattintható terület hiányzik (Blender) (A320.acf) |
| `laminar/A333/push/baro/capt_std` | Captain Baro STANDARD PUSH | A333.switches | van hozzá animált/világító elem (név alapján): csak a kattintható terület hiányzik (Blender) (A320.acf) |
| `laminar/A333/push/baro/fo_std` | F/O Baro STANDARD PUSH | A333.switches | van hozzá animált/világító elem (név alapján): csak a kattintható terület hiányzik (Blender) (A320.acf) |

### FIRE (6)

| Parancs | Leírás | Modul | Állapot |
|---|---|---|---|
| `laminar/A333/ai/fire_quick_start` | AI Fire | A333.fire | belső (AI / quick start), nem gomb |
| `laminar/A333/fire/buttons/cargo_fire_test_push` | CARGO Fire Test | A333.fire | nincs hozzá modell-elem |
| `laminar/A333/fire/buttons/eng_fire_test_push` | ENGINES Fire Test | A333.fire | nincs hozzá modell-elem |
| `laminar/A333/fire/switches/apu_fire_push` | APU FIRE Handle | A333.fire | nincs hozzá modell-elem |
| `laminar/A333/fire/switches/engine1_fire_push` | ENGINE 1 FIRE Handle | A333.fire | nincs hozzá modell-elem |
| `laminar/A333/fire/switches/engine2_fire_push` | ENGINE 2 FIRE Handle | A333.fire | nincs hozzá modell-elem |

### FUEL (2)

| Parancs | Leírás | Modul | Állapot |
|---|---|---|---|
| `laminar/A333/switches/left_stby_pump_toggle` | Left Standby Fuel Pump | A333.switches | nincs hozzá modell-elem |
| `laminar/A333/switches/right_stby_pump_toggle` | Right Standby Fuel Pump | A333.switches | nincs hozzá modell-elem |

### GEAR / BRAKES (2)

| Parancs | Leírás | Modul | Állapot |
|---|---|---|---|
| `laminar/A333/switch/parking_brake_left` | Parking Brake OFF | A333.switches | van hozzá animált/világító elem (név alapján): csak a kattintható terület hiányzik (Blender) (Cockpit.obj, objects/FDMain.obj) |
| `laminar/A333/switch/parking_brake_right` | Parking Brake ON | A333.switches | van hozzá animált/világító elem (név alapján): csak a kattintható terület hiányzik (Blender) (Cockpit.obj, objects/FDMain.obj) |

### HYD (4)

| Parancs | Leírás | Modul | Állapot |
|---|---|---|---|
| `laminar/A330/buttons/hyd/elec_blue_on` | Blue Electric Hydraulic Pump ON | A333.switches | ugyanez a kezelőszerv már be van kötve: `laminar/A330/buttons/hyd/elec_blue_toggle` |
| `laminar/A330/buttons/hyd/elec_green_on` | Green Electric Hydraulic Pump ON | A333.switches | ugyanez a kezelőszerv már be van kötve: `laminar/A330/buttons/hyd/elec_green_toggle` |
| `laminar/A330/buttons/hyd/elec_yellow_on` | Yellow Electric Hydraulic Pump ON | A333.switches | ugyanez a kezelőszerv már be van kötve: `laminar/A330/buttons/hyd/elec_yellow_toggle` |
| `laminar/A330/buttons/hyd/ram_air_turbine_deploy` | Ram Air Turbine Manual Deploy | A333.switches | van hozzá animált/világító elem (név alapján): csak a kattintható terület hiányzik (Blender) (objects/Fuselage.obj, objects/StaticElements.obj) |

### LIGHTS / SIGNS (22)

| Parancs | Leírás | Modul | Állapot |
|---|---|---|---|
| `laminar/A333/buttons/fms1_brightness_dn` | FMS 1 Brightness Derease | A333.lighting | van hozzá animált/világító elem (név alapján): csak a kattintható terület hiányzik (Blender) (objects/FDButtons.obj, objects/FDMain.obj) |
| `laminar/A333/buttons/fms1_brightness_up` | FMS 1 Brightness Increase | A333.lighting | van hozzá animált/világító elem (név alapján): csak a kattintható terület hiányzik (Blender) (objects/FDButtons.obj, objects/FDMain.obj) |
| `laminar/A333/buttons/fms2_brightness_dn` | FMS 2 Brightness Decrease | A333.lighting | van hozzá animált/világító elem (név alapján): csak a kattintható terület hiányzik (Blender) (objects/FDButtons.obj, objects/FDMain.obj) |
| `laminar/A333/buttons/fms2_brightness_up` | FMS 2 Brightness Increase | A333.lighting | van hozzá animált/világító elem (név alapján): csak a kattintható terület hiányzik (Blender) (objects/FDButtons.obj, objects/FDMain.obj) |
| `laminar/A333/buttons/standby_brightness_dn` | Standby Brightness Decrease | A333.lighting | van hozzá animált/világító elem (név alapján): csak a kattintható terület hiányzik (Blender) (objects/FDButtons.obj, objects/FDMain.obj) |
| `laminar/A333/buttons/standby_brightness_up` | Standby Brightness Increase | A333.lighting | van hozzá animált/világító elem (név alapján): csak a kattintható terület hiányzik (Blender) (objects/FDButtons.obj, objects/FDMain.obj) |
| `laminar/A333/switch/lighting/capt_console_light_dn` | Captain Console Light DOWN | A333.switches | van hozzá animált/világító elem (név alapján): csak a kattintható terület hiányzik (Blender) (objects/FDButtons.obj) |
| `laminar/A333/switch/lighting/capt_console_light_up` | Captain Console Light UP | A333.switches | van hozzá animált/világító elem (név alapján): csak a kattintható terület hiányzik (Blender) (objects/FDButtons.obj) |
| `laminar/A333/switch/lighting/fo_console_light_dn` | First Officer Console Light DOWN | A333.switches | van hozzá animált/világító elem (név alapján): csak a kattintható terület hiányzik (Blender) (objects/FDButtons.obj) |
| `laminar/A333/switch/lighting/fo_console_light_up` | First Officer Console Light UP | A333.switches | van hozzá animált/világító elem (név alapján): csak a kattintható terület hiányzik (Blender) (objects/FDButtons.obj) |
| `laminar/A333/switch/lighting/landing_light_L_toggle` | Landing Light L (LAND L) toggle | A333.switches | nincs hozzá modell-elem |
| `laminar/A333/switch/lighting/landing_light_R_toggle` | Landing Light R (LAND R) toggle | A333.switches | nincs hozzá modell-elem |
| `laminar/A333/switch/lighting/taxi_light_dn` | Taxi Light DOWN | A333.switches | van hozzá animált/világító elem (név alapján): csak a kattintható terület hiányzik (Blender) (objects/FDButtons.obj) |
| `laminar/A333/switch/lighting/taxi_light_up` | Taxi Light UP | A333.switches | van hozzá animált/világító elem (név alapján): csak a kattintható terület hiányzik (Blender) (objects/FDButtons.obj) |
| `laminar/A333/switches/gear/gravity_extension_down` | Landing Gear Gravity Extension Down | A333.switches | nincs hozzá modell-elem |
| `laminar/A333/switches/gear/gravity_extension_up` | Landing Gear Gravity Extension Up | A333.switches | nincs hozzá modell-elem |
| `laminar/A333/toggle_switch/ann_lt_dn` | Annunciator Light Switch Down | A333.lighting | nincs hozzá modell-elem |
| `laminar/A333/toggle_switch/ann_lt_up` | Annunciator Light Switch Up | A333.lighting | nincs hozzá modell-elem |
| `laminar/A333/toggle_switch/dome_1_pos_dn` | Dome Switch Down | A333.lighting | nincs hozzá modell-elem |
| `laminar/A333/toggle_switch/dome_1_pos_up` | Dome Switch Up | A333.lighting | nincs hozzá modell-elem |
| `laminar/A333/toggle_switch/dome_2_pos_dn` | Dome Switch Down | A333.lighting | nincs hozzá modell-elem |
| `laminar/A333/toggle_switch/dome_2_pos_up` | Dome Switch Up | A333.lighting | nincs hozzá modell-elem |

### OXY (1)

| Parancs | Leírás | Modul | Állapot |
|---|---|---|---|
| `laminar/A333/buttons/oxygen/pax_reset_toggle` | Oxygen TMR Reset | A333.switches | nincs hozzá modell-elem |

### RCDR (3)

| Parancs | Leírás | Modul | Állapot |
|---|---|---|---|
| `laminar/A333/buttons/rcdr/cvr_erase_push` | Cockpit Voice Recorder Erase | A333.switches | nincs hozzá modell-elem |
| `laminar/A333/buttons/rcdr/cvr_test_push` | Cockpit Voice Recorder Test | A333.switches | nincs hozzá modell-elem |
| `laminar/A333/buttons/rcdr/ground_control_push` | Flight Recorders Ground ON | A333.switches | nincs hozzá modell-elem |

### RMP / RADIO (36)

| Parancs | Leírás | Modul | Állapot |
|---|---|---|---|
| `laminar/A333/rtp_C/am/sel_switch` | Radio Tuning Panel Center AM Sel Switch | A333.comms | nincs hozzá modell-elem |
| `laminar/A333/rtp_C/freq_MHz/sel_dial_dn` | Radio Tuning Panel Center Freq MHz Sel Down | A333.comms | van hozzá animált/világító elem (név alapján): csak a kattintható terület hiányzik (Blender) (A320.acf) |
| `laminar/A333/rtp_C/freq_MHz/sel_dial_up` | Radio Tuning Panel Center Freq MHz Sel Up | A333.comms | van hozzá animált/világító elem (név alapján): csak a kattintható terület hiányzik (Blender) (A320.acf) |
| `laminar/A333/rtp_C/freq_khz/sel_dial_dn` | Radio Tuning Panel Center Freq khz Sel Down | A333.comms | van hozzá animált/világító elem (név alapján): csak a kattintható terület hiányzik (Blender) (A320.acf) |
| `laminar/A333/rtp_C/freq_khz/sel_dial_up` | Radio Tuning Panel Center Freq khz Sel Up | A333.comms | van hozzá animált/világító elem (név alapján): csak a kattintható terület hiányzik (Blender) (A320.acf) |
| `laminar/A333/rtp_C/freq_txfr/sel_switch` | Radio Tuning Panel Center Freq Txfr Switch | A333.comms | van hozzá animált/világító elem (név alapján): csak a kattintható terület hiányzik (Blender) (A320.acf) |
| `laminar/A333/rtp_C/hf_1/sel_switch` | Radio Tuning Panel Center HF L SelSwitch | A333.comms | nincs hozzá modell-elem |
| `laminar/A333/rtp_C/hf_2/sel_switch` | Radio Tuning Panel Center HF R Sel Switch | A333.comms | nincs hozzá modell-elem |
| `laminar/A333/rtp_C/off_switch` | Radio Tuning Panel Center ON/OFF Switch | A333.comms | van hozzá animált/világító elem (név alapján): csak a kattintható terület hiányzik (Blender) (A320.acf) |
| `laminar/A333/rtp_C/vhf_1/sel_switch` | Radio Tuning Panel Center VHF L Sel Switch | A333.comms | nincs hozzá modell-elem |
| `laminar/A333/rtp_C/vhf_2/sel_switch` | Radio Tuning Panel Center VHF C Sel Switch | A333.comms | nincs hozzá modell-elem |
| `laminar/A333/rtp_C/vhf_3/sel_switch` | Radio Tuning Panel Center VHF R Sel Switch | A333.comms | nincs hozzá modell-elem |
| `laminar/A333/rtp_L/am/sel_switch` | Radio Tuning Panel Left AM Sel Switch | A333.comms | nincs hozzá modell-elem |
| `laminar/A333/rtp_L/freq_MHz/sel_dial_dn` | Radio Tuning Panel Left Freq MHz Sel Down | A333.comms | van hozzá animált/világító elem (név alapján): csak a kattintható terület hiányzik (Blender) (A320.acf) |
| `laminar/A333/rtp_L/freq_MHz/sel_dial_up` | Radio Tuning Panel Left Freq MHz Sel Up | A333.comms | van hozzá animált/világító elem (név alapján): csak a kattintható terület hiányzik (Blender) (A320.acf) |
| `laminar/A333/rtp_L/freq_khz/sel_dial_dn` | Radio Tuning Panel Left Freq khz Sel Down | A333.comms | van hozzá animált/világító elem (név alapján): csak a kattintható terület hiányzik (Blender) (A320.acf) |
| `laminar/A333/rtp_L/freq_khz/sel_dial_up` | Radio Tuning Panel Left Freq khz Sel Up | A333.comms | van hozzá animált/világító elem (név alapján): csak a kattintható terület hiányzik (Blender) (A320.acf) |
| `laminar/A333/rtp_L/freq_txfr/sel_switch` | Radio Tuning Panel Left Freq Txfr Switch | A333.comms | van hozzá animált/világító elem (név alapján): csak a kattintható terület hiányzik (Blender) (A320.acf) |
| `laminar/A333/rtp_L/hf_1/sel_switch` | Radio Tuning Panel Left HF L SelSwitch | A333.comms | nincs hozzá modell-elem |
| `laminar/A333/rtp_L/hf_2/sel_switch` | Radio Tuning Panel Left HF R Sel Switch | A333.comms | nincs hozzá modell-elem |
| `laminar/A333/rtp_L/off_switch` | Radio Tuning Panel Left ON/OFF Switch | A333.comms | van hozzá animált/világító elem (név alapján): csak a kattintható terület hiányzik (Blender) (A320.acf) |
| `laminar/A333/rtp_L/vhf_1/sel_switch` | Radio Tuning Panel Left VHF L Sel Switch | A333.comms | nincs hozzá modell-elem |
| `laminar/A333/rtp_L/vhf_2/sel_switch` | Radio Tuning Panel Left VHF C Sel Switch | A333.comms | nincs hozzá modell-elem |
| `laminar/A333/rtp_L/vhf_3/sel_switch` | Radio Tuning Panel Left VHF R Sel Switch | A333.comms | nincs hozzá modell-elem |
| `laminar/A333/rtp_R/am/sel_switch` | Radio Tuning Panel Right AM Sel Switch | A333.comms | nincs hozzá modell-elem |
| `laminar/A333/rtp_R/freq_MHz/sel_dial_dn` | Radio Tuning Panel Right Freq MHz Sel Down | A333.comms | van hozzá animált/világító elem (név alapján): csak a kattintható terület hiányzik (Blender) (A320.acf) |
| `laminar/A333/rtp_R/freq_MHz/sel_dial_up` | Radio Tuning Panel Right Freq MHz Sel Up | A333.comms | van hozzá animált/világító elem (név alapján): csak a kattintható terület hiányzik (Blender) (A320.acf) |
| `laminar/A333/rtp_R/freq_khz/sel_dial_dn` | Radio Tuning Panel Right Freq khz Sel Down | A333.comms | van hozzá animált/világító elem (név alapján): csak a kattintható terület hiányzik (Blender) (A320.acf) |
| `laminar/A333/rtp_R/freq_khz/sel_dial_up` | Radio Tuning Panel Right Freq khz Sel Up | A333.comms | van hozzá animált/világító elem (név alapján): csak a kattintható terület hiányzik (Blender) (A320.acf) |
| `laminar/A333/rtp_R/freq_txfr/sel_switch` | Radio Tuning Panel Right Freq Txfr Switch | A333.comms | van hozzá animált/világító elem (név alapján): csak a kattintható terület hiányzik (Blender) (A320.acf) |
| `laminar/A333/rtp_R/hf_1/sel_switch` | Radio Tuning Panel Right HF L SelSwitch | A333.comms | nincs hozzá modell-elem |
| `laminar/A333/rtp_R/hf_2/sel_switch` | Radio Tuning Panel Right HF R Sel Switch | A333.comms | nincs hozzá modell-elem |
| `laminar/A333/rtp_R/off_switch` | Radio Tuning Panel Right ON/OFF Switch | A333.comms | van hozzá animált/világító elem (név alapján): csak a kattintható terület hiányzik (Blender) (A320.acf) |
| `laminar/A333/rtp_R/vhf_1/sel_switch` | Radio Tuning Panel Right VHF L Sel Switch | A333.comms | nincs hozzá modell-elem |
| `laminar/A333/rtp_R/vhf_2/sel_switch` | Radio Tuning Panel Right VHF C Sel Switch | A333.comms | nincs hozzá modell-elem |
| `laminar/A333/rtp_R/vhf_3/sel_switch` | Radio Tuning Panel Right VHF R Sel Switch | A333.comms | nincs hozzá modell-elem |

### WIPERS (2)

| Parancs | Leírás | Modul | Állapot |
|---|---|---|---|
| `laminar/A333/buttons/misc/rain_repellent_capt` | Captain Rain Repellent, DEACTIVATED | A333.switches | nincs hozzá modell-elem |
| `laminar/A333/buttons/misc/rain_repellent_fo` | F/O Rain Repellent, DEACTIVATED | A333.switches | nincs hozzá modell-elem |
