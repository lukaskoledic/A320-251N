# Cockpit gomb-leltár

Generálta: `tools/cockpit_inventory.py`. Ne szerkeszd kézzel, futtasd újra a szkriptet.

Forrás: `FA_A320/Cockpit.obj` (kattintható területek), `FA_A320/plugins/xlua/scripts` (Lua parancsok), az összes `.obj` és az `A320.acf` (datarefek használata).

> A beépített `sim/...` parancsok **nincsenek ellenőrizve**, mert hiányzik az X-Plane `Commands.txt`. Futtasd így: `python3 tools/cockpit_inventory.py --commands-txt "<X-Plane 12>/Resources/plugins/Commands.txt"`.

## Összesítés

- Kattintható területek: **333**
  - X-Plane: 177
  - Lua: 99
  - X-Plane + Lua: 54
  - X-Plane dataref: 2
  - AviTab plugin: 1
- Lua parancsok, amelyeket egyetlen gomb sem hív: **215**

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
| 132 | Overhead | FLT CTL | Fac 2 | `laminar/A333/buttons/fcc/prim3_toggle` | tooltip és parancs nem egyezik | Ellenőrizni | [4281](../FA_A320/Cockpit.obj#L4281) |
| 133 | Overhead | FLT CTL | Elac 2 | `laminar/A333/buttons/fcc/prim2_toggle` | tooltip és parancs nem egyezik | Ellenőrizni | [4283](../FA_A320/Cockpit.obj#L4283) |
| 279 | Overhead | LIGHTS / SIGNS | NoSmoke Switch Down | `laminar/A333/switches/smoking_signs_dn` | tooltip és parancs nem egyezik | Ellenőrizni; X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4576](../FA_A320/Cockpit.obj#L4576) |
| 280 | Overhead | LIGHTS / SIGNS | NoSmoke Switch Up | `laminar/A333/switches/smoking_signs_up` | tooltip és parancs nem egyezik | Ellenőrizni; X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4578](../FA_A320/Cockpit.obj#L4578) |
| 4 | Glareshield (FCU/EFIS) | FCU / EFIS | Vertical Speed Hold | `sim/autopilot/alt_vs` | tooltip és parancs nem egyezik | Ellenőrizni | [3985](../FA_A320/Cockpit.obj#L3985) |
| 5 | Glareshield (FCU/EFIS) | FCU / EFIS | Exped | `sim/autopilot/altitude_hold` | tooltip és parancs nem egyezik | Ellenőrizni; X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [3987](../FA_A320/Cockpit.obj#L3987) |
| 9 | Glareshield (FCU/EFIS) | FCU / EFIS | AT Speed Mode | `sim/autopilot/autothrottle_on` | tooltip és parancs nem egyezik | Ellenőrizni | [3995](../FA_A320/Cockpit.obj#L3995) |
| 12 | Glareshield (FCU/EFIS) | FCU / EFIS | Localizer | `sim/autopilot/NAV` | tooltip és parancs nem egyezik | Ellenőrizni; X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4001](../FA_A320/Cockpit.obj#L4001) |
| 15 | Glareshield (FCU/EFIS) | FCU / EFIS | Heading Mode | `sim/autopilot/gpss` | tooltip és parancs nem egyezik | Ellenőrizni | [4007](../FA_A320/Cockpit.obj#L4007) |
| 18 | Glareshield (FCU/EFIS) | FCU / EFIS | AT Vnav Mode | `sim/autopilot/spd_intv` | tooltip és parancs nem egyezik | Ellenőrizni | [4013](../FA_A320/Cockpit.obj#L4013) |
| 88 | Glareshield (FCU/EFIS) | FCU / EFIS | MFD Mode Up/Down | `laminar/A333/knobs/fo_EFIS_knob_right`<br>`laminar/A333/knobs/fo_EFIS_knob_left` | tooltip és parancs nem egyezik | Ellenőrizni; X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4169](../FA_A320/Cockpit.obj#L4169) |
| 91 | Glareshield (FCU/EFIS) | FCU / EFIS | MFD Mode Up/Down | `laminar/A333/knobs/capt_EFIS_knob_right`<br>`laminar/A333/knobs/capt_EFIS_knob_left` | tooltip és parancs nem egyezik | Ellenőrizni | [4175](../FA_A320/Cockpit.obj#L4175) |
| 86 | Main panel | FCU / EFIS | Terrain MFD On/Off | `sim/instruments/EFIS_terr` | tooltip és parancs nem egyezik | Ellenőrizni; X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4165](../FA_A320/Cockpit.obj#L4165) |
| 90 | Main panel | FCU / EFIS | Terrain MFD On/Off | `sim/instruments/EFIS_copilot_terr` | tooltip és parancs nem egyezik | Ellenőrizni; X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4173](../FA_A320/Cockpit.obj#L4173) |
| 277 | Main panel | GEAR / BRAKES | Nosewheel Steering On/Off | `sim/flight_controls/nwheel_steer_on`<br>`sim/flight_controls/nwheel_steer_off` | tooltip és parancs nem egyezik | Ellenőrizni | [4572](../FA_A320/Cockpit.obj#L4572) |
| 105 | Pedestal | ENG | Engine Mode | `laminar/A333/switch/eng_mode_right`<br>`laminar/A333/switch/eng_mode_left` | tooltip és parancs nem egyezik | Ellenőrizni | [4203](../FA_A320/Cockpit.obj#L4203) |
| 309 | Pedestal | GEAR / BRAKES | Speedbrake | `sim/flight_controls/speed_brakes_up_one`<br>`sim/flight_controls/speed_brakes_down_one` | tooltip és parancs nem egyezik | Ellenőrizni | [4669](../FA_A320/Cockpit.obj#L4669) |
| 98 | Overhead | AIR COND / BLEED | Engine 1 Bleed Air | `sim/bleed_air/engine_1_toggle` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4189](../FA_A320/Cockpit.obj#L4189) |
| 101 | Overhead | AIR COND / BLEED | Engine 2 Bleed Air | `sim/bleed_air/engine_2_toggle` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4195](../FA_A320/Cockpit.obj#L4195) |
| 130 | Overhead | AIR COND / BLEED | Cargo Ventilation | `laminar/A333/buttons/cargo_cond/fwd_isol_valve_tog` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4277](../FA_A320/Cockpit.obj#L4277) |
| 131 | Overhead | AIR COND / BLEED | Aft Iso Valve | `laminar/A333/buttons/cargo_cond/bulk_isol_valve_tog` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4279](../FA_A320/Cockpit.obj#L4279) |
| 301 | Overhead | ANTI ICE | Probe and Window Heat | `laminar/A333/buttons/probe_window_heat_toggle` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4645](../FA_A320/Cockpit.obj#L4645) |
| 93 | Overhead | CALLS / EVAC | Emergency Call On/Off | `laminar/A333/buttons/call/emergency_toggle` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4179](../FA_A320/Cockpit.obj#L4179) |
| 106 | Overhead | CALLS / EVAC | Captain Evac Command | `laminar/A333/buttons/evac_command_tog` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4205](../FA_A320/Cockpit.obj#L4205) |
| 1 | Overhead | ELEC | Ac Ess Feed Alternate | `laminar/A333/buttons/ACESSFeed_toggle` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [3979](../FA_A320/Cockpit.obj#L3979) |
| 66 | Overhead | ELEC | Cross Tie electrical busses | `sim/electrical/cross_tie_toggle` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4109](../FA_A320/Cockpit.obj#L4109) |
| 127 | Overhead | ELEC | Engine 1 Generator On/Off | `sim/electrical/generator_1_toggle` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4271](../FA_A320/Cockpit.obj#L4271) |
| 128 | Overhead | ELEC | Engine 2 Generator On/Off | `sim/electrical/generator_2_toggle` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4273](../FA_A320/Cockpit.obj#L4273) |
| 294 | Overhead | FIRE | ENG 1 AGENT 1 | `laminar/A333/fire/buttons/eng1_agent1_push` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4631](../FA_A320/Cockpit.obj#L4631) |
| 295 | Overhead | FIRE | ENG 1 AGENT 2 | `laminar/A333/fire/buttons/eng1_agent2_push` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4633](../FA_A320/Cockpit.obj#L4633) |
| 296 | Overhead | FIRE | APU AGENT | `laminar/A333/fire/buttons/apu_agent_push` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4635](../FA_A320/Cockpit.obj#L4635) |
| 297 | Overhead | FIRE | ENG 2 AGENT 1 | `laminar/A333/fire/buttons/eng2_agent1_push` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4637](../FA_A320/Cockpit.obj#L4637) |
| 298 | Overhead | FIRE | ENG 2 AGENT 2 | `laminar/A333/fire/buttons/eng2_agent2_push` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4639](../FA_A320/Cockpit.obj#L4639) |
| 116 | Overhead | FUEL | Center Left Fuel Pump On/Off | `laminar/A333/switches/center_left_pump_toggle` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4241](../FA_A320/Cockpit.obj#L4241) |
| 117 | Overhead | FUEL | Center Right Fuel Pump On/Off | `laminar/A333/switches/center_right_pump_toggle` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4243](../FA_A320/Cockpit.obj#L4243) |
| 118 | Overhead | FUEL | Right 1 Fuel Pump On/Off | `laminar/A333/switches/right1_pump_toggle` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4245](../FA_A320/Cockpit.obj#L4245) |
| 119 | Overhead | FUEL | Left 1 Fuel Pump On/Off | `laminar/A333/switches/left1_pump_toggle` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4247](../FA_A320/Cockpit.obj#L4247) |
| 120 | Overhead | FUEL | Right 2 Fuel Pump On/Off | `laminar/A333/switches/right2_pump_toggle` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4249](../FA_A320/Cockpit.obj#L4249) |
| 121 | Overhead | FUEL | Left 2 Fuel Pump On/Off | `laminar/A333/switches/left2_pump_toggle` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4251](../FA_A320/Cockpit.obj#L4251) |
| 122 | Overhead | FUEL | Trim Fuel tank fwd xfer On/Off | `laminar/A333/switches/trim_xfr_toggle` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4253](../FA_A320/Cockpit.obj#L4253) |
| 124 | Overhead | GPWS | GPWS GS Mode | `laminar/A333/buttons/gpws/gs_mode_toggle` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4257](../FA_A320/Cockpit.obj#L4257) |
| 99 | Overhead | HYD | Engine 1 Hydraulic Pump On/Off | `sim/flight_controls/hydraulic_eng1A_tog` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4191](../FA_A320/Cockpit.obj#L4191) |
| 102 | Overhead | HYD | Engine 2 Hydraulic Pump On/Off | `sim/flight_controls/hydraulic_eng2B_tog` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4197](../FA_A320/Cockpit.obj#L4197) |
| 313 | Overhead | LIGHTS / SIGNS | Dome Light Switch Down | `laminar/A333/toggle_switch/dome_bright_dn` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4677](../FA_A320/Cockpit.obj#L4677) |
| 314 | Overhead | LIGHTS / SIGNS | Dome Light Switch Up | `laminar/A333/toggle_switch/dome_bright_up` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4679](../FA_A320/Cockpit.obj#L4679) |
| 65 | Overhead | OXY | Crew Oxygen On/Off | `sim/oxy/crew_valve_toggle` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4107](../FA_A320/Cockpit.obj#L4107) |
| 2 | Glareshield (FCU/EFIS) | FCU / EFIS | AP1 Switch | `sim/autopilot/servos_toggle` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [3981](../FA_A320/Cockpit.obj#L3981) |
| 3 | Glareshield (FCU/EFIS) | FCU / EFIS | AP2 Switch | `sim/autopilot/servos2_toggle` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [3983](../FA_A320/Cockpit.obj#L3983) |
| 6 | Glareshield (FCU/EFIS) | FCU / EFIS | Select Alt | `sim/autopilot/altitude_up`<br>`sim/autopilot/altitude_down` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [3989](../FA_A320/Cockpit.obj#L3989) |
| 17 | Glareshield (FCU/EFIS) | FCU / EFIS | Knots / Mach mode | `sim/autopilot/knots_mach_toggle` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4011](../FA_A320/Cockpit.obj#L4011) |
| 19 | Glareshield (FCU/EFIS) | FCU / EFIS | Approach Mode | `sim/autopilot/approach` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4015](../FA_A320/Cockpit.obj#L4015) |
| 42 | Glareshield (FCU/EFIS) | FCU / EFIS | Baro Up/Down | `sim/instruments/barometer_up`<br>`sim/instruments/barometer_down` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4061](../FA_A320/Cockpit.obj#L4061) |
| 43 | Glareshield (FCU/EFIS) | FCU / EFIS | Baro Up/Down | `sim/instruments/barometer_copilot_up`<br>`sim/instruments/barometer_copilot_down` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4063](../FA_A320/Cockpit.obj#L4063) |
| 310 | Glareshield (FCU/EFIS) | FCU / EFIS | Select Speed | `sim/autopilot/airspeed_up`<br>`sim/autopilot/airspeed_down` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4671](../FA_A320/Cockpit.obj#L4671) |
| 275 | Glareshield (FCU/EFIS) | LIGHTS / SIGNS |  | `sim/annunciator/clear_master_caution` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4568](../FA_A320/Cockpit.obj#L4568) |
| 276 | Glareshield (FCU/EFIS) | LIGHTS / SIGNS |  | `sim/annunciator/clear_master_warning` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4570](../FA_A320/Cockpit.obj#L4570) |
| 48 | Main panel | GEAR / BRAKES | Brake Cooling Fan | `laminar/A333/buttons/gear/brake_fan_tog` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4073](../FA_A320/Cockpit.obj#L4073) |
| 299 | Main panel | LIGHTS / SIGNS | Tablet BRT | `laminar/A333/buttons/tablet_brightness_up` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4641](../FA_A320/Cockpit.obj#L4641) |
| 300 | Main panel | LIGHTS / SIGNS | Tablet DIM | `laminar/A333/buttons/tablet_brightness_dn` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4643](../FA_A320/Cockpit.obj#L4643) |
| 320 | Pedestal | ATC / XPDR | 0 | `sim/transponder/transponder_digit_0` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4710](../FA_A320/Cockpit.obj#L4710) |
| 321 | Pedestal | ATC / XPDR | 1 | `sim/transponder/transponder_digit_1` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4712](../FA_A320/Cockpit.obj#L4712) |
| 322 | Pedestal | ATC / XPDR | 2 | `sim/transponder/transponder_digit_2` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4714](../FA_A320/Cockpit.obj#L4714) |
| 323 | Pedestal | ATC / XPDR | 3 | `sim/transponder/transponder_digit_3` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4716](../FA_A320/Cockpit.obj#L4716) |
| 324 | Pedestal | ATC / XPDR | 4 | `sim/transponder/transponder_digit_4` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4718](../FA_A320/Cockpit.obj#L4718) |
| 325 | Pedestal | ATC / XPDR | 5 | `sim/transponder/transponder_digit_5` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4720](../FA_A320/Cockpit.obj#L4720) |
| 326 | Pedestal | ATC / XPDR | 6 | `sim/transponder/transponder_digit_6` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4722](../FA_A320/Cockpit.obj#L4722) |
| 327 | Pedestal | ATC / XPDR | 7 | `sim/transponder/transponder_digit_7` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4724](../FA_A320/Cockpit.obj#L4724) |
| 328 | Pedestal | ATC / XPDR | CLR | `sim/transponder/transponder_CLR` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4726](../FA_A320/Cockpit.obj#L4726) |
| 330 | Pedestal | ATC / XPDR | IDENT | `sim/transponder/transponder_ident` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4730](../FA_A320/Cockpit.obj#L4730) |
| 68 | Pedestal | ECAM CP | All | `laminar/A333/button/ecam/all_mode` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4129](../FA_A320/Cockpit.obj#L4129) |
| 69 | Pedestal | ECAM CP | APU | `laminar/A333/button/ecam/apu_mode` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4131](../FA_A320/Cockpit.obj#L4131) |
| 70 | Pedestal | ECAM CP | Bleed | `laminar/A333/button/ecam/bleed_mode` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4133](../FA_A320/Cockpit.obj#L4133) |
| 71 | Pedestal | ECAM CP | Clr Capt | `laminar/A333/button/ecam/clr_capt` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4135](../FA_A320/Cockpit.obj#L4135) |
| 72 | Pedestal | ECAM CP | Clr FO | `laminar/A333/button/ecam/clr_fo` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4137](../FA_A320/Cockpit.obj#L4137) |
| 73 | Pedestal | ECAM CP | Cond | `laminar/A333/button/ecam/cond_mode` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4139](../FA_A320/Cockpit.obj#L4139) |
| 74 | Pedestal | ECAM CP | Door | `laminar/A333/button/ecam/door_mode` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4141](../FA_A320/Cockpit.obj#L4141) |
| 75 | Pedestal | ECAM CP | Elec | `laminar/A333/button/ecam/elec_mode` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4143](../FA_A320/Cockpit.obj#L4143) |
| 76 | Pedestal | ECAM CP | Emer Cancel | `laminar/A333/button/ecam/emer_cancel` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4145](../FA_A320/Cockpit.obj#L4145) |
| 77 | Pedestal | ECAM CP | Eng | `laminar/A333/button/ecam/eng_mode` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4147](../FA_A320/Cockpit.obj#L4147) |
| 78 | Pedestal | ECAM CP | F/Ctl | `laminar/A333/button/ecam/f_ctl_mode` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4149](../FA_A320/Cockpit.obj#L4149) |
| 79 | Pedestal | ECAM CP | Fuel | `laminar/A333/button/ecam/fuel_mode` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4151](../FA_A320/Cockpit.obj#L4151) |
| 80 | Pedestal | ECAM CP | Hyd | `laminar/A333/button/ecam/hyd_mode` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4153](../FA_A320/Cockpit.obj#L4153) |
| 81 | Pedestal | ECAM CP | Press | `laminar/A333/button/ecam/press_mode` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4155](../FA_A320/Cockpit.obj#L4155) |
| 82 | Pedestal | ECAM CP | RCL | `laminar/A333/button/ecam/rcl_mode` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4157](../FA_A320/Cockpit.obj#L4157) |
| 83 | Pedestal | ECAM CP | STS | `laminar/A333/button/ecam/sts_mode` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4159](../FA_A320/Cockpit.obj#L4159) |
| 84 | Pedestal | ECAM CP | TO Config | `laminar/A333/button/ecam/to_config_test` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4161](../FA_A320/Cockpit.obj#L4161) |
| 85 | Pedestal | ECAM CP | Wheel | `laminar/A333/button/ecam/wheel_mode` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4163](../FA_A320/Cockpit.obj#L4163) |
| 67 | Other | GEAR / BRAKES | Parking Brake On/Off | `sim/flight_controls/brakes_toggle_max` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4117](../FA_A320/Cockpit.obj#L4117) |
| 126 | Other | LIGHTS / SIGNS | Gear Up/Down | `sim/flight_controls/landing_gear_toggle` |  | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4268](../FA_A320/Cockpit.obj#L4268) |

## Összes kattintható terület, terület és panel szerint

### Overhead (90)

| # | Panel | Tooltip | Típus | Parancs / dataref | Forrás | Visszajelzés | Javítás | Sor |
|---|---|---|---|---|---|---|---|---|
| 24 | ADIRS | Adir 2 Toggle | command | `laminar/A333/buttons/adirs/adr2_toggle` | Lua: A333.switches | valószínű, kapcsolódó dataref (objects/FDButtons.obj) | – | [4025](../FA_A320/Cockpit.obj#L4025) |
| 27 | ADIRS | Adir 3 Toggle | command | `laminar/A333/buttons/adirs/adr3_toggle` | Lua: A333.switches | valószínű, kapcsolódó dataref (objects/FDButtons.obj) | – | [4031](../FA_A320/Cockpit.obj#L4031) |
| 21 | ADIRS | Adir 1 Toggle | command | `laminar/A333/buttons/adirs/adr1_toggle` | Lua: A333.switches | valószínű, kapcsolódó dataref (objects/FDButtons.obj) | – | [4019](../FA_A320/Cockpit.obj#L4019) |
| 26 | ADIRS | Adir 2 Knob | knob | `laminar/A333/knobs/adirs/ir2_knob_right`<br>`laminar/A333/knobs/adirs/ir2_knob_left` | Lua: A333.switches | igen (objects/FDButtons.obj) | – | [4029](../FA_A320/Cockpit.obj#L4029) |
| 29 | ADIRS | Adir 3 Knob | knob | `laminar/A333/knobs/adirs/ir3_knob_right`<br>`laminar/A333/knobs/adirs/ir3_knob_left` | Lua: A333.switches | igen (objects/FDButtons.obj) | – | [4035](../FA_A320/Cockpit.obj#L4035) |
| 23 | ADIRS | Adir 1 Knob | knob | `laminar/A333/knobs/adirs/ir1_knob_right`<br>`laminar/A333/knobs/adirs/ir1_knob_left` | Lua: A333.switches | igen (objects/FDButtons.obj) | – | [4023](../FA_A320/Cockpit.obj#L4023) |
| 25 | ADIRS | Ir 2 Toggle | command | `laminar/A333/buttons/adirs/ir2_toggle` | Lua: A333.switches | valószínű, kapcsolódó dataref (objects/FDButtons.obj) | – | [4027](../FA_A320/Cockpit.obj#L4027) |
| 28 | ADIRS | Ir 3 Toggle | command | `laminar/A333/buttons/adirs/ir3_toggle` | Lua: A333.switches | valószínű, kapcsolódó dataref (objects/FDButtons.obj) | – | [4033](../FA_A320/Cockpit.obj#L4033) |
| 22 | ADIRS | Ir 1 Toggle | command | `laminar/A333/buttons/adirs/ir1_toggle` | Lua: A333.switches | valószínű, kapcsolódó dataref (objects/FDButtons.obj) | – | [4021](../FA_A320/Cockpit.obj#L4021) |
| 98 | AIR COND / BLEED | Engine 1 Bleed Air | command | `sim/bleed_air/engine_1_toggle` | X-Plane + Lua: felülírja (A333.switches) | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4189](../FA_A320/Cockpit.obj#L4189) |
| 305 | AIR COND / BLEED | Ram Air | command | `laminar/A333/switches/ram_air_toggle` | Lua: A333.switches | igen (A320.acf) | – | [4653](../FA_A320/Cockpit.obj#L4653) |
| 101 | AIR COND / BLEED | Engine 2 Bleed Air | command | `sim/bleed_air/engine_2_toggle` | X-Plane + Lua: felülírja (A333.switches) | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4195](../FA_A320/Cockpit.obj#L4195) |
| 49 | AIR COND / BLEED | Cabine Fans On/Off | command | `laminar/A333/buttons/cabin_fan_tog` | Lua: A333.switches | valószínű, kapcsolódó dataref (A320.acf) | – | [4075](../FA_A320/Cockpit.obj#L4075) |
| 284 | AIR COND / BLEED | Pack 1 On/Off | command | `sim/bleed_air/pack_left_toggle` | X-Plane + Lua: kiegészíti (A333.switches) | igen (A320.acf) | – | [4611](../FA_A320/Cockpit.obj#L4611) |
| 283 | AIR COND / BLEED | Pack 2 On/Off | command | `sim/bleed_air/pack_right_toggle` | X-Plane + Lua: kiegészíti (A333.switches) | igen (A320.acf) | – | [4609](../FA_A320/Cockpit.obj#L4609) |
| 129 | AIR COND / BLEED | Hot Air On/Off | command | `laminar/A333/switches/hot_air1_toggle` | Lua: A333.switches | valószínű, kapcsolódó dataref (objects/FDButtons.obj) | – | [4275](../FA_A320/Cockpit.obj#L4275) |
| 130 | AIR COND / BLEED | Cargo Ventilation | command | `laminar/A333/buttons/cargo_cond/fwd_isol_valve_tog` | Lua: A333.switches | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4277](../FA_A320/Cockpit.obj#L4277) |
| 131 | AIR COND / BLEED | Aft Iso Valve | command | `laminar/A333/buttons/cargo_cond/bulk_isol_valve_tog` | Lua: A333.switches | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4279](../FA_A320/Cockpit.obj#L4279) |
| 302 | ANTI ICE | Wing Heat | command | `sim/ice/wing_tai_tog` | X-Plane: nem ellenőrzött | X-Plane | – | [4647](../FA_A320/Cockpit.obj#L4647) |
| 303 | ANTI ICE | Engine 1 Heat | command | `sim/ice/inlet_eai0_tog` | X-Plane: nem ellenőrzött | X-Plane | – | [4649](../FA_A320/Cockpit.obj#L4649) |
| 304 | ANTI ICE | Engine 1 Heat | command | `sim/ice/inlet_eai1_tog` | X-Plane: nem ellenőrzött | X-Plane | – | [4651](../FA_A320/Cockpit.obj#L4651) |
| 301 | ANTI ICE | Probe and Window Heat | command | `laminar/A333/buttons/probe_window_heat_toggle` | Lua: A333.switches | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4645](../FA_A320/Cockpit.obj#L4645) |
| 33 | APU | APU Starter | command | `sim/electrical/APU_start` | X-Plane + Lua: kiegészíti (A333.switches) | igen (A320.acf) | – | [4043](../FA_A320/Cockpit.obj#L4043) |
| 32 | APU | APU Master | switch_ud | `sim/electrical/APU_on`<br>`sim/electrical/APU_off` | X-Plane + Lua: kiegészíti (A333.switches) | igen (A320.acf) | – | [4041](../FA_A320/Cockpit.obj#L4041) |
| 30 | APU | APU Bleed | command | `sim/bleed_air/apu_toggle` | X-Plane + Lua: felülírja (A333.switches) | igen (A320.acf) | – | [4037](../FA_A320/Cockpit.obj#L4037) |
| 31 | APU | Apu Generator On/Off | command | `laminar/A333/buttons/APU_gen_toggle` | Lua: A333.switches | igen (A320.acf) | – | [4039](../FA_A320/Cockpit.obj#L4039) |
| 93 | CALLS / EVAC | Emergency Call On/Off | command | `laminar/A333/buttons/call/emergency_toggle` | Lua: A333.switches | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4179](../FA_A320/Cockpit.obj#L4179) |
| 106 | CALLS / EVAC | Captain Evac Command | command | `laminar/A333/buttons/evac_command_tog` | Lua: A333.switches | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4205](../FA_A320/Cockpit.obj#L4205) |
| 127 | ELEC | Engine 1 Generator On/Off | command | `sim/electrical/generator_1_toggle` | X-Plane + Lua: kiegészíti (A333.switches) | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4271](../FA_A320/Cockpit.obj#L4271) |
| 107 | ELEC | External GPU Power | command | `laminar/A333/buttons/external_powerA_toggle` | Lua: A333.switches | igen (A320.acf) | – | [4207](../FA_A320/Cockpit.obj#L4207) |
| 128 | ELEC | Engine 2 Generator On/Off | command | `sim/electrical/generator_2_toggle` | X-Plane + Lua: kiegészíti (A333.switches) | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4273](../FA_A320/Cockpit.obj#L4273) |
| 66 | ELEC | Cross Tie electrical busses | command | `sim/electrical/cross_tie_toggle` | X-Plane + Lua: kiegészíti (A333.switches) | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4109](../FA_A320/Cockpit.obj#L4109) |
| 125 | ELEC | Galley & Cabine Elec | command | `laminar/A333/buttons/galley_toggle` | Lua: A333.switches | valószínű, kapcsolódó dataref (objects/FDButtons.obj) | – | [4259](../FA_A320/Cockpit.obj#L4259) |
| 1 | ELEC | Ac Ess Feed Alternate | command | `laminar/A333/buttons/ACESSFeed_toggle` | Lua: A333.switches | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [3979](../FA_A320/Cockpit.obj#L3979) |
| 44 | ELEC | Battery 1 Switch | command | `sim/electrical/battery_1_toggle` | X-Plane + Lua: kiegészíti (A333.switches) | igen (A320.acf) | – | [4065](../FA_A320/Cockpit.obj#L4065) |
| 45 | ELEC | Battery 2 Switch | command | `sim/electrical/battery_2_toggle` | X-Plane + Lua: kiegészíti (A333.switches) | igen (A320.acf) | – | [4067](../FA_A320/Cockpit.obj#L4067) |
| 64 | ELEC | Commercial Elec | command | `laminar/A333/buttons/commercial_toggle` | Lua: A333.switches | valószínű, kapcsolódó dataref (objects/FDButtons.obj) | – | [4105](../FA_A320/Cockpit.obj#L4105) |
| 319 | FCU / EFIS | GPWS Terrain | command | `laminar/A333/buttons/gpws/terr_toggle` | Lua: A333.switches | valószínű, kapcsolódó dataref (objects/FDButtons.obj) | – | [4689](../FA_A320/Cockpit.obj#L4689) |
| 296 | FIRE | APU AGENT | command | `laminar/A333/fire/buttons/apu_agent_push` | Lua: A333.fire | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4635](../FA_A320/Cockpit.obj#L4635) |
| 292 | FIRE | APU FIRE TEST | command | `laminar/A333/fire/buttons/apu_fire_test_push` | Lua: A333.fire | igen (objects/FDButtons.obj) | – | [4627](../FA_A320/Cockpit.obj#L4627) |
| 293 | FIRE | ENG 2 FIRE TEST | command | `laminar/A333/fire/buttons/eng_fire_test_push` | Lua: A333.fire | X-Plane parancsot hív | – | [4629](../FA_A320/Cockpit.obj#L4629) |
| 291 | FIRE | ENG 1 FIRE TEST | command | `laminar/A333/fire/buttons/eng_fire_test_push` | Lua: A333.fire | X-Plane parancsot hív | – | [4625](../FA_A320/Cockpit.obj#L4625) |
| 288 | FIRE | ENG 1 FIRE P/B | command | `laminar/A333/fire/switches/engine1_fire_pb` | Lua: A333.switches | X-Plane parancsot hív | – | [4619](../FA_A320/Cockpit.obj#L4619) |
| 290 | FIRE | ENG 2 FIRE P/B | command | `laminar/A333/fire/switches/engine2_fire_pb` | Lua: A333.switches | X-Plane parancsot hív | – | [4623](../FA_A320/Cockpit.obj#L4623) |
| 289 | FIRE | APU FIRE P/B | command | `laminar/A333/fire/switches/apu_fire_pb` | Lua: A333.switches | X-Plane parancsot hív | – | [4621](../FA_A320/Cockpit.obj#L4621) |
| 294 | FIRE | ENG 1 AGENT 1 | command | `laminar/A333/fire/buttons/eng1_agent1_push` | Lua: A333.fire | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4631](../FA_A320/Cockpit.obj#L4631) |
| 295 | FIRE | ENG 1 AGENT 2 | command | `laminar/A333/fire/buttons/eng1_agent2_push` | Lua: A333.fire | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4633](../FA_A320/Cockpit.obj#L4633) |
| 297 | FIRE | ENG 2 AGENT 1 | command | `laminar/A333/fire/buttons/eng2_agent1_push` | Lua: A333.fire | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4637](../FA_A320/Cockpit.obj#L4637) |
| 298 | FIRE | ENG 2 AGENT 2 | command | `laminar/A333/fire/buttons/eng2_agent2_push` | Lua: A333.fire | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4639](../FA_A320/Cockpit.obj#L4639) |
| 110 | FLAPS / SPEEDBRAKE | GPWS Flap Mode | command | `laminar/A333/buttons/gpws/flap_mode_toggle` | Lua: A333.switches | valószínű, kapcsolódó dataref (objects/FDButtons.obj) | – | [4213](../FA_A320/Cockpit.obj#L4213) |
| 133 | FLT CTL | Elac 2 | command | `laminar/A333/buttons/fcc/prim2_toggle` | Lua: A333.switches | igen (A320.acf, objects/FDButtons.obj) | Ellenőrizni | [4283](../FA_A320/Cockpit.obj#L4283) |
| 134 | FLT CTL | Sec 2 | command | `laminar/A333/buttons/fcc/sec2_toggle` | Lua: A333.switches | igen (A320.acf, objects/FDButtons.obj) | – | [4285](../FA_A320/Cockpit.obj#L4285) |
| 132 | FLT CTL | Fac 2 | command | `laminar/A333/buttons/fcc/prim3_toggle` | Lua: A333.switches | igen (A320.acf, objects/FDButtons.obj) | Ellenőrizni | [4281](../FA_A320/Cockpit.obj#L4281) |
| 113 | FLT CTL | Flight Computer Prim 1 On/Off | command | `laminar/A333/buttons/fcc/prim1_toggle` | Lua: A333.switches | igen (A320.acf) | – | [4235](../FA_A320/Cockpit.obj#L4235) |
| 112 | FLT CTL | Flight Computer Sec 1 On/Off | command | `laminar/A333/buttons/fcc/sec1_toggle` | Lua: A333.switches | igen (A320.acf) | – | [4233](../FA_A320/Cockpit.obj#L4233) |
| 333 | FLT CTL | Yaw Damper On/Off | command | `sim/systems/yaw_damper_toggle` | X-Plane + Lua: kiegészíti (A333.switches) | igen (objects/FDButtons.obj) | – | [4752](../FA_A320/Cockpit.obj#L4752) |
| 119 | FUEL | Left 1 Fuel Pump On/Off | command | `laminar/A333/switches/left1_pump_toggle` | Lua: A333.switches | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4247](../FA_A320/Cockpit.obj#L4247) |
| 118 | FUEL | Right 1 Fuel Pump On/Off | command | `laminar/A333/switches/right1_pump_toggle` | Lua: A333.switches | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4245](../FA_A320/Cockpit.obj#L4245) |
| 116 | FUEL | Center Left Fuel Pump On/Off | command | `laminar/A333/switches/center_left_pump_toggle` | Lua: A333.switches | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4241](../FA_A320/Cockpit.obj#L4241) |
| 122 | FUEL | Trim Fuel tank fwd xfer On/Off | command | `laminar/A333/switches/trim_xfr_toggle` | Lua: A333.switches | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4253](../FA_A320/Cockpit.obj#L4253) |
| 117 | FUEL | Center Right Fuel Pump On/Off | command | `laminar/A333/switches/center_right_pump_toggle` | Lua: A333.switches | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4243](../FA_A320/Cockpit.obj#L4243) |
| 121 | FUEL | Left 2 Fuel Pump On/Off | command | `laminar/A333/switches/left2_pump_toggle` | Lua: A333.switches | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4251](../FA_A320/Cockpit.obj#L4251) |
| 120 | FUEL | Right 2 Fuel Pump On/Off | command | `laminar/A333/switches/right2_pump_toggle` | Lua: A333.switches | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4249](../FA_A320/Cockpit.obj#L4249) |
| 123 | FUEL | Wing XFeed On/Off | command | `laminar/A333/switches/wing_x_feed_toggle` | Lua: A333.switches | valószínű, kapcsolódó dataref (objects/FDButtons.obj) | – | [4255](../FA_A320/Cockpit.obj#L4255) |
| 315 | GPWS | GPWS Sys | command | `laminar/A333/buttons/gpws/sys_toggle` | Lua: A333.switches | valószínű, kapcsolódó dataref (objects/FDButtons.obj) | – | [4681](../FA_A320/Cockpit.obj#L4681) |
| 124 | GPWS | GPWS GS Mode | command | `laminar/A333/buttons/gpws/gs_mode_toggle` | Lua: A333.switches | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4257](../FA_A320/Cockpit.obj#L4257) |
| 99 | HYD | Engine 1 Hydraulic Pump On/Off | command | `sim/flight_controls/hydraulic_eng1A_tog` | X-Plane + Lua: kiegészíti (A333.switches) | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4191](../FA_A320/Cockpit.obj#L4191) |
| 104 | HYD | Blue Electric Hydraulic Pump On/Off | command | `laminar/A330/buttons/hyd/elec_blue_toggle` | Lua: A333.switches | valószínű, kapcsolódó dataref (A320.acf, objects/FDButtons.obj) | – | [4201](../FA_A320/Cockpit.obj#L4201) |
| 102 | HYD | Engine 2 Hydraulic Pump On/Off | command | `sim/flight_controls/hydraulic_eng2B_tog` | X-Plane + Lua: kiegészíti (A333.switches) | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4197](../FA_A320/Cockpit.obj#L4197) |
| 97 | HYD | Yellow Electric Hydraulic Pump On/Off | command | `laminar/A330/buttons/hyd/elec_yellow_toggle` | Lua: A333.switches | valószínű, kapcsolódó dataref (A320.acf, objects/FDButtons.obj) | – | [4187](../FA_A320/Cockpit.obj#L4187) |
| 96 | HYD | Green Electric Hydraulic Pump On/Off | command | `laminar/A330/buttons/hyd/elec_green_toggle` | Lua: A333.switches | valószínű, kapcsolódó dataref (A320.acf, objects/FDButtons.obj) | – | [4185](../FA_A320/Cockpit.obj#L4185) |
| 94 | LIGHTS / SIGNS | Emer Exit Light Down | command | `laminar/A333/toggle_switch/emer_exit_lt_dn` | Lua: A333.lighting | igen (objects/FDButtons.obj) | – | [4181](../FA_A320/Cockpit.obj#L4181) |
| 307 | LIGHTS / SIGNS | Seatbelt Switch Down | command | `laminar/A333/switches/seatbelt_signs_dn` | Lua: A333.switches | igen (objects/FDButtons.obj) | – | [4665](../FA_A320/Cockpit.obj#L4665) |
| 279 | LIGHTS / SIGNS | NoSmoke Switch Down | command | `laminar/A333/switches/smoking_signs_dn` | Lua: A333.switches | nincs: a datarefjeit egy OBJ sem használja | Ellenőrizni; X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4576](../FA_A320/Cockpit.obj#L4576) |
| 318 | LIGHTS / SIGNS | Landing Light L | command | `sim/lights/landing_01_light_tog` | X-Plane: nem ellenőrzött | X-Plane | – | [4687](../FA_A320/Cockpit.obj#L4687) |
| 317 | LIGHTS / SIGNS | Landing Light R | command | `sim/lights/landing_03_light_tog` | X-Plane: nem ellenőrzött | X-Plane | – | [4685](../FA_A320/Cockpit.obj#L4685) |
| 316 | LIGHTS / SIGNS | Taxi Light Switch | command | `sim/lights/taxi_lights_toggle` | X-Plane: nem ellenőrzött | X-Plane | – | [4683](../FA_A320/Cockpit.obj#L4683) |
| 95 | LIGHTS / SIGNS | Emer Exit Light Up | command | `laminar/A333/toggle_switch/emer_exit_lt_up` | Lua: A333.lighting | igen (objects/FDButtons.obj) | – | [4183](../FA_A320/Cockpit.obj#L4183) |
| 308 | LIGHTS / SIGNS | Seatbelt Switch Up | command | `laminar/A333/switches/seatbelt_signs_up` | Lua: A333.switches | igen (objects/FDButtons.obj) | – | [4667](../FA_A320/Cockpit.obj#L4667) |
| 280 | LIGHTS / SIGNS | NoSmoke Switch Up | command | `laminar/A333/switches/smoking_signs_up` | Lua: A333.switches | nincs: a datarefjeit egy OBJ sem használja | Ellenőrizni; X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4578](../FA_A320/Cockpit.obj#L4578) |
| 47 | LIGHTS / SIGNS | Nav and Logo Light Switch | command | `laminar/A333/toggle_switch/nav_light_pos_dn` | Lua: A333.lighting | igen (objects/FDButtons.obj) | – | [4071](../FA_A320/Cockpit.obj#L4071) |
| 311 | LIGHTS / SIGNS | Strobe Light Switch | command | `laminar/A333/toggle_switch/strobe_pos_dn` | Lua: A333.lighting | igen (objects/FDButtons.obj) | – | [4673](../FA_A320/Cockpit.obj#L4673) |
| 313 | LIGHTS / SIGNS | Dome Light Switch Down | command | `laminar/A333/toggle_switch/dome_bright_dn` | Lua: A333.lighting | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4677](../FA_A320/Cockpit.obj#L4677) |
| 46 | LIGHTS / SIGNS | Beacon Light Switch | command | `sim/lights/beacon_lights_toggle` | X-Plane: nem ellenőrzött | X-Plane | – | [4069](../FA_A320/Cockpit.obj#L4069) |
| 278 | LIGHTS / SIGNS | Nav and Logo Light Switch | command | `laminar/A333/toggle_switch/nav_light_pos_up` | Lua: A333.lighting | igen (objects/FDButtons.obj) | – | [4574](../FA_A320/Cockpit.obj#L4574) |
| 312 | LIGHTS / SIGNS | Strobe Light Switch Up | command | `laminar/A333/toggle_switch/strobe_pos_up` | Lua: A333.lighting | igen (objects/FDButtons.obj) | – | [4675](../FA_A320/Cockpit.obj#L4675) |
| 314 | LIGHTS / SIGNS | Dome Light Switch Up | command | `laminar/A333/toggle_switch/dome_bright_up` | Lua: A333.lighting | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4679](../FA_A320/Cockpit.obj#L4679) |
| 65 | OXY | Crew Oxygen On/Off | command | `sim/oxy/crew_valve_toggle` | X-Plane + Lua: kiegészíti (A333.switches) | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4107](../FA_A320/Cockpit.obj#L4107) |
| 332 | WIPERS | Wiper Right | knob | `sim/systems/wipers2_up`<br>`sim/systems/wipers2_dn` | X-Plane + Lua: felülírja (A333.switches) | igen (objects/FDButtons.obj) | – | [4750](../FA_A320/Cockpit.obj#L4750) |
| 331 | WIPERS | Wiper Left | knob | `sim/systems/wipers_up`<br>`sim/systems/wipers_dn` | X-Plane + Lua: felülírja (A333.switches) | igen (objects/FDButtons.obj) | – | [4732](../FA_A320/Cockpit.obj#L4732) |

### Glareshield (FCU/EFIS) (38)

| # | Panel | Tooltip | Típus | Parancs / dataref | Forrás | Visszajelzés | Javítás | Sor |
|---|---|---|---|---|---|---|---|---|
| 287 | AVITAB | Turn Tablet On / Off | toggle | `avitab/panel_powered` | AviTab plugin |  | – | [4617](../FA_A320/Cockpit.obj#L4617) |
| 51 | CLOCK | Chrono Cycle | command | `sim/instruments/chrono3_cycle` | X-Plane: nem ellenőrzött | X-Plane | – | [4079](../FA_A320/Cockpit.obj#L4079) |
| 50 | CLOCK | Chrono Cycle | command | `sim/instruments/chrono2_cycle` | X-Plane: nem ellenőrzött | X-Plane | – | [4077](../FA_A320/Cockpit.obj#L4077) |
| 17 | FCU / EFIS | Knots / Mach mode | command | `sim/autopilot/knots_mach_toggle` | X-Plane + Lua: kiegészíti (A333.autopilot) | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4011](../FA_A320/Cockpit.obj#L4011) |
| 2 | FCU / EFIS | AP1 Switch | command | `sim/autopilot/servos_toggle` | X-Plane + Lua: kiegészíti (A333.autopilot) | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [3981](../FA_A320/Cockpit.obj#L3981) |
| 3 | FCU / EFIS | AP2 Switch | command | `sim/autopilot/servos2_toggle` | X-Plane + Lua: kiegészíti (A333.autopilot) | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [3983](../FA_A320/Cockpit.obj#L3983) |
| 38 | FCU / EFIS | Baro InHg / Hpa | knob | `laminar/A333/knob/baro/capt_inHg`<br>`laminar/A333/knob/baro/capt_hPa` | Lua: A333.switches | igen (A320.acf) | – | [4053](../FA_A320/Cockpit.obj#L4053) |
| 39 | FCU / EFIS | Baro InHg / Hpa | knob | `laminar/A333/knob/baro/capt_hPa`<br>`laminar/A333/knob/baro/capt_inHg` | Lua: A333.switches | igen (A320.acf) | – | [4055](../FA_A320/Cockpit.obj#L4055) |
| 12 | FCU / EFIS | Localizer | command | `sim/autopilot/NAV` | X-Plane + Lua: kiegészíti (A333.autopilot) | nincs: a datarefjeit egy OBJ sem használja | Ellenőrizni; X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4001](../FA_A320/Cockpit.obj#L4001) |
| 37 | FCU / EFIS | Auto Throttle Switch | command | `laminar/A333/autopilot/a_thr_toggle` | Lua: A333.autopilot | igen (A320.acf) | – | [4051](../FA_A320/Cockpit.obj#L4051) |
| 5 | FCU / EFIS | Exped | command | `sim/autopilot/altitude_hold` | X-Plane + Lua: kiegészíti (A333.autopilot) | nincs: a datarefjeit egy OBJ sem használja | Ellenőrizni; X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [3987](../FA_A320/Cockpit.obj#L3987) |
| 19 | FCU / EFIS | Approach Mode | command | `sim/autopilot/approach` | X-Plane + Lua: kiegészíti (A333.autopilot) | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4015](../FA_A320/Cockpit.obj#L4015) |
| 108 | FCU / EFIS | FD bars On/Off | command | `sim/autopilot/fdir_command_bars_toggle` | X-Plane + Lua: kiegészíti (A333.switches) | igen (objects/FDButtons.obj) | – | [4209](../FA_A320/Cockpit.obj#L4209) |
| 109 | FCU / EFIS | FD 2 bars On/Off | command | `sim/autopilot/fdir2_command_bars_toggle` | X-Plane + Lua: kiegészíti (A333.switches) | igen (objects/FDButtons.obj) | – | [4211](../FA_A320/Cockpit.obj#L4211) |
| 10 | FCU / EFIS | Glidescope Mode Toggle | command | `laminar/A333/buttons/capt_ils_bars_push` | Lua: A333.switches | igen (A320.acf) | – | [3997](../FA_A320/Cockpit.obj#L3997) |
| 11 | FCU / EFIS | Glidescope Mode Toggle | command | `laminar/A333/buttons/fo_ils_bars_push` | Lua: A333.switches | igen (A320.acf) | – | [3999](../FA_A320/Cockpit.obj#L3999) |
| 91 | FCU / EFIS | MFD Mode Up/Down | knob | `laminar/A333/knobs/capt_EFIS_knob_right`<br>`laminar/A333/knobs/capt_EFIS_knob_left` | Lua: A333.switches | igen (objects/FDButtons.obj) | Ellenőrizni | [4175](../FA_A320/Cockpit.obj#L4175) |
| 92 | FCU / EFIS | MFD Zoom In/Out | knob | `sim/instruments/map_zoom_out`<br>`sim/instruments/map_zoom_in` | X-Plane: nem ellenőrzött | X-Plane | – | [4177](../FA_A320/Cockpit.obj#L4177) |
| 89 | FCU / EFIS | MFD Zoom In/Out | knob | `sim/instruments/map_copilot_zoom_out`<br>`sim/instruments/map_copilot_zoom_in` | X-Plane: nem ellenőrzött | X-Plane | – | [4171](../FA_A320/Cockpit.obj#L4171) |
| 88 | FCU / EFIS | MFD Mode Up/Down | knob | `laminar/A333/knobs/fo_EFIS_knob_right`<br>`laminar/A333/knobs/fo_EFIS_knob_left` | Lua: A333.switches | nincs: a datarefjeit egy OBJ sem használja | Ellenőrizni; X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4169](../FA_A320/Cockpit.obj#L4169) |
| 20 | FCU / EFIS | Select Vertical Speed | switch_lr | `sim/autopilot/vertical_speed_up`<br>`sim/autopilot/vertical_speed_down` | X-Plane + Lua: kiegészíti (A333.autopilot) | igen (A320.acf) | – | [4017](../FA_A320/Cockpit.obj#L4017) |
| 14 | FCU / EFIS | Select Heading | switch_lr | `sim/autopilot/heading_up`<br>`sim/autopilot/heading_down` | X-Plane + Lua: kiegészíti (A333.autopilot) | igen (A320.acf) | – | [4005](../FA_A320/Cockpit.obj#L4005) |
| 16 | FCU / EFIS | VS / FPA Mode | command | `sim/autopilot/alt_vs` | X-Plane: nem ellenőrzött | X-Plane | – | [4009](../FA_A320/Cockpit.obj#L4009) |
| 310 | FCU / EFIS | Select Speed | switch_lr | `sim/autopilot/airspeed_up`<br>`sim/autopilot/airspeed_down` | X-Plane + Lua: kiegészíti (A333.autopilot) | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4671](../FA_A320/Cockpit.obj#L4671) |
| 6 | FCU / EFIS | Select Alt | switch_lr | `sim/autopilot/altitude_up`<br>`sim/autopilot/altitude_down` | X-Plane + Lua: kiegészíti (A333.autopilot) | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [3989](../FA_A320/Cockpit.obj#L3989) |
| 18 | FCU / EFIS | AT Vnav Mode | command | `sim/autopilot/spd_intv` | X-Plane: nem ellenőrzött | X-Plane | Ellenőrizni | [4013](../FA_A320/Cockpit.obj#L4013) |
| 7 | FCU / EFIS | FMS Mode | command | `sim/autopilot/FMS` | X-Plane: nem ellenőrzött | X-Plane | – | [3991](../FA_A320/Cockpit.obj#L3991) |
| 4 | FCU / EFIS | Vertical Speed Hold | command | `sim/autopilot/alt_vs` | X-Plane: nem ellenőrzött | X-Plane | Ellenőrizni | [3985](../FA_A320/Cockpit.obj#L3985) |
| 9 | FCU / EFIS | AT Speed Mode | command | `sim/autopilot/autothrottle_on` | X-Plane: nem ellenőrzött | X-Plane | Ellenőrizni | [3995](../FA_A320/Cockpit.obj#L3995) |
| 13 | FCU / EFIS | Heading Mode | command | `sim/autopilot/heading` | X-Plane: nem ellenőrzött | X-Plane | – | [4003](../FA_A320/Cockpit.obj#L4003) |
| 15 | FCU / EFIS | Heading Mode | command | `sim/autopilot/gpss` | X-Plane: nem ellenőrzött | X-Plane | Ellenőrizni | [4007](../FA_A320/Cockpit.obj#L4007) |
| 42 | FCU / EFIS | Baro Up/Down | knob | `sim/instruments/barometer_up`<br>`sim/instruments/barometer_down` | X-Plane + Lua: felülírja (A333.switches) | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4061](../FA_A320/Cockpit.obj#L4061) |
| 43 | FCU / EFIS | Baro Up/Down | knob | `sim/instruments/barometer_copilot_up`<br>`sim/instruments/barometer_copilot_down` | X-Plane + Lua: felülírja (A333.switches) | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4063](../FA_A320/Cockpit.obj#L4063) |
| 40 | FCU / EFIS | Baro STD | command | `sim/instruments/barometer_std` | X-Plane: nem ellenőrzött | X-Plane | – | [4057](../FA_A320/Cockpit.obj#L4057) |
| 41 | FCU / EFIS | Baro STD | command | `sim/instruments/barometer_copilot_std` | X-Plane: nem ellenőrzött | X-Plane | – | [4059](../FA_A320/Cockpit.obj#L4059) |
| 8 | FCU / EFIS | Level Change | command | `sim/autopilot/level_change` | X-Plane: nem ellenőrzött | X-Plane | – | [3993](../FA_A320/Cockpit.obj#L3993) |
| 276 | LIGHTS / SIGNS |  | command | `sim/annunciator/clear_master_warning` | X-Plane + Lua: kiegészíti (A333.ecam_fws) | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4570](../FA_A320/Cockpit.obj#L4570) |
| 275 | LIGHTS / SIGNS |  | command | `sim/annunciator/clear_master_caution` | X-Plane + Lua: kiegészíti (A333.ecam_fws) | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4568](../FA_A320/Cockpit.obj#L4568) |

### Main panel (19)

| # | Panel | Tooltip | Típus | Parancs / dataref | Forrás | Visszajelzés | Javítás | Sor |
|---|---|---|---|---|---|---|---|---|
| 55 | CLOCK | Chrono Reset | command | `sim/instruments/chrono1_reset` | X-Plane: nem ellenőrzött | X-Plane | – | [4087](../FA_A320/Cockpit.obj#L4087) |
| 56 | CLOCK | Chrono Start/Stop | command | `sim/instruments/chrono1_start_stop` | X-Plane: nem ellenőrzött | X-Plane | – | [4089](../FA_A320/Cockpit.obj#L4089) |
| 52 | CLOCK | Chrono Date Show | command | `sim/instruments/timer_show_date` | X-Plane: nem ellenőrzött | X-Plane | – | [4081](../FA_A320/Cockpit.obj#L4081) |
| 54 | CLOCK | Chrono Start/Stop | command | `laminar/A333/clock/ET_run_stop_reset_dn` | Lua: A333.chronos | igen (A320.acf) | – | [4085](../FA_A320/Cockpit.obj#L4085) |
| 53 | CLOCK | Chrono Start/Stop | command | `laminar/A333/clock/ET_run_stop_reset_up` | Lua: A333.chronos | igen (A320.acf) | – | [4083](../FA_A320/Cockpit.obj#L4083) |
| 90 | FCU / EFIS | Terrain MFD On/Off | command | `sim/instruments/EFIS_copilot_terr` | X-Plane + Lua: felülírja (A333.switches) | nincs: a datarefjeit egy OBJ sem használja | Ellenőrizni; X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4173](../FA_A320/Cockpit.obj#L4173) |
| 87 | FCU / EFIS | Stby Baro Change | knob | `sim/instruments/barometer_stby_up`<br>`sim/instruments/barometer_stby_down` | X-Plane: nem ellenőrzött | X-Plane | – | [4167](../FA_A320/Cockpit.obj#L4167) |
| 86 | FCU / EFIS | Terrain MFD On/Off | command | `sim/instruments/EFIS_terr` | X-Plane + Lua: felülírja (A333.switches) | nincs: a datarefjeit egy OBJ sem használja | Ellenőrizni; X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4165](../FA_A320/Cockpit.obj#L4165) |
| 48 | GEAR / BRAKES | Brake Cooling Fan | command | `laminar/A333/buttons/gear/brake_fan_tog` | Lua: A333.switches | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4073](../FA_A320/Cockpit.obj#L4073) |
| 277 | GEAR / BRAKES | Nosewheel Steering On/Off | switch_ud | `sim/flight_controls/nwheel_steer_on`<br>`sim/flight_controls/nwheel_steer_off` | X-Plane: nem ellenőrzött | X-Plane | Ellenőrizni | [4572](../FA_A320/Cockpit.obj#L4572) |
| 36 | GEAR / BRAKES | AutoBrake Lo | command | `sim/flight_controls/brakes_1_auto` | X-Plane + Lua: felülírja (A333.switches) | igen (A320.acf) | – | [4049](../FA_A320/Cockpit.obj#L4049) |
| 35 | GEAR / BRAKES | AutoBrake Med | command | `sim/flight_controls/brakes_2_auto` | X-Plane + Lua: felülírja (A333.switches) | igen (A320.acf) | – | [4047](../FA_A320/Cockpit.obj#L4047) |
| 34 | GEAR / BRAKES | AutoBrake Max | command | `sim/flight_controls/brakes_rto_auto` | X-Plane + Lua: felülírja (A333.switches) | igen (A320.acf) | – | [4045](../FA_A320/Cockpit.obj#L4045) |
| 281 | LIGHTS / SIGNS | PFD Brightness Down | command | `laminar/A333/buttons/capt_pfd_brightness_dn` | Lua: A333.lighting | igen (objects/FDButtons.obj, objects/FDMain.obj) | – | [4605](../FA_A320/Cockpit.obj#L4605) |
| 282 | LIGHTS / SIGNS | PFD Brightness Up | command | `laminar/A333/buttons/capt_pfd_brightness_up` | Lua: A333.lighting | igen (objects/FDButtons.obj, objects/FDMain.obj) | – | [4607](../FA_A320/Cockpit.obj#L4607) |
| 300 | LIGHTS / SIGNS | Tablet DIM | command | `laminar/A333/buttons/tablet_brightness_dn` | Lua: A333.lighting | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4643](../FA_A320/Cockpit.obj#L4643) |
| 299 | LIGHTS / SIGNS | Tablet BRT | command | `laminar/A333/buttons/tablet_brightness_up` | Lua: A333.lighting | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4641](../FA_A320/Cockpit.obj#L4641) |
| 286 | LIVERY | Next Livery | command | `sim/operation/next_livery` | X-Plane: nem ellenőrzött | X-Plane | – | [4615](../FA_A320/Cockpit.obj#L4615) |
| 285 | LIVERY | Previous Livery | command | `sim/operation/prev_livery` | X-Plane: nem ellenőrzött | X-Plane | – | [4613](../FA_A320/Cockpit.obj#L4613) |

### Pedestal (183)

| # | Panel | Tooltip | Típus | Parancs / dataref | Forrás | Visszajelzés | Javítás | Sor |
|---|---|---|---|---|---|---|---|---|
| 321 | ATC / XPDR | 1 | command | `sim/transponder/transponder_digit_1` | X-Plane + Lua: kiegészíti (A333.transponder) | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4712](../FA_A320/Cockpit.obj#L4712) |
| 322 | ATC / XPDR | 2 | command | `sim/transponder/transponder_digit_2` | X-Plane + Lua: kiegészíti (A333.transponder) | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4714](../FA_A320/Cockpit.obj#L4714) |
| 323 | ATC / XPDR | 3 | command | `sim/transponder/transponder_digit_3` | X-Plane + Lua: kiegészíti (A333.transponder) | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4716](../FA_A320/Cockpit.obj#L4716) |
| 330 | ATC / XPDR | IDENT | command | `sim/transponder/transponder_ident` | X-Plane + Lua: kiegészíti (A333.transponder) | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4730](../FA_A320/Cockpit.obj#L4730) |
| 324 | ATC / XPDR | 4 | command | `sim/transponder/transponder_digit_4` | X-Plane + Lua: kiegészíti (A333.transponder) | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4718](../FA_A320/Cockpit.obj#L4718) |
| 325 | ATC / XPDR | 5 | command | `sim/transponder/transponder_digit_5` | X-Plane + Lua: kiegészíti (A333.transponder) | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4720](../FA_A320/Cockpit.obj#L4720) |
| 326 | ATC / XPDR | 6 | command | `sim/transponder/transponder_digit_6` | X-Plane + Lua: kiegészíti (A333.transponder) | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4722](../FA_A320/Cockpit.obj#L4722) |
| 320 | ATC / XPDR | 0 | command | `sim/transponder/transponder_digit_0` | X-Plane + Lua: kiegészíti (A333.transponder) | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4710](../FA_A320/Cockpit.obj#L4710) |
| 328 | ATC / XPDR | CLR | command | `sim/transponder/transponder_CLR` | X-Plane + Lua: kiegészíti (A333.transponder) | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4726](../FA_A320/Cockpit.obj#L4726) |
| 327 | ATC / XPDR | 7 | command | `sim/transponder/transponder_digit_7` | X-Plane + Lua: kiegészíti (A333.transponder) | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4724](../FA_A320/Cockpit.obj#L4724) |
| 329 | ATC / XPDR | Transponder Mode Up/Down | knob | `sim/transponder/transponder_up`<br>`sim/transponder/transponder_dn` | X-Plane: nem ellenőrzött | X-Plane | – | [4728](../FA_A320/Cockpit.obj#L4728) |
| 57 | DOOR | Cockpit Door | switch_ud | `laminar/A333/switches/cockpit_door_lock_up`<br>`laminar/A333/switches/cockpit_door_lock_dn` | Lua: A333.switches | igen (objects/FDButtons.obj) | – | [4091](../FA_A320/Cockpit.obj#L4091) |
| 84 | ECAM CP | TO Config | command | `laminar/A333/button/ecam/to_config_test` | Lua: A333.switches | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4161](../FA_A320/Cockpit.obj#L4161) |
| 76 | ECAM CP | Emer Cancel | command | `laminar/A333/button/ecam/emer_cancel` | Lua: A333.switches | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4145](../FA_A320/Cockpit.obj#L4145) |
| 77 | ECAM CP | Eng | command | `laminar/A333/button/ecam/eng_mode` | Lua: A333.switches | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4147](../FA_A320/Cockpit.obj#L4147) |
| 70 | ECAM CP | Bleed | command | `laminar/A333/button/ecam/bleed_mode` | Lua: A333.switches | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4133](../FA_A320/Cockpit.obj#L4133) |
| 81 | ECAM CP | Press | command | `laminar/A333/button/ecam/press_mode` | Lua: A333.switches | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4155](../FA_A320/Cockpit.obj#L4155) |
| 75 | ECAM CP | Elec | command | `laminar/A333/button/ecam/elec_mode` | Lua: A333.switches | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4143](../FA_A320/Cockpit.obj#L4143) |
| 80 | ECAM CP | Hyd | command | `laminar/A333/button/ecam/hyd_mode` | Lua: A333.switches | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4153](../FA_A320/Cockpit.obj#L4153) |
| 79 | ECAM CP | Fuel | command | `laminar/A333/button/ecam/fuel_mode` | Lua: A333.switches | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4151](../FA_A320/Cockpit.obj#L4151) |
| 69 | ECAM CP | APU | command | `laminar/A333/button/ecam/apu_mode` | Lua: A333.switches | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4131](../FA_A320/Cockpit.obj#L4131) |
| 73 | ECAM CP | Cond | command | `laminar/A333/button/ecam/cond_mode` | Lua: A333.switches | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4139](../FA_A320/Cockpit.obj#L4139) |
| 74 | ECAM CP | Door | command | `laminar/A333/button/ecam/door_mode` | Lua: A333.switches | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4141](../FA_A320/Cockpit.obj#L4141) |
| 85 | ECAM CP | Wheel | command | `laminar/A333/button/ecam/wheel_mode` | Lua: A333.switches | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4163](../FA_A320/Cockpit.obj#L4163) |
| 78 | ECAM CP | F/Ctl | command | `laminar/A333/button/ecam/f_ctl_mode` | Lua: A333.switches | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4149](../FA_A320/Cockpit.obj#L4149) |
| 68 | ECAM CP | All | command | `laminar/A333/button/ecam/all_mode` | Lua: A333.switches | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4129](../FA_A320/Cockpit.obj#L4129) |
| 71 | ECAM CP | Clr Capt | command | `laminar/A333/button/ecam/clr_capt` | Lua: A333.switches | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4135](../FA_A320/Cockpit.obj#L4135) |
| 83 | ECAM CP | STS | command | `laminar/A333/button/ecam/sts_mode` | Lua: A333.switches | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4159](../FA_A320/Cockpit.obj#L4159) |
| 82 | ECAM CP | RCL | command | `laminar/A333/button/ecam/rcl_mode` | Lua: A333.switches | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4157](../FA_A320/Cockpit.obj#L4157) |
| 72 | ECAM CP | Clr FO | command | `laminar/A333/button/ecam/clr_fo` | Lua: A333.switches | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4137](../FA_A320/Cockpit.obj#L4137) |
| 100 | ENG | Engine 1 Start / Shutdown | knob | `sim/starters/engage_starter_1`<br>`sim/starters/shut_down_1` | X-Plane + Lua: kiegészíti (A333.switches) | igen (objects/FDMain.obj) | – | [4193](../FA_A320/Cockpit.obj#L4193) |
| 103 | ENG | Engine 2 Start / Shutdown | knob | `sim/starters/engage_starter_2`<br>`sim/starters/shut_down_2` | X-Plane + Lua: kiegészíti (A333.switches) | igen (objects/FDMain.obj) | – | [4199](../FA_A320/Cockpit.obj#L4199) |
| 105 | ENG | Engine Mode | knob | `laminar/A333/switch/eng_mode_right`<br>`laminar/A333/switch/eng_mode_left` | Lua: A333.switches | igen (objects/FDButtons.obj) | Ellenőrizni | [4203](../FA_A320/Cockpit.obj#L4203) |
| 309 | GEAR / BRAKES | Speedbrake | knob | `sim/flight_controls/speed_brakes_up_one`<br>`sim/flight_controls/speed_brakes_down_one` | X-Plane: nem ellenőrzött | X-Plane | Ellenőrizni | [4669](../FA_A320/Cockpit.obj#L4669) |
| 114 | LIGHTS / SIGNS | FloodLight Main Panel | drag_axis | `sim/cockpit2/switches/panel_brightness_ratio[1]` | X-Plane dataref | X-Plane | – | [4237](../FA_A320/Cockpit.obj#L4237) |
| 115 | LIGHTS / SIGNS | FloodLight Pedestal | drag_axis | `sim/cockpit2/switches/panel_brightness_ratio[2]` | X-Plane dataref | X-Plane | – | [4239](../FA_A320/Cockpit.obj#L4239) |
| 138 | MCDU 1 | L1 | command | `sim/FMS/ls_1l` | X-Plane: nem ellenőrzött | X-Plane | – | [4293](../FA_A320/Cockpit.obj#L4293) |
| 144 | MCDU 1 | R1 | command | `sim/FMS/ls_1r` | X-Plane: nem ellenőrzött | X-Plane | – | [4305](../FA_A320/Cockpit.obj#L4305) |
| 139 | MCDU 1 | L2 | command | `sim/FMS/ls_2l` | X-Plane: nem ellenőrzött | X-Plane | – | [4295](../FA_A320/Cockpit.obj#L4295) |
| 145 | MCDU 1 | R2 | command | `sim/FMS/ls_2r` | X-Plane: nem ellenőrzött | X-Plane | – | [4307](../FA_A320/Cockpit.obj#L4307) |
| 140 | MCDU 1 | L3 | command | `sim/FMS/ls_3l` | X-Plane: nem ellenőrzött | X-Plane | – | [4297](../FA_A320/Cockpit.obj#L4297) |
| 146 | MCDU 1 | R3 | command | `sim/FMS/ls_3r` | X-Plane: nem ellenőrzött | X-Plane | – | [4309](../FA_A320/Cockpit.obj#L4309) |
| 135 | MCDU 1 | Popup MCDU | command | `sim/FMS/CDU_popup` | X-Plane: nem ellenőrzött | X-Plane | – | [4287](../FA_A320/Cockpit.obj#L4287) |
| 141 | MCDU 1 | L4 | command | `sim/FMS/ls_4l` | X-Plane: nem ellenőrzött | X-Plane | – | [4299](../FA_A320/Cockpit.obj#L4299) |
| 147 | MCDU 1 | R4 | command | `sim/FMS/ls_4r` | X-Plane: nem ellenőrzött | X-Plane | – | [4311](../FA_A320/Cockpit.obj#L4311) |
| 142 | MCDU 1 | L5 | command | `sim/FMS/ls_5l` | X-Plane: nem ellenőrzött | X-Plane | – | [4301](../FA_A320/Cockpit.obj#L4301) |
| 148 | MCDU 1 | R5 | command | `sim/FMS/ls_5r` | X-Plane: nem ellenőrzött | X-Plane | – | [4313](../FA_A320/Cockpit.obj#L4313) |
| 143 | MCDU 1 | L6 | command | `sim/FMS/ls_6l` | X-Plane: nem ellenőrzött | X-Plane | – | [4303](../FA_A320/Cockpit.obj#L4303) |
| 149 | MCDU 1 | R6 | command | `sim/FMS/ls_6r` | X-Plane: nem ellenőrzött | X-Plane | – | [4315](../FA_A320/Cockpit.obj#L4315) |
| 162 | MCDU 1 | DIR | command | `sim/FMS/dir_intc` | X-Plane: nem ellenőrzött | X-Plane | – | [4341](../FA_A320/Cockpit.obj#L4341) |
| 163 | MCDU 1 | PROG | command | `sim/FMS/prog` | X-Plane: nem ellenőrzött | X-Plane | – | [4343](../FA_A320/Cockpit.obj#L4343) |
| 164 | MCDU 1 | PERF | command | `sim/FMS/perf` | X-Plane: nem ellenőrzött | X-Plane | – | [4345](../FA_A320/Cockpit.obj#L4345) |
| 165 | MCDU 1 | INIT | command | `sim/FMS/index` | X-Plane: nem ellenőrzött | X-Plane | – | [4347](../FA_A320/Cockpit.obj#L4347) |
| 166 | MCDU 1 | DATA | command | `sim/FMS/data` | X-Plane: nem ellenőrzött | X-Plane | – | [4349](../FA_A320/Cockpit.obj#L4349) |
| 167 | MCDU 1 | FPLN | command | `sim/FMS/legs` | X-Plane: nem ellenőrzött | X-Plane | – | [4351](../FA_A320/Cockpit.obj#L4351) |
| 168 | MCDU 1 | RAD NAV | command | `sim/FMS/navrad` | X-Plane: nem ellenőrzött | X-Plane | – | [4353](../FA_A320/Cockpit.obj#L4353) |
| 169 | MCDU 1 | FUEL PRED | command | `sim/FMS/fuel_pred` | X-Plane: nem ellenőrzött | X-Plane | – | [4355](../FA_A320/Cockpit.obj#L4355) |
| 170 | MCDU 1 | MCDU Menu | command | `sim/FMS/menu` | X-Plane: nem ellenőrzött | X-Plane | – | [4357](../FA_A320/Cockpit.obj#L4357) |
| 175 | MCDU 1 | AIRPORT | command | `sim/FMS/airport` | X-Plane: nem ellenőrzött | X-Plane | – | [4367](../FA_A320/Cockpit.obj#L4367) |
| 229 | MCDU 1 | A | command | `sim/FMS/key_A` | X-Plane: nem ellenőrzött | X-Plane | – | [4475](../FA_A320/Cockpit.obj#L4475) |
| 227 | MCDU 1 | B | command | `sim/FMS/key_B` | X-Plane: nem ellenőrzött | X-Plane | – | [4471](../FA_A320/Cockpit.obj#L4471) |
| 228 | MCDU 1 | C | command | `sim/FMS/key_C` | X-Plane: nem ellenőrzött | X-Plane | – | [4473](../FA_A320/Cockpit.obj#L4473) |
| 230 | MCDU 1 | D | command | `sim/FMS/key_D` | X-Plane: nem ellenőrzött | X-Plane | – | [4477](../FA_A320/Cockpit.obj#L4477) |
| 231 | MCDU 1 | E | command | `sim/FMS/key_E` | X-Plane: nem ellenőrzött | X-Plane | – | [4479](../FA_A320/Cockpit.obj#L4479) |
| 172 | MCDU 1 | PREV | command | `sim/FMS/prev` | X-Plane: nem ellenőrzött | X-Plane | – | [4361](../FA_A320/Cockpit.obj#L4361) |
| 171 | MCDU 1 | UP | command | `sim/FMS/up` | X-Plane: nem ellenőrzött | X-Plane | – | [4359](../FA_A320/Cockpit.obj#L4359) |
| 224 | MCDU 1 | F | command | `sim/FMS/key_F` | X-Plane: nem ellenőrzött | X-Plane | – | [4465](../FA_A320/Cockpit.obj#L4465) |
| 222 | MCDU 1 | G | command | `sim/FMS/key_G` | X-Plane: nem ellenőrzött | X-Plane | – | [4461](../FA_A320/Cockpit.obj#L4461) |
| 223 | MCDU 1 | H | command | `sim/FMS/key_H` | X-Plane: nem ellenőrzött | X-Plane | – | [4463](../FA_A320/Cockpit.obj#L4463) |
| 225 | MCDU 1 | I | command | `sim/FMS/key_I` | X-Plane: nem ellenőrzött | X-Plane | – | [4467](../FA_A320/Cockpit.obj#L4467) |
| 226 | MCDU 1 | J | command | `sim/FMS/key_J` | X-Plane: nem ellenőrzött | X-Plane | – | [4469](../FA_A320/Cockpit.obj#L4469) |
| 174 | MCDU 1 | NEXT | command | `sim/FMS/next` | X-Plane: nem ellenőrzött | X-Plane | – | [4365](../FA_A320/Cockpit.obj#L4365) |
| 173 | MCDU 1 | DOWN | command | `sim/FMS/down` | X-Plane: nem ellenőrzött | X-Plane | – | [4363](../FA_A320/Cockpit.obj#L4363) |
| 219 | MCDU 1 | K | command | `sim/FMS/key_K` | X-Plane: nem ellenőrzött | X-Plane | – | [4455](../FA_A320/Cockpit.obj#L4455) |
| 217 | MCDU 1 | L | command | `sim/FMS/key_L` | X-Plane: nem ellenőrzött | X-Plane | – | [4451](../FA_A320/Cockpit.obj#L4451) |
| 218 | MCDU 1 | M | command | `sim/FMS/key_M` | X-Plane: nem ellenőrzött | X-Plane | – | [4453](../FA_A320/Cockpit.obj#L4453) |
| 220 | MCDU 1 | N | command | `sim/FMS/key_N` | X-Plane: nem ellenőrzött | X-Plane | – | [4457](../FA_A320/Cockpit.obj#L4457) |
| 221 | MCDU 1 | O | command | `sim/FMS/key_O` | X-Plane: nem ellenőrzött | X-Plane | – | [4459](../FA_A320/Cockpit.obj#L4459) |
| 192 | MCDU 1 | 1 | command | `sim/FMS/key_1` | X-Plane: nem ellenőrzött | X-Plane | – | [4401](../FA_A320/Cockpit.obj#L4401) |
| 195 | MCDU 1 | 2 | command | `sim/FMS/key_2` | X-Plane: nem ellenőrzött | X-Plane | – | [4407](../FA_A320/Cockpit.obj#L4407) |
| 198 | MCDU 1 | 3 | command | `sim/FMS/key_3` | X-Plane: nem ellenőrzött | X-Plane | – | [4413](../FA_A320/Cockpit.obj#L4413) |
| 214 | MCDU 1 | P | command | `sim/FMS/key_P` | X-Plane: nem ellenőrzött | X-Plane | – | [4445](../FA_A320/Cockpit.obj#L4445) |
| 212 | MCDU 1 | Q | command | `sim/FMS/key_Q` | X-Plane: nem ellenőrzött | X-Plane | – | [4441](../FA_A320/Cockpit.obj#L4441) |
| 213 | MCDU 1 | R | command | `sim/FMS/key_R` | X-Plane: nem ellenőrzött | X-Plane | – | [4443](../FA_A320/Cockpit.obj#L4443) |
| 215 | MCDU 1 | S | command | `sim/FMS/key_S` | X-Plane: nem ellenőrzött | X-Plane | – | [4447](../FA_A320/Cockpit.obj#L4447) |
| 216 | MCDU 1 | T | command | `sim/FMS/key_T` | X-Plane: nem ellenőrzött | X-Plane | – | [4449](../FA_A320/Cockpit.obj#L4449) |
| 190 | MCDU 1 | 4 | command | `sim/FMS/key_4` | X-Plane: nem ellenőrzött | X-Plane | – | [4397](../FA_A320/Cockpit.obj#L4397) |
| 193 | MCDU 1 | 5 | command | `sim/FMS/key_5` | X-Plane: nem ellenőrzött | X-Plane | – | [4403](../FA_A320/Cockpit.obj#L4403) |
| 196 | MCDU 1 | 6 | command | `sim/FMS/key_6` | X-Plane: nem ellenőrzött | X-Plane | – | [4409](../FA_A320/Cockpit.obj#L4409) |
| 209 | MCDU 1 | U | command | `sim/FMS/key_U` | X-Plane: nem ellenőrzött | X-Plane | – | [4435](../FA_A320/Cockpit.obj#L4435) |
| 207 | MCDU 1 | V | command | `sim/FMS/key_V` | X-Plane: nem ellenőrzött | X-Plane | – | [4431](../FA_A320/Cockpit.obj#L4431) |
| 208 | MCDU 1 | W | command | `sim/FMS/key_W` | X-Plane: nem ellenőrzött | X-Plane | – | [4433](../FA_A320/Cockpit.obj#L4433) |
| 210 | MCDU 1 | X | command | `sim/FMS/key_X` | X-Plane: nem ellenőrzött | X-Plane | – | [4437](../FA_A320/Cockpit.obj#L4437) |
| 211 | MCDU 1 | Y | command | `sim/FMS/key_Y` | X-Plane: nem ellenőrzött | X-Plane | – | [4439](../FA_A320/Cockpit.obj#L4439) |
| 191 | MCDU 1 | 7 | command | `sim/FMS/key_7` | X-Plane: nem ellenőrzött | X-Plane | – | [4399](../FA_A320/Cockpit.obj#L4399) |
| 194 | MCDU 1 | 8 | command | `sim/FMS/key_8` | X-Plane: nem ellenőrzött | X-Plane | – | [4405](../FA_A320/Cockpit.obj#L4405) |
| 197 | MCDU 1 | 9 | command | `sim/FMS/key_9` | X-Plane: nem ellenőrzött | X-Plane | – | [4411](../FA_A320/Cockpit.obj#L4411) |
| 204 | MCDU 1 | Z | command | `sim/FMS/key_Z` | X-Plane: nem ellenőrzött | X-Plane | – | [4425](../FA_A320/Cockpit.obj#L4425) |
| 202 | MCDU 1 | SLASH | command | `sim/FMS/key_slash` | X-Plane: nem ellenőrzött | X-Plane | – | [4421](../FA_A320/Cockpit.obj#L4421) |
| 203 | MCDU 1 | SPACE | command | `sim/FMS/key_space` | X-Plane: nem ellenőrzött | X-Plane | – | [4423](../FA_A320/Cockpit.obj#L4423) |
| 205 | MCDU 1 | OVERFLY | command | `sim/FMS/key_overfly` | X-Plane: nem ellenőrzött | X-Plane | – | [4427](../FA_A320/Cockpit.obj#L4427) |
| 206 | MCDU 1 | CLR | command | `sim/FMS/key_clear` | X-Plane: nem ellenőrzött | X-Plane | – | [4429](../FA_A320/Cockpit.obj#L4429) |
| 201 | MCDU 1 | Period | command | `sim/FMS/key_period` | X-Plane: nem ellenőrzött | X-Plane | – | [4419](../FA_A320/Cockpit.obj#L4419) |
| 199 | MCDU 1 | 0 | command | `sim/FMS/key_0` | X-Plane: nem ellenőrzött | X-Plane | – | [4415](../FA_A320/Cockpit.obj#L4415) |
| 200 | MCDU 1 | Plus Minus | command | `sim/FMS/key_minus` | X-Plane: nem ellenőrzött | X-Plane | – | [4417](../FA_A320/Cockpit.obj#L4417) |
| 150 | MCDU 2 | L1 | command | `sim/FMS2/ls_1l` | X-Plane: nem ellenőrzött | X-Plane | – | [4317](../FA_A320/Cockpit.obj#L4317) |
| 156 | MCDU 2 | R1 | command | `sim/FMS2/ls_1r` | X-Plane: nem ellenőrzött | X-Plane | – | [4329](../FA_A320/Cockpit.obj#L4329) |
| 151 | MCDU 2 | L2 | command | `sim/FMS2/ls_2l` | X-Plane: nem ellenőrzött | X-Plane | – | [4319](../FA_A320/Cockpit.obj#L4319) |
| 157 | MCDU 2 | R2 | command | `sim/FMS2/ls_2r` | X-Plane: nem ellenőrzött | X-Plane | – | [4331](../FA_A320/Cockpit.obj#L4331) |
| 152 | MCDU 2 | L3 | command | `sim/FMS2/ls_3l` | X-Plane: nem ellenőrzött | X-Plane | – | [4321](../FA_A320/Cockpit.obj#L4321) |
| 158 | MCDU 2 | R3 | command | `sim/FMS2/ls_3r` | X-Plane: nem ellenőrzött | X-Plane | – | [4333](../FA_A320/Cockpit.obj#L4333) |
| 274 | MCDU 2 | Popup MCDU CoPilot | command | `sim/FMS2/CDU_popup` | X-Plane: nem ellenőrzött | X-Plane | – | [4565](../FA_A320/Cockpit.obj#L4565) |
| 153 | MCDU 2 | L4 | command | `sim/FMS2/ls_4l` | X-Plane: nem ellenőrzött | X-Plane | – | [4323](../FA_A320/Cockpit.obj#L4323) |
| 159 | MCDU 2 | R4 | command | `sim/FMS2/ls_4r` | X-Plane: nem ellenőrzött | X-Plane | – | [4335](../FA_A320/Cockpit.obj#L4335) |
| 154 | MCDU 2 | L5 | command | `sim/FMS2/ls_5l` | X-Plane: nem ellenőrzött | X-Plane | – | [4325](../FA_A320/Cockpit.obj#L4325) |
| 160 | MCDU 2 | R5 | command | `sim/FMS2/ls_5r` | X-Plane: nem ellenőrzött | X-Plane | – | [4337](../FA_A320/Cockpit.obj#L4337) |
| 155 | MCDU 2 | L6 | command | `sim/FMS2/ls_6l` | X-Plane: nem ellenőrzött | X-Plane | – | [4327](../FA_A320/Cockpit.obj#L4327) |
| 161 | MCDU 2 | R6 | command | `sim/FMS2/ls_6r` | X-Plane: nem ellenőrzött | X-Plane | – | [4339](../FA_A320/Cockpit.obj#L4339) |
| 176 | MCDU 2 | DIR | command | `sim/FMS2/dir_intc` | X-Plane: nem ellenőrzött | X-Plane | – | [4369](../FA_A320/Cockpit.obj#L4369) |
| 177 | MCDU 2 | PROG | command | `sim/FMS2/prog` | X-Plane: nem ellenőrzött | X-Plane | – | [4371](../FA_A320/Cockpit.obj#L4371) |
| 178 | MCDU 2 | PERF | command | `sim/FMS2/perf` | X-Plane: nem ellenőrzött | X-Plane | – | [4373](../FA_A320/Cockpit.obj#L4373) |
| 179 | MCDU 2 | INIT | command | `sim/FMS2/index` | X-Plane: nem ellenőrzött | X-Plane | – | [4375](../FA_A320/Cockpit.obj#L4375) |
| 180 | MCDU 2 | DATA | command | `sim/FMS2/data` | X-Plane: nem ellenőrzött | X-Plane | – | [4377](../FA_A320/Cockpit.obj#L4377) |
| 181 | MCDU 2 | FPLN | command | `sim/FMS2/legs` | X-Plane: nem ellenőrzött | X-Plane | – | [4379](../FA_A320/Cockpit.obj#L4379) |
| 182 | MCDU 2 | RAD NAV | command | `sim/FMS2/navrad` | X-Plane: nem ellenőrzött | X-Plane | – | [4381](../FA_A320/Cockpit.obj#L4381) |
| 183 | MCDU 2 | FUEL PRED | command | `sim/FMS2/fuel_pred` | X-Plane: nem ellenőrzött | X-Plane | – | [4383](../FA_A320/Cockpit.obj#L4383) |
| 184 | MCDU 2 | MCDU Menu | command | `sim/FMS2/menu` | X-Plane: nem ellenőrzött | X-Plane | – | [4385](../FA_A320/Cockpit.obj#L4385) |
| 189 | MCDU 2 | AIRPORT | command | `sim/FMS2/airport` | X-Plane: nem ellenőrzött | X-Plane | – | [4395](../FA_A320/Cockpit.obj#L4395) |
| 271 | MCDU 2 | A | command | `sim/FMS2/key_A` | X-Plane: nem ellenőrzött | X-Plane | – | [4559](../FA_A320/Cockpit.obj#L4559) |
| 269 | MCDU 2 | B | command | `sim/FMS2/key_B` | X-Plane: nem ellenőrzött | X-Plane | – | [4555](../FA_A320/Cockpit.obj#L4555) |
| 270 | MCDU 2 | C | command | `sim/FMS2/key_C` | X-Plane: nem ellenőrzött | X-Plane | – | [4557](../FA_A320/Cockpit.obj#L4557) |
| 272 | MCDU 2 | D | command | `sim/FMS2/key_D` | X-Plane: nem ellenőrzött | X-Plane | – | [4561](../FA_A320/Cockpit.obj#L4561) |
| 273 | MCDU 2 | E | command | `sim/FMS2/key_E` | X-Plane: nem ellenőrzött | X-Plane | – | [4563](../FA_A320/Cockpit.obj#L4563) |
| 186 | MCDU 2 | PREV | command | `sim/FMS2/prev` | X-Plane: nem ellenőrzött | X-Plane | – | [4389](../FA_A320/Cockpit.obj#L4389) |
| 185 | MCDU 2 | UP | command | `sim/FMS2/up` | X-Plane: nem ellenőrzött | X-Plane | – | [4387](../FA_A320/Cockpit.obj#L4387) |
| 266 | MCDU 2 | F | command | `sim/FMS2/key_F` | X-Plane: nem ellenőrzött | X-Plane | – | [4549](../FA_A320/Cockpit.obj#L4549) |
| 264 | MCDU 2 | G | command | `sim/FMS2/key_G` | X-Plane: nem ellenőrzött | X-Plane | – | [4545](../FA_A320/Cockpit.obj#L4545) |
| 265 | MCDU 2 | H | command | `sim/FMS2/key_H` | X-Plane: nem ellenőrzött | X-Plane | – | [4547](../FA_A320/Cockpit.obj#L4547) |
| 267 | MCDU 2 | I | command | `sim/FMS2/key_I` | X-Plane: nem ellenőrzött | X-Plane | – | [4551](../FA_A320/Cockpit.obj#L4551) |
| 268 | MCDU 2 | J | command | `sim/FMS2/key_J` | X-Plane: nem ellenőrzött | X-Plane | – | [4553](../FA_A320/Cockpit.obj#L4553) |
| 188 | MCDU 2 | NEXT | command | `sim/FMS2/next` | X-Plane: nem ellenőrzött | X-Plane | – | [4393](../FA_A320/Cockpit.obj#L4393) |
| 187 | MCDU 2 | DOWN | command | `sim/FMS2/down` | X-Plane: nem ellenőrzött | X-Plane | – | [4391](../FA_A320/Cockpit.obj#L4391) |
| 261 | MCDU 2 | K | command | `sim/FMS2/key_K` | X-Plane: nem ellenőrzött | X-Plane | – | [4539](../FA_A320/Cockpit.obj#L4539) |
| 259 | MCDU 2 | L | command | `sim/FMS2/key_L` | X-Plane: nem ellenőrzött | X-Plane | – | [4535](../FA_A320/Cockpit.obj#L4535) |
| 260 | MCDU 2 | M | command | `sim/FMS2/key_M` | X-Plane: nem ellenőrzött | X-Plane | – | [4537](../FA_A320/Cockpit.obj#L4537) |
| 262 | MCDU 2 | N | command | `sim/FMS2/key_N` | X-Plane: nem ellenőrzött | X-Plane | – | [4541](../FA_A320/Cockpit.obj#L4541) |
| 263 | MCDU 2 | O | command | `sim/FMS2/key_O` | X-Plane: nem ellenőrzött | X-Plane | – | [4543](../FA_A320/Cockpit.obj#L4543) |
| 234 | MCDU 2 | 1 | command | `sim/FMS2/key_1` | X-Plane: nem ellenőrzött | X-Plane | – | [4485](../FA_A320/Cockpit.obj#L4485) |
| 237 | MCDU 2 | 2 | command | `sim/FMS2/key_2` | X-Plane: nem ellenőrzött | X-Plane | – | [4491](../FA_A320/Cockpit.obj#L4491) |
| 240 | MCDU 2 | 3 | command | `sim/FMS2/key_3` | X-Plane: nem ellenőrzött | X-Plane | – | [4497](../FA_A320/Cockpit.obj#L4497) |
| 256 | MCDU 2 | P | command | `sim/FMS2/key_P` | X-Plane: nem ellenőrzött | X-Plane | – | [4529](../FA_A320/Cockpit.obj#L4529) |
| 254 | MCDU 2 | Q | command | `sim/FMS2/key_Q` | X-Plane: nem ellenőrzött | X-Plane | – | [4525](../FA_A320/Cockpit.obj#L4525) |
| 255 | MCDU 2 | R | command | `sim/FMS2/key_R` | X-Plane: nem ellenőrzött | X-Plane | – | [4527](../FA_A320/Cockpit.obj#L4527) |
| 257 | MCDU 2 | S | command | `sim/FMS2/key_S` | X-Plane: nem ellenőrzött | X-Plane | – | [4531](../FA_A320/Cockpit.obj#L4531) |
| 258 | MCDU 2 | T | command | `sim/FMS2/key_T` | X-Plane: nem ellenőrzött | X-Plane | – | [4533](../FA_A320/Cockpit.obj#L4533) |
| 232 | MCDU 2 | 4 | command | `sim/FMS2/key_4` | X-Plane: nem ellenőrzött | X-Plane | – | [4481](../FA_A320/Cockpit.obj#L4481) |
| 235 | MCDU 2 | 5 | command | `sim/FMS2/key_5` | X-Plane: nem ellenőrzött | X-Plane | – | [4487](../FA_A320/Cockpit.obj#L4487) |
| 238 | MCDU 2 | 6 | command | `sim/FMS2/key_6` | X-Plane: nem ellenőrzött | X-Plane | – | [4493](../FA_A320/Cockpit.obj#L4493) |
| 251 | MCDU 2 | U | command | `sim/FMS2/key_U` | X-Plane: nem ellenőrzött | X-Plane | – | [4519](../FA_A320/Cockpit.obj#L4519) |
| 249 | MCDU 2 | V | command | `sim/FMS2/key_V` | X-Plane: nem ellenőrzött | X-Plane | – | [4515](../FA_A320/Cockpit.obj#L4515) |
| 250 | MCDU 2 | W | command | `sim/FMS2/key_W` | X-Plane: nem ellenőrzött | X-Plane | – | [4517](../FA_A320/Cockpit.obj#L4517) |
| 252 | MCDU 2 | X | command | `sim/FMS2/key_X` | X-Plane: nem ellenőrzött | X-Plane | – | [4521](../FA_A320/Cockpit.obj#L4521) |
| 253 | MCDU 2 | Y | command | `sim/FMS2/key_Y` | X-Plane: nem ellenőrzött | X-Plane | – | [4523](../FA_A320/Cockpit.obj#L4523) |
| 233 | MCDU 2 | 7 | command | `sim/FMS2/key_7` | X-Plane: nem ellenőrzött | X-Plane | – | [4483](../FA_A320/Cockpit.obj#L4483) |
| 236 | MCDU 2 | 8 | command | `sim/FMS2/key_8` | X-Plane: nem ellenőrzött | X-Plane | – | [4489](../FA_A320/Cockpit.obj#L4489) |
| 239 | MCDU 2 | 9 | command | `sim/FMS2/key_9` | X-Plane: nem ellenőrzött | X-Plane | – | [4495](../FA_A320/Cockpit.obj#L4495) |
| 246 | MCDU 2 | Z | command | `sim/FMS2/key_Z` | X-Plane: nem ellenőrzött | X-Plane | – | [4509](../FA_A320/Cockpit.obj#L4509) |
| 244 | MCDU 2 | SLASH | command | `sim/FMS2/key_slash` | X-Plane: nem ellenőrzött | X-Plane | – | [4505](../FA_A320/Cockpit.obj#L4505) |
| 245 | MCDU 2 | SPACE | command | `sim/FMS2/key_space` | X-Plane: nem ellenőrzött | X-Plane | – | [4507](../FA_A320/Cockpit.obj#L4507) |
| 247 | MCDU 2 | OVERFLY | command | `sim/FMS2/key_overfly` | X-Plane: nem ellenőrzött | X-Plane | – | [4511](../FA_A320/Cockpit.obj#L4511) |
| 248 | MCDU 2 | CLR | command | `sim/FMS2/key_clear` | X-Plane: nem ellenőrzött | X-Plane | – | [4513](../FA_A320/Cockpit.obj#L4513) |
| 243 | MCDU 2 | Period | command | `sim/FMS2/key_period` | X-Plane: nem ellenőrzött | X-Plane | – | [4503](../FA_A320/Cockpit.obj#L4503) |
| 241 | MCDU 2 | 0 | command | `sim/FMS2/key_0` | X-Plane: nem ellenőrzött | X-Plane | – | [4499](../FA_A320/Cockpit.obj#L4499) |
| 242 | MCDU 2 | Plus Minus | command | `sim/FMS2/key_minus` | X-Plane: nem ellenőrzött | X-Plane | – | [4501](../FA_A320/Cockpit.obj#L4501) |
| 58 | RMP / RADIO | Standby Flip | command | `sim/radios/com1_standy_flip` | X-Plane: nem ellenőrzött | X-Plane | – | [4093](../FA_A320/Cockpit.obj#L4093) |
| 61 | RMP / RADIO | Stadby Flip | command | `sim/radios/com2_standy_flip` | X-Plane: nem ellenőrzött | X-Plane | – | [4099](../FA_A320/Cockpit.obj#L4099) |
| 59 | RMP / RADIO | Stby Comm Inner Change | knob | `sim/radios/stby_com1_fine_down_833`<br>`sim/radios/stby_com1_fine_up_833` | X-Plane: nem ellenőrzött | X-Plane | – | [4095](../FA_A320/Cockpit.obj#L4095) |
| 62 | RMP / RADIO | Stby Comm Inner Change | knob | `sim/radios/stby_com2_fine_down_833`<br>`sim/radios/stby_com2_fine_up_833` | X-Plane: nem ellenőrzött | X-Plane | – | [4101](../FA_A320/Cockpit.obj#L4101) |
| 60 | RMP / RADIO | Stby Comm Outer change | knob | `sim/radios/stby_com1_coarse_down`<br>`sim/radios/stby_com1_coarse_up` | X-Plane: nem ellenőrzött | X-Plane | – | [4097](../FA_A320/Cockpit.obj#L4097) |
| 63 | RMP / RADIO | Stby Comm Outer Change | knob | `sim/radios/stby_com2_coarse_down`<br>`sim/radios/stby_com2_coarse_up` | X-Plane: nem ellenőrzött | X-Plane | – | [4103](../FA_A320/Cockpit.obj#L4103) |
| 137 | TRIM | Pitch Trim Down | command | `sim/flight_controls/pitch_trim_down` | X-Plane: nem ellenőrzött | X-Plane | – | [4291](../FA_A320/Cockpit.obj#L4291) |
| 136 | TRIM | Pitch Trim UP | command | `sim/flight_controls/pitch_trim_up` | X-Plane: nem ellenőrzött | X-Plane | – | [4289](../FA_A320/Cockpit.obj#L4289) |
| 306 | TRIM | Rudder Trim | knob | `sim/flight_controls/rudder_trim_right`<br>`sim/flight_controls/rudder_trim_left` | X-Plane + Lua: kiegészíti (A333.switches) | ? (handler nem állít ismert datarefet) | – | [4663](../FA_A320/Cockpit.obj#L4663) |

### Other (3)

| # | Panel | Tooltip | Típus | Parancs / dataref | Forrás | Visszajelzés | Javítás | Sor |
|---|---|---|---|---|---|---|---|---|
| 111 | FLAPS / SPEEDBRAKE | Flaps Up/Down Notch | knob | `sim/flight_controls/flaps_down`<br>`sim/flight_controls/flaps_up` | X-Plane: nem ellenőrzött | X-Plane | – | [4230](../FA_A320/Cockpit.obj#L4230) |
| 67 | GEAR / BRAKES | Parking Brake On/Off | switch_lr2 | `sim/flight_controls/brakes_toggle_max` | X-Plane + Lua: kiegészíti (A333.switches) | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4117](../FA_A320/Cockpit.obj#L4117) |
| 126 | LIGHTS / SIGNS | Gear Up/Down | switch_ud2 | `sim/flight_controls/landing_gear_toggle` | X-Plane + Lua: felülírja (A333.switches) | nincs: a datarefjeit egy OBJ sem használja | X-Plane-ben ellenőrizni (animáció/fény hiányozhat) | [4268](../FA_A320/Cockpit.obj#L4268) |

## Lua parancsok gomb nélkül (215)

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

### FCU / EFIS (24)

| Parancs | Leírás | Modul | Állapot |
|---|---|---|---|
| `laminar/A333/autopilot/a_thr_off_eng1` | A/THR OFF Throttle 1 | A333.autopilot | nincs hozzá modell-elem |
| `laminar/A333/autopilot/a_thr_off_eng2` | A/THR OFF Throttle 2 | A333.autopilot | nincs hozzá modell-elem |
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

### FIRE (5)

| Parancs | Leírás | Modul | Állapot |
|---|---|---|---|
| `laminar/A333/ai/fire_quick_start` | AI Fire | A333.fire | belső (AI / quick start), nem gomb |
| `laminar/A333/fire/buttons/cargo_fire_test_push` | CARGO Fire Test | A333.fire | nincs hozzá modell-elem |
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
