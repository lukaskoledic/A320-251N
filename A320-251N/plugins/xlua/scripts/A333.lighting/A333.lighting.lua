--[[
*****************************************************************************************
* Program Script Name	:	A333.lighting
* Author Name			:	Alex Unruh
*
*   Revisions:
*   -- DATE --	--- REV NO ---		--- DESCRIPTION ---
*   2021-03-18	0.01a				Start of Dev
*
*
*
*
*****************************************************************************************
*        COPYRIGHT © 2021 Alex Unruh / LAMINAR RESEARCH - ALL RIGHTS RESERVED	        *
*****************************************************************************************
--]]


--*************************************************************************************--
--** 					              XLUA GLOBALS              				     **--
--*************************************************************************************--

--[[

SIM_PERIOD - this contains the duration of the current frame in seconds (so it is alway a
fraction).  Use this to normalize rates,  e.g. to add 3 units of fuel per second in a
per-frame callback you’d do fuel = fuel + 3 * SIM_PERIOD.

IN_REPLAY - evaluates to 0 if replay is off, 1 if replay mode is on

--]]


--*************************************************************************************--
--** 					               CONSTANTS                    				 **--
--*************************************************************************************--



--*************************************************************************************--
--** 					            GLOBAL VARIABLES                				 **--
--*************************************************************************************--



--*************************************************************************************--
--** 					            LOCAL VARIABLES                 				 **--
--*************************************************************************************--

local integ_listen				= 0
local integ_glare_listen		= 0
local pedestal_flood_listen		= 0

--*************************************************************************************--
--** 				                X-PLANE DATAREFS            			    	 **--
--*************************************************************************************--

simDR_flight_time				= find_dataref("sim/time/total_running_time_sec")

simDR_beacon_strobe_ovrd		= find_dataref("sim/flightmodel2/lights/override_beacons_and_strobes")
simDR_strobe1					= find_dataref("sim/flightmodel2/lights/strobe_brightness_ratio[0]")
simDR_strobe2					= find_dataref("sim/flightmodel2/lights/strobe_brightness_ratio[1]")
simDR_beacon					= find_dataref("sim/flightmodel2/lights/beacon_brightness_ratio[0]")

simDR_beacon_on					= find_dataref("sim/cockpit2/switches/beacon_on")
simDR_strobe_on					= find_dataref("sim/cockpit2/switches/strobe_lights_on")
simDR_nav_lights_on				= find_dataref("sim/cockpit2/switches/navigation_lights_on")
simDR_logo_lights				= find_dataref("sim/cockpit2/switches/generic_lights_switch[2]")

simDR_bus1_volts				= find_dataref("sim/cockpit2/electrical/bus_volts[0]")
simDR_bus2_volts				= find_dataref("sim/cockpit2/electrical/bus_volts[1]")

simDR_gear_on_ground			= find_dataref("sim/flightmodel2/gear/on_ground[1]")

simDR_flap_deploy_ratio			= find_dataref("sim/cockpit2/controls/flap_system_deploy_ratio")



simDR_dome_left					= find_dataref("sim/cockpit2/switches/generic_lights_switch[4]")
simDR_dome_right				= find_dataref("sim/cockpit2/switches/generic_lights_switch[5]")
simDR_instrument_flood			= find_dataref("sim/cockpit2/switches/generic_lights_switch[14]")

simDR_transponder_fail_spill	= find_dataref("sim/cockpit2/switches/generic_lights_switch[19]")
simDR_generic_spill				= find_dataref("sim/cockpit2/switches/generic_lights_switch[20]")
simDR_door_open_spill			= find_dataref("sim/cockpit2/switches/generic_lights_switch[21]")
simDR_door_closed_spill			= find_dataref("sim/cockpit2/switches/generic_lights_switch[22]")

simDR_generator_amps1			= find_dataref("sim/cockpit2/electrical/generator_amps[0]")
simDR_generator_amps2			= find_dataref("sim/cockpit2/electrical/generator_amps[1]")
simDR_apu_gen_amps				= find_dataref("sim/cockpit2/electrical/APU_generator_amps")
simDR_battery1_on				= find_dataref("sim/cockpit2/electrical/battery_on[0]")
simDR_battery2_on				= find_dataref("sim/cockpit2/electrical/battery_on[1]")
simDR_external_pwr_on			= find_dataref("sim/cockpit2/annunciators/external_power_on")

simDR_avitab_brightness			= find_dataref("avitab/brightness")	-- AviTab plugin, 0..1
simDR_avitab_powered			= find_dataref("avitab/panel_powered")
simDR_FMS1_brightness			= find_dataref("sim/cockpit2/switches/instrument_brightness_ratio[6]")
simDR_FMS2_brightness			= find_dataref("sim/cockpit2/switches/instrument_brightness_ratio[7]")
simDR_standby_brightness		= find_dataref("sim/cockpit2/switches/instrument_brightness_ratio[9]")
simDR_ewd_brightness			= find_dataref("sim/cockpit2/switches/instrument_brightness_ratio[2]")	-- EWD pictures
simDR_sd_brightness				= find_dataref("sim/cockpit2/switches/instrument_brightness_ratio[3]")	-- SD pictures
simDR_capt_nd_brightness		= find_dataref("sim/cockpit2/switches/instrument_brightness_ratio[1]")
simDR_fo_nd_brightness			= find_dataref("sim/cockpit2/switches/instrument_brightness_ratio[4]")
A333DR_switching_ecam_nd_lt		= find_dataref("laminar/A333/switching/ecam_nd")
-- ECAM display units: UPPER / LOWER DISPLAY knobs (0 OFF .. 1 BRT) and what the DUs show (cockpit_3d/a320_cockpit.obj covers
-- a DU that is OFF and puts the EWD on the lower DU)
function A320_ecam_knob_written() end		-- writable: the knobs' drag / wheel areas write them
A320DR_ecam_upper_knob			= create_dataref("laminar/A333/ecam/upper_display_knob", "number", A320_ecam_knob_written)
A320DR_ecam_lower_knob			= create_dataref("laminar/A333/ecam/lower_display_knob", "number", A320_ecam_knob_written)
A320DR_ecam_upper_du_off		= create_dataref("laminar/A333/ecam/upper_du_off", "number")
A320DR_ecam_lower_du_off		= create_dataref("laminar/A333/ecam/lower_du_off", "number")
A320DR_ecam_ewd_on_lower		= create_dataref("laminar/A333/ecam/ewd_on_lower", "number")
A320DR_ecam_upper_knob = 1
A320DR_ecam_lower_knob = 1

simDR_integ_brightness			= find_dataref("sim/cockpit2/switches/instrument_brightness_ratio[13]")
simDR_integ_glare_brightness	= find_dataref("sim/cockpit2/switches/instrument_brightness_ratio[14]")
simDR_pedestal_flood			= find_dataref("sim/cockpit2/switches/generic_lights_switch[15]")


-- ECAM control panel UPPER / LOWER DISPLAY knobs: OFF fully anticlockwise, 0.05 per wheel step / click
function A333_ecam_upper_brt_upCMDhandler(phase, duration)
	if phase == 0 then A320DR_ecam_upper_knob = math.min(1, A320DR_ecam_upper_knob + 0.05) end
end
function A333_ecam_upper_brt_dnCMDhandler(phase, duration)
	if phase == 0 then A320DR_ecam_upper_knob = math.max(0, A320DR_ecam_upper_knob - 0.05) end
end
function A333_ecam_lower_brt_upCMDhandler(phase, duration)
	if phase == 0 then A320DR_ecam_lower_knob = math.min(1, A320DR_ecam_lower_knob + 0.05) end
end
function A333_ecam_lower_brt_dnCMDhandler(phase, duration)
	if phase == 0 then A320DR_ecam_lower_knob = math.max(0, A320DR_ecam_lower_knob - 0.05) end
end
A333CMD_ecam_upper_brt_up = create_command("laminar/A333/knobs/ecam_upper_brt_up", "ECAM UPPER DISPLAY brighter", A333_ecam_upper_brt_upCMDhandler)
A333CMD_ecam_upper_brt_dn = create_command("laminar/A333/knobs/ecam_upper_brt_dn", "ECAM UPPER DISPLAY dimmer", A333_ecam_upper_brt_dnCMDhandler)
A333CMD_ecam_lower_brt_up = create_command("laminar/A333/knobs/ecam_lower_brt_up", "ECAM LOWER DISPLAY brighter", A333_ecam_lower_brt_upCMDhandler)
A333CMD_ecam_lower_brt_dn = create_command("laminar/A333/knobs/ecam_lower_brt_dn", "ECAM LOWER DISPLAY dimmer", A333_ecam_lower_brt_dnCMDhandler)

--*************************************************************************************--
--** 				              FIND CUSTOM DATAREFS             			    	 **--
--*************************************************************************************--

A333DR_trans_fail_annun			= find_dataref("laminar/A333/annun/transponder_fail")
A333DR_unspecified_annun		= find_dataref("laminar/A333/annun/inactive_unspecified2")
A333DR_door_status_annun		= find_dataref("laminar/A333/status/cockpit_door_manip_hide")

--*************************************************************************************--
--** 				        CREATE READ-ONLY CUSTOM DATAREFS               	         **--
--*************************************************************************************--

A333_wing_strobe_brightness		= create_dataref("laminar/A333/lights/wing_strobes_brightness", "number")
A333_strobe_switch_pos			= create_dataref("laminar/a333/switches/strobe_pos", "number")
A333_nav_light_switch_pos		= create_dataref("laminar/a333/switches/nav_pos", "number")	-- A320: 1 = "2" (up), 0 OFF, -1 = "1" (down)
-- A320 EXT LT: LAND L / R 2 ON / 1 OFF / 0 RETRACT, NOSE 2 T.O / 1 TAXI / 0 OFF, WING and RWY TURN OFF 1 / 0
A320_land_L_pos					= create_dataref("laminar/A333/switches/land_L_pos", "number")
A320_land_R_pos					= create_dataref("laminar/A333/switches/land_R_pos", "number")
A320_nose_lt_pos				= create_dataref("laminar/A333/switches/nose_lt_pos", "number")
A320_wing_lt_pos				= create_dataref("laminar/A333/switches/wing_lt_pos", "number")
A320_rwy_turnoff_pos			= create_dataref("laminar/A333/switches/rwy_turnoff_pos", "number")
A320_land_L_ext					= create_dataref("laminar/A333/lights/land_L_extended", "number")	-- 0 retracted .. 1 extended
A320_land_R_ext					= create_dataref("laminar/A333/lights/land_R_extended", "number")
simDR_ext_landing				= find_dataref("sim/cockpit2/switches/landing_lights_switch")
simDR_ext_taxi					= find_dataref("sim/cockpit2/switches/taxi_light_on")
simDR_ext_generic				= find_dataref("sim/cockpit2/switches/generic_lights_switch")
simDR_ext_nose_gear				= find_dataref("sim/flightmodel2/gear/deploy_ratio[0]")

A333_dome_light_1_pos			= create_dataref("laminar/a333/switches/dome_1_pos", "number")
A333_dome_light_2_pos			= create_dataref("laminar/a333/switches/dome_2_pos", "number")
A333_dome_brightness_pos		= create_dataref("laminar/a333/switches/dome_brightness", "number")

A333_ann_light_switch_pos		= create_dataref("laminar/a333/switches/ann_light_pos", "number")
function A320_intlt_written() end	-- writable: the knob's drag / wheel area writes it
A320_ovhd_integ_knob			= create_dataref("laminar/A333/lights/ovhd_integ_knob", "number", A320_intlt_written)
A320_ovhd_integ_level			= create_dataref("laminar/A333/lights/ovhd_integ_level", "number")
A320_ice_ind_compass			= create_dataref("laminar/A333/switches/ice_ind_compass", "number", A320_intlt_written)
A320_stby_compass_on			= create_dataref("laminar/A333/lights/stby_compass_on", "number")
-- STBY COMPASS: stowed in the overhead, pulled down by its handle: the whole unit with its cover comes
-- 5 cm down and 2 cm forward at the same time (FDOther / Cockpit), and is pushed back up
A320_compass_target				= create_dataref("laminar/A333/misc/stby_compass_target", "number")
A320_compass_deploy				= create_dataref("laminar/A333/misc/stby_compass_deploy", "number")
A320_ovhd_integ_knob = 0.7
-- pedestal lighting panels: FLOOD LT MAIN PNL and INTEG LT MAIN PNL & PED (captain's side), FLOOD LT PED (F/O's side)
A320_flood_main_knob			= create_dataref("laminar/A333/lights/flood_main_knob", "number", A320_intlt_written)
A320_integ_main_knob			= create_dataref("laminar/A333/lights/integ_main_knob", "number", A320_intlt_written)
A320_flood_ped_knob				= create_dataref("laminar/A333/lights/flood_ped_knob", "number", A320_intlt_written)
A320_main_integ_level			= create_dataref("laminar/A333/lights/main_integ_level", "number")
A320_integ_main_knob = 0.7
simDR_flood_main				= find_dataref("sim/cockpit2/switches/panel_brightness_ratio[1]")	-- the main panel flood spills (FDOther)
simDR_flood_ped					= find_dataref("sim/cockpit2/switches/panel_brightness_ratio[2]")	-- the pedestal flood spill (FDOther)
A320DR_intlt_ac1				= find_dataref("laminar/A333/ecam/elec320/ac1")
simDR_dome_spill				= find_dataref("sim/cockpit2/switches/panel_brightness_ratio[3]")
simDR_stby_compass_light		= find_dataref("sim/cockpit2/switches/generic_lights_switch[23]")
A320DR_intlt_ac2				= find_dataref("laminar/A333/ecam/elec320/ac2")
A320DR_intlt_ac_ess				= find_dataref("laminar/A333/ecam/elec320/ac_ess")
A320DR_intlt_dc1				= find_dataref("laminar/A333/ecam/elec320/dc1")
A320DR_intlt_dc_ess				= find_dataref("laminar/A333/ecam/elec320/dc_ess")
A333_emer_exit_lt_switch_pos	= create_dataref("laminar/a333/switches/emer_exit_lt_pos", "number")

--*************************************************************************************--
--** 				       READ-WRITE CUSTOM DATAREF HANDLERS     	        	     **--
--*************************************************************************************--

function A333_flood_light_brightness_DRhandler() end

function A333_ped_flood_light_brightness_DRhandler()

	simDR_pedestal_flood = A333_ped_flood_light_brightness ^ 3
	pedestal_flood_listen = simDR_pedestal_flood

end

function A333_integ_light_brightness_DRhandler()

	simDR_integ_brightness = A333_integ_light_brightness ^ 3
	integ_listen = simDR_integ_brightness

end

function A333_integ_glare_brightness_DRhandler()

	simDR_integ_glare_brightness = A333_integ_glare_brightness ^ 3
	pedestal_flood_listen = simDR_integ_glare_brightness

end

--*************************************************************************************--
--** 				       CREATE READ-WRITE CUSTOM DATAREFS                         **--
--*************************************************************************************--

A333_flood_light_brightness		= create_dataref("laminar/a333/rheostats/flood_brightness", "number", A333_flood_light_brightness_DRhandler)
A333_ped_flood_light_brightness	= create_dataref("laminar/a333/rheostats/ped_flood_brightness", "number", A333_ped_flood_light_brightness_DRhandler)
A333_integ_light_brightness		= create_dataref("laminar/a333/rheostats/integ_light_brightness", "number", A333_integ_light_brightness_DRhandler)
A333_integ_glare_brightness		= create_dataref("laminar/a333/rheostats/integ_glare_brightness", "number", A333_integ_glare_brightness_DRhandler)

--*************************************************************************************--
--** 				             X-PLANE COMMAND HANDLERS               	    	 **--
--*************************************************************************************--


--*************************************************************************************--
--** 				                 X-PLANE COMMANDS                   	    	 **--
--*************************************************************************************--


--*************************************************************************************--
--** 				              CUSTOM COMMAND HANDLERS            			     **--
--*************************************************************************************--

-- STROBE LIGHTS - off, auto, on ... 0,1,2

function A333_strobe_switch_up_CMDhandler(phase, duration)
	if phase == 0 then
		if A333_strobe_switch_pos == 0 then
			A333_strobe_switch_pos = 1
		elseif A333_strobe_switch_pos == 1 then
			A333_strobe_switch_pos = 2
		end
	end
end

function A333_strobe_switch_dn_CMDhandler(phase, duration)
	if phase == 0 then
		if A333_strobe_switch_pos == 2 then
			A333_strobe_switch_pos = 1
		elseif A333_strobe_switch_pos == 1 then
			A333_strobe_switch_pos = 0
		end
	end
end

-- NAV & LOGO: 2 (up) / OFF / 1 (down)
function A333_nav_light_switch_up_CMDhandler(phase, duration)
	if phase == 0 then A333_nav_light_switch_pos = math.min(1, A333_nav_light_switch_pos + 1) end
end

function A333_nav_light_switch_dn_CMDhandler(phase, duration)
	if phase == 0 then A333_nav_light_switch_pos = math.max(-1, A333_nav_light_switch_pos - 1) end
end

-- the A320 EXT LT toggles: up / down one position
function A320_land_L_up(phase) if phase == 0 then A320_land_L_pos = math.min(2, A320_land_L_pos + 1) end end
function A320_land_L_dn(phase) if phase == 0 then A320_land_L_pos = math.max(0, A320_land_L_pos - 1) end end
function A320_land_R_up(phase) if phase == 0 then A320_land_R_pos = math.min(2, A320_land_R_pos + 1) end end
function A320_land_R_dn(phase) if phase == 0 then A320_land_R_pos = math.max(0, A320_land_R_pos - 1) end end
function A320_nose_lt_up(phase) if phase == 0 then A320_nose_lt_pos = math.min(2, A320_nose_lt_pos + 1) end end
function A320_nose_lt_dn(phase) if phase == 0 then A320_nose_lt_pos = math.max(0, A320_nose_lt_pos - 1) end end
function A320_wing_lt_up(phase) if phase == 0 then A320_wing_lt_pos = 1 end end
function A320_wing_lt_dn(phase) if phase == 0 then A320_wing_lt_pos = 0 end end
function A320_rwy_turnoff_up(phase) if phase == 0 then A320_rwy_turnoff_pos = 1 end end
function A320_rwy_turnoff_dn(phase) if phase == 0 then A320_rwy_turnoff_pos = 0 end end

function A333_dome_1_switch_up_CMDhandler(phase, duration)
	if phase == 0 then
		if A333_dome_light_1_pos == 0 then
			A333_dome_light_1_pos = 1
		end
	end
end

function A333_dome_1_switch_dn_CMDhandler(phase, duration)
	if phase == 0 then
		if A333_dome_light_1_pos == 1 then
			A333_dome_light_1_pos = 0
		end
	end
end

function A333_dome_2_switch_up_CMDhandler(phase, duration)
	if phase == 0 then
		if A333_dome_light_2_pos == 0 then
			A333_dome_light_2_pos = 1
		end
	end
end

function A333_dome_2_switch_dn_CMDhandler(phase, duration)
	if phase == 0 then
		if A333_dome_light_2_pos == 1 then
			A333_dome_light_2_pos = 0
		end
	end
end

function A333_dome_bright_up_CMDhandler(phase, duration)
	if phase == 0 then
		if A333_dome_brightness_pos == 0 then
			A333_dome_brightness_pos = 1
		elseif A333_dome_brightness_pos == 1 then
			A333_dome_brightness_pos = 2
		end
	end
end

function A333_dome_bright_dn_CMDhandler(phase, duration)
	if phase == 0 then
		if A333_dome_brightness_pos == 2 then
			A333_dome_brightness_pos = 1
		elseif A333_dome_brightness_pos == 1 then
			A333_dome_brightness_pos = 0
		end
	end
end

function A333_ann_lt_up_CMDhandler(phase, duration)
	if phase == 0 then
		if A333_ann_light_switch_pos == 0 then
			A333_ann_light_switch_pos = 1
		elseif A333_ann_light_switch_pos == 1 then
			A333_ann_light_switch_pos = 2
		end
	end
end

function A333_ann_lt_dn_CMDhandler(phase, duration)
	if phase == 0 then
		if A333_ann_light_switch_pos == 2 then
			A333_ann_light_switch_pos = 1
		elseif A333_ann_light_switch_pos == 1 then
			A333_ann_light_switch_pos = 0
		end
	end
end

function A320_stby_compass_toggle_CMDhandler(phase, duration)
	if phase == 0 then A320_compass_target = 1 - A320_compass_target end
end

function A320_ice_ind_up_CMDhandler(phase, duration)
	if phase == 0 then A320_ice_ind_compass = 1 end
end

function A320_ice_ind_dn_CMDhandler(phase, duration)
	if phase == 0 then A320_ice_ind_compass = 0 end
end

function A333_emer_exit_lt_up_CMDhandler(phase, duration)
	if phase == 0 then
		if A333_emer_exit_lt_switch_pos == 0 then
			A333_emer_exit_lt_switch_pos = 1
		elseif A333_emer_exit_lt_switch_pos == 1 then
			A333_emer_exit_lt_switch_pos = 2
		end
	end
end

function A333_emer_exit_lt_dn_CMDhandler(phase, duration)
	if phase == 0 then
		if A333_emer_exit_lt_switch_pos == 2 then
			A333_emer_exit_lt_switch_pos = 1
		elseif A333_emer_exit_lt_switch_pos == 1 then
			A333_emer_exit_lt_switch_pos = 0
		end
	end
end

--


-- (the captain's PFD brightness commands: A333.ilcp320, on his PFD knob)

-- Tablet BRT / DIM buttons (AviTab has no brightness commands, only the dataref).
-- Not below 0.1, so the screen never goes fully dark.
function A333_tablet_brightness_up_CMDhandler(phase, duration)
	if phase == 0 then
		simDR_avitab_brightness = math.min(1, simDR_avitab_brightness + 0.1)
	end
end

function A333_tablet_brightness_dn_CMDhandler(phase, duration)
	if phase == 0 then
		simDR_avitab_brightness = math.max(0.1, simDR_avitab_brightness - 0.1)
	end
end


--



--

-- MCDU BRT / DIM keys: one step per press, held down they keep going (A320); the key
-- positions animate the keys (objects/FDMain.obj)
A333DR_fms1_brt_pos = create_dataref("laminar/A333/buttons/fms1_brt_pos", "number")
A333DR_fms1_dim_pos = create_dataref("laminar/A333/buttons/fms1_dim_pos", "number")
A333DR_fms2_brt_pos = create_dataref("laminar/A333/buttons/fms2_brt_pos", "number")
A333DR_fms2_dim_pos = create_dataref("laminar/A333/buttons/fms2_dim_pos", "number")

local MCDU_BRT_MIN = 0.05

function A333_mcdu_brightness_change(side, dir, phase, duration)
	local amount = 0
	if phase == 0 then
		amount = 0.1
	elseif phase == 1 and duration > 0.4 then
		amount = 0.5 * SIM_PERIOD
	end
	if side == 1 then
		simDR_FMS1_brightness = math.max(MCDU_BRT_MIN, math.min(1, simDR_FMS1_brightness + dir * amount))
	else
		simDR_FMS2_brightness = math.max(MCDU_BRT_MIN, math.min(1, simDR_FMS2_brightness + dir * amount))
	end
	return phase == 2 and 0 or 1
end

function A333_fms1_brightness_up_CMDhandler(phase, duration)
	A333DR_fms1_brt_pos = A333_mcdu_brightness_change(1, 1, phase, duration)
end

function A333_fms1_brightness_dn_CMDhandler(phase, duration)
	A333DR_fms1_dim_pos = A333_mcdu_brightness_change(1, -1, phase, duration)
end

function A333_fms2_brightness_up_CMDhandler(phase, duration)
	A333DR_fms2_brt_pos = A333_mcdu_brightness_change(2, 1, phase, duration)
end

function A333_fms2_brightness_dn_CMDhandler(phase, duration)
	A333DR_fms2_dim_pos = A333_mcdu_brightness_change(2, -1, phase, duration)
end

-- MCDU keys: X-Plane's FMS commands are wrapped so that a press moves the key in
-- (laminar/A333/buttons/mcdu1|2/<key>, objects/FDMain.obj); only keys with a function
local MCDU_KEYS = {"airport", "data", "dir_intc", "down", "fuel_pred", "index", "key_0",
	"key_1", "key_2", "key_3", "key_4", "key_5", "key_6", "key_7", "key_8", "key_9", "key_A",
	"key_B", "key_C", "key_D", "key_E", "key_F", "key_G", "key_H", "key_I", "key_J", "key_K",
	"key_L", "key_M", "key_N", "key_O", "key_P", "key_Q", "key_R", "key_S", "key_T", "key_U",
	"key_V", "key_W", "key_X", "key_Y", "key_Z", "key_clear", "key_minus", "key_overfly",
	"key_period", "key_slash", "key_space", "legs", "ls_1l", "ls_1r", "ls_2l", "ls_2r", "ls_3l",
	"ls_3r", "ls_4l", "ls_4r", "ls_5l", "ls_5r", "ls_6l", "ls_6r", "menu", "navrad", "next",
	"perf", "prev", "prog", "up", "sec_fpln", "atc_comm", "fpln"}
-- The F-PLN key sends sim/FMS/fpln (X-Plane's Airbus MCDU opens no page on sim/FMS/legs, the Boeing LEGS key);
-- both move the key, on its old dataref name (laminar/A333/buttons/mcduN/legs).
local MCDU_KEY_DR = {fpln = "legs"}
A333_mcdu_key_pos = {}
local mcdu_key_wraps = {}
local mcdu_key_made = {}

local function mcdu_key_noop() end

for side = 1, 2 do
	local prefix = side == 1 and "sim/FMS/" or "sim/FMS2/"
	for _, key in ipairs(MCDU_KEYS) do
		local drkey = MCDU_KEY_DR[key] or key
		local id = side .. drkey
		if not mcdu_key_made[id] then		-- not A333_mcdu_key_pos[id]: reading a missing key there overflows XLua's stack
			mcdu_key_made[id] = true
			A333_mcdu_key_pos[id] = create_dataref("laminar/A333/buttons/mcdu" .. side .. "/" .. drkey, "number")
		end
		mcdu_key_wraps[#mcdu_key_wraps + 1] = wrap_command(prefix .. key, function(phase)
			if phase == 0 then
				A333_mcdu_key_pos[id] = 1
			elseif phase == 2 then
				A333_mcdu_key_pos[id] = 0
			end
		end, mcdu_key_noop)
	end
end

-- MCDU annunciators (objects/McduAnn.obj): FM1, IND, RDY, FM2 above the screen, FAIL and FM in the left strip,
-- MCDU MENU in the right strip; dark unless lit, as on the A320 (the old FM1 / IND / RDY / FM2 were coloured all the
-- time). laminar/A333/mcdu/<light><n>, 1 lit. With the MCDU powered (X-Plane's GPS 1 / 2 power, buses 4 / 2 as in
-- the acf):
--   RDY (green) for 4 s after the power-up test (1 s after the MCDU gets power);
--   FAIL (amber) with X-Plane's GPS 1 / 2 failure (the MCDU's own failure);
--   FM1 / FM2 / IND / FM / MCDU MENU: no FMGC failures, independent mode or peripherals here, so only in the test;
--   ANN LT TEST: all of them, also the spare light (a dash) between RDY and FM2.
simDR_mcdu_bus = {find_dataref("sim/cockpit2/electrical/bus_volts[3]"), find_dataref("sim/cockpit2/electrical/bus_volts[1]")}
simDR_mcdu_power1 = find_dataref("sim/cockpit2/radios/actuators/gps_power")
simDR_mcdu_power2 = find_dataref("sim/cockpit2/radios/actuators/gps2_power")
simDR_mcdu_fail1 = find_dataref("sim/operation/failures/rel_gps")
simDR_mcdu_fail2 = find_dataref("sim/operation/failures/rel_gps2")
A320DR_mcdu_ann = {}
local MCDU_ANN = {"fm1", "ind", "rdy", "dash", "fm2", "fail", "fm", "menu"}		-- dash: the spare light between RDY and FM2
for n = 1, 2 do
	for _, a in ipairs(MCDU_ANN) do
		A320DR_mcdu_ann[a .. n] = create_dataref("laminar/A333/mcdu/" .. a .. n, "number")
	end
end
local mcdu_on_time = {-1, -1}

function A320_mcdu_annunciators()
	local test = A333_ann_light_switch_pos == 2
	for n = 1, 2 do
		local bus = n == 1 and simDR_mcdu_bus[1] or simDR_mcdu_bus[2]
		local sw = n == 1 and simDR_mcdu_power1 or simDR_mcdu_power2
		local powered = bus > 20 and sw == 1
		if powered then
			if mcdu_on_time[n] < 0 then mcdu_on_time[n] = 0 end
			mcdu_on_time[n] = mcdu_on_time[n] + SIM_PERIOD
		else
			mcdu_on_time[n] = -1
		end
		local failed = (n == 1 and simDR_mcdu_fail1 or simDR_mcdu_fail2) == 6
		local rdy = mcdu_on_time[n] >= 1 and mcdu_on_time[n] < 5
		for _, a in ipairs(MCDU_ANN) do
			local lit = test
			if a == "rdy" then lit = lit or (rdy and not failed) end
			if a == "fail" then lit = lit or failed end
			A320DR_mcdu_ann[a .. n] = (powered and lit) and 1 or 0
		end
	end
end

-- Tablet buttons, one set per tablet so each one moves (objects/FDOther.obj). There is only
-- one AviTab: power and brightness are shared by both tablets. USB 1 plugs that tablet's charger in / out (the
-- tablet battery, below); the lower key (usb2, labelled IRS) runs the IRS fast alignment (laminar/A333/adirs/
-- fast_align, A333.adirs). The GPU key above it (not on the real tablet) connects / disconnects the ground power unit
-- (laminar/A333/ground/GPU_connect_toggle, A333.switches: only while parked; then EXT PWR on the overhead).
-- Tablet battery (one, as there is one AviTab): full at load, it runs down in TAB_RUN_TIME while the tablet is on and
-- charges in TAB_CHARGE_TIME while a charger is plugged in (USB 1) and the aircraft has power. Empty, the tablet
-- switches off and cannot be switched on until it has some charge. The LEDs below each tablet's USB 1 key: amber
-- while that charger charges, green when the battery is full; dark without the charger or aircraft power.
--   laminar/A333/tablet/battery 0 .. 1, laminar/A333/tablet/<capt|fo>_charger 0 / 1, _led_amber / _led_green 0 / 1
A333CMD_tablet_fast_align = find_command("laminar/A333/adirs/fast_align")
local TAB_RUN_TIME = 8 * 3600			-- s, full to empty with the tablet on
local TAB_CHARGE_TIME = 3 * 3600		-- s, empty to full on a charger
A320DR_tab_battery = create_dataref("laminar/A333/tablet/battery", "number")
A320DR_tab_charger, A320DR_tab_led_amber, A320DR_tab_led_green = {}, {}, {}
for _, side in ipairs({"capt", "fo"}) do
	A320DR_tab_charger[side] = create_dataref("laminar/A333/tablet/" .. side .. "_charger", "number")
	A320DR_tab_led_amber[side] = create_dataref("laminar/A333/tablet/" .. side .. "_led_amber", "number")
	A320DR_tab_led_green[side] = create_dataref("laminar/A333/tablet/" .. side .. "_led_green", "number")
end
A320DR_tab_battery = 1

A333_tablet_button_pos = {}
for _, side in ipairs({"capt", "fo"}) do
	for _, btn in ipairs({"power", "brt", "dim", "usb1", "usb2", "gpu"}) do
		A333_tablet_button_pos[side .. btn] = create_dataref("laminar/A333/buttons/tablet_" .. side .. "_" .. btn .. "_pos", "number")
	end
end

local function tablet_button(side, btn, phase)
	if phase == 0 then
		A333_tablet_button_pos[side .. btn] = 1
		if btn == "power" then
			if simDR_avitab_powered == 1 then simDR_avitab_powered = 0
			elseif A320DR_tab_battery > 0.001 then simDR_avitab_powered = 1 end		-- empty: it does not come on
		elseif btn == "brt" then
			A333_tablet_brightness_up_CMDhandler(0, 0)
		elseif btn == "dim" then
			A333_tablet_brightness_dn_CMDhandler(0, 0)
		elseif btn == "usb1" then
			A320DR_tab_charger[side] = 1 - A320DR_tab_charger[side]
		elseif btn == "usb2" then
			A333CMD_tablet_fast_align:once()
		elseif btn == "gpu" then
			A333CMD_tablet_gpu = A333CMD_tablet_gpu or find_command("laminar/A333/ground/GPU_connect_toggle")	-- made in A333.switches
			A333CMD_tablet_gpu:once()
		end
	elseif phase == 2 then
		A333_tablet_button_pos[side .. btn] = 0
	end
end

function A333_tablet_capt_power_CMDhandler(phase, duration) tablet_button("capt", "power", phase) end
function A333_tablet_fo_power_CMDhandler(phase, duration) tablet_button("fo", "power", phase) end
function A333_tablet_capt_brt_CMDhandler(phase, duration) tablet_button("capt", "brt", phase) end
function A333_tablet_fo_brt_CMDhandler(phase, duration) tablet_button("fo", "brt", phase) end
function A333_tablet_capt_dim_CMDhandler(phase, duration) tablet_button("capt", "dim", phase) end
function A333_tablet_fo_dim_CMDhandler(phase, duration) tablet_button("fo", "dim", phase) end
for _, side in ipairs({"capt", "fo"}) do
	for n = 1, 2 do
		create_command("laminar/A333/buttons/tablet_" .. side .. "_usb" .. n, (side == "capt" and "Captain" or "F/O") .. (n == 2 and " Tablet IRS key (IRS fast alignment)" or " Tablet USB 1 (charger in / out)"),
			function(phase) tablet_button(side, "usb" .. n, phase) end)
	end
	create_command("laminar/A333/buttons/tablet_" .. side .. "_gpu", (side == "capt" and "Captain" or "F/O") .. " Tablet GPU key (ground power unit connect / disconnect)",
		function(phase) tablet_button(side, "gpu", phase) end)
end

function A333_standby_brightness_up_CMDhandler(phase, duration)
	if phase == 0 then
		if simDR_standby_brightness < 0.9 then
			simDR_standby_brightness = simDR_standby_brightness + 0.1
		elseif simDR_standby_brightness >= 0.9 then
			simDR_standby_brightness = 1
		end
	end
end

function A333_standby_brightness_dn_CMDhandler(phase, duration)
	if phase == 0 then
		if simDR_standby_brightness > 0.1 then
			simDR_standby_brightness = simDR_standby_brightness - 0.1
		elseif simDR_standby_brightness <= 0.1 then
			simDR_standby_brightness = 0
		end
	end
end

--*************************************************************************************--
--** 				                 CUSTOM COMMANDS                			     **--
--*************************************************************************************--

A333CMD_strobe_switch_up		= create_command("laminar/A333/toggle_switch/strobe_pos_up", "Strobe Lights Up", A333_strobe_switch_up_CMDhandler)
A333CMD_strobe_switch_dn		= create_command("laminar/A333/toggle_switch/strobe_pos_dn", "Strobe Lights Down", A333_strobe_switch_dn_CMDhandler)

A320CMD_land_L_up				= create_command("laminar/A333/toggle_switch/land_L_up", "LAND L up", A320_land_L_up)
A320CMD_land_L_dn				= create_command("laminar/A333/toggle_switch/land_L_dn", "LAND L down", A320_land_L_dn)
A320CMD_land_R_up				= create_command("laminar/A333/toggle_switch/land_R_up", "LAND R up", A320_land_R_up)
A320CMD_land_R_dn				= create_command("laminar/A333/toggle_switch/land_R_dn", "LAND R down", A320_land_R_dn)
A320CMD_nose_lt_up				= create_command("laminar/A333/toggle_switch/nose_lt_up", "NOSE light up", A320_nose_lt_up)
A320CMD_nose_lt_dn				= create_command("laminar/A333/toggle_switch/nose_lt_dn", "NOSE light down", A320_nose_lt_dn)
A320CMD_wing_lt_up				= create_command("laminar/A333/toggle_switch/wing_lt_up", "WING lights ON", A320_wing_lt_up)
A320CMD_wing_lt_dn				= create_command("laminar/A333/toggle_switch/wing_lt_dn", "WING lights OFF", A320_wing_lt_dn)
A320CMD_rwy_turnoff_up			= create_command("laminar/A333/toggle_switch/rwy_turnoff_up", "RWY TURN OFF lights ON", A320_rwy_turnoff_up)
A320CMD_rwy_turnoff_dn			= create_command("laminar/A333/toggle_switch/rwy_turnoff_dn", "RWY TURN OFF lights OFF", A320_rwy_turnoff_dn)
A333CMD_nav_light_switch_up		= create_command("laminar/A333/toggle_switch/nav_light_pos_up", "NAV Lights Up", A333_nav_light_switch_up_CMDhandler)
A333CMD_nav_light_switch_dn		= create_command("laminar/A333/toggle_switch/nav_light_pos_dn", "NAV Lights Down", A333_nav_light_switch_dn_CMDhandler)

A333CMD_dome_1_switch_up		= create_command("laminar/A333/toggle_switch/dome_1_pos_up", "Dome Switch Up", A333_dome_1_switch_up_CMDhandler)
A333CMD_dome_1_switch_dn		= create_command("laminar/A333/toggle_switch/dome_1_pos_dn", "Dome Switch Down", A333_dome_1_switch_dn_CMDhandler)

A333CMD_dome_2_switch_up		= create_command("laminar/A333/toggle_switch/dome_2_pos_up", "Dome Switch Up", A333_dome_2_switch_up_CMDhandler)
A333CMD_dome_2_switch_dn		= create_command("laminar/A333/toggle_switch/dome_2_pos_dn", "Dome Switch Down", A333_dome_2_switch_dn_CMDhandler)

A333CMD_dome_bright_switch_up	= create_command("laminar/A333/toggle_switch/dome_bright_up", "Dome Brightness Up", A333_dome_bright_up_CMDhandler)
A333CMD_dome_bright_switch_dn	= create_command("laminar/A333/toggle_switch/dome_bright_dn", "Dome Brightness Down", A333_dome_bright_dn_CMDhandler)

A333CMD_ann_lt_switch_up		= create_command("laminar/A333/toggle_switch/ann_lt_up", "Annunciator Light Switch Up", A333_ann_lt_up_CMDhandler)
A333CMD_ann_lt_switch_dn		= create_command("laminar/A333/toggle_switch/ann_lt_dn", "Annunciator Light Switch Down", A333_ann_lt_dn_CMDhandler)

A320CMD_stby_compass_toggle		= create_command("laminar/A333/misc/stby_compass_toggle", "STBY COMPASS pull down / stow", A320_stby_compass_toggle_CMDhandler)
A320CMD_ice_ind_up				= create_command("laminar/A333/toggle_switch/ice_ind_up", "ICE IND & STBY COMPASS ON", A320_ice_ind_up_CMDhandler)
A320CMD_ice_ind_dn				= create_command("laminar/A333/toggle_switch/ice_ind_dn", "ICE IND & STBY COMPASS OFF", A320_ice_ind_dn_CMDhandler)
A333CMD_emer_exit_lt_switch_up	= create_command("laminar/A333/toggle_switch/emer_exit_lt_up", "Emergency Exit Light Switch Up", A333_emer_exit_lt_up_CMDhandler)
A333CMD_emer_exit_lt_switch_dn	= create_command("laminar/A333/toggle_switch/emer_exit_lt_dn", "Emergency Exit Light Switch Down", A333_emer_exit_lt_dn_CMDhandler)


A333CMD_tablet_brightness_up	= create_command("laminar/A333/buttons/tablet_brightness_up", "Tablet Brightness BRT", A333_tablet_brightness_up_CMDhandler)
A333CMD_tablet_capt_power		= create_command("laminar/A333/buttons/tablet_capt_power", "Captain Tablet On/Off", A333_tablet_capt_power_CMDhandler)
A333CMD_tablet_fo_power			= create_command("laminar/A333/buttons/tablet_fo_power", "F/O Tablet On/Off", A333_tablet_fo_power_CMDhandler)
A333CMD_tablet_capt_brt			= create_command("laminar/A333/buttons/tablet_capt_brt", "Captain Tablet BRT", A333_tablet_capt_brt_CMDhandler)
A333CMD_tablet_fo_brt			= create_command("laminar/A333/buttons/tablet_fo_brt", "F/O Tablet BRT", A333_tablet_fo_brt_CMDhandler)
A333CMD_tablet_capt_dim			= create_command("laminar/A333/buttons/tablet_capt_dim", "Captain Tablet DIM", A333_tablet_capt_dim_CMDhandler)
A333CMD_tablet_fo_dim			= create_command("laminar/A333/buttons/tablet_fo_dim", "F/O Tablet DIM", A333_tablet_fo_dim_CMDhandler)
A333CMD_tablet_brightness_dn	= create_command("laminar/A333/buttons/tablet_brightness_dn", "Tablet Brightness DIM", A333_tablet_brightness_dn_CMDhandler)

A333CMD_fms1_brightness_up		= create_command("laminar/A333/buttons/fms1_brightness_up", "FMS 1 Brightness Increase", A333_fms1_brightness_up_CMDhandler)
A333CMD_fms1_brightness_dn		= create_command("laminar/A333/buttons/fms1_brightness_dn", "FMS 1 Brightness Derease", A333_fms1_brightness_dn_CMDhandler)
A333CMD_fms2_brightness_up		= create_command("laminar/A333/buttons/fms2_brightness_up", "FMS 2 Brightness Increase", A333_fms2_brightness_up_CMDhandler)
A333CMD_fms2_brightness_dn		= create_command("laminar/A333/buttons/fms2_brightness_dn", "FMS 2 Brightness Decrease", A333_fms2_brightness_dn_CMDhandler)

A333CMD_standby_brightness_up	= create_command("laminar/A333/buttons/standby_brightness_up", "Standby Brightness Increase", A333_standby_brightness_up_CMDhandler)
A333CMD_standby_brightness_dn	= create_command("laminar/A333/buttons/standby_brightness_dn", "Standby Brightness Decrease", A333_standby_brightness_dn_CMDhandler)


--*************************************************************************************--
--** 					            OBJECT CONSTRUCTORS         		    		 **--
--*************************************************************************************--


--*************************************************************************************--
--** 				               CREATE SYSTEM OBJECTS            				 **--
--*************************************************************************************--


--*************************************************************************************--
--** 				                  SYSTEM FUNCTIONS           	    			 **--
--*************************************************************************************--

----- ANIMATION UTILITY -----------------------------------------------------------------
function A333_set_animation_position(current_value, target, min, max, speed)

    local fps_factor = math.min(1.0, speed * SIM_PERIOD)

    if target >= (max - 0.001) and current_value >= (max - 0.01) then
        return max
    elseif target <= (min + 0.001) and current_value <= (min + 0.01) then
       return min
    else
        return current_value + ((target - current_value) * fps_factor)
    end

end

----- RESCALE ---------------------------------------------------------------------------
function A333_rescale(in1, out1, in2, out2, x)

    if x < in1 then return out1 end
    if x > in2 then return out2 end
    return out1 + (out2 - out1) * (x - in1) / (in2 - in1)

end

----- LIGHT RHEO ATTENUATION -----------------------------------------------------------

function A333_light_rheo_log_atten(listen, xp_bright, knob_pos, power_factor)

	if listen ~= xp_bright then
		knob_pos = xp_bright ^ (1/power_factor)
		listen = xp_bright
	end

	return knob_pos

end

function A333_lights_rheo_listen()

	A333_ped_flood_light_brightness = A333_light_rheo_log_atten(pedestal_flood_listen, simDR_pedestal_flood, A333_ped_flood_light_brightness, 3)
	A333_integ_light_brightness 	= A333_light_rheo_log_atten(integ_listen, simDR_integ_brightness, A333_integ_light_brightness, 3)
	A333_integ_glare_brightness 	= A333_light_rheo_log_atten(pedestal_flood_listen, simDR_integ_glare_brightness, A333_integ_glare_brightness, 3)

end


-- A320 INT LT panel
--   DOME OFF / DIM / BRT (laminar/a333/switches/dome_brightness 0 / 1 / 2): both dome lights, the left
--   one on DC ESS (it works on batteries), the right one on DC 1.
--   OVHD INTEG LT: the overhead panel integral lighting (its LIT texture, FDMain), OFF .. BRT, needs AC.
--   ICE IND & STBY COMPASS ON / OFF: the ice indicator and standby compass lights (DC ESS).
-- Pedestal lighting panels: FLOOD LT MAIN PNL, FLOOD LT PED (floodlights, DC), INTEG LT MAIN PNL & PED (the main
-- panel and pedestal legends, laminar/A333/lights/main_integ_level, AC), OFF .. BRT.
function A333_dome_lighting()

	local factor = ({0, 0.3, 1})[math.floor(A333_dome_brightness_pos + 0.5) + 1] or 0
	simDR_dome_left = A320DR_intlt_dc_ess > 0.5 and factor or 0
	simDR_dome_right = A320DR_intlt_dc1 > 0.5 and factor or 0
	simDR_dome_spill = (simDR_dome_left + simDR_dome_right) / 2		-- the two dome spill lights (FDOther)
	simDR_instrument_flood = A333_flood_light_brightness ^ 3

	local ac = A320DR_intlt_ac1 > 0.5 or A320DR_intlt_ac2 > 0.5 or A320DR_intlt_ac_ess > 0.5
	A320_ovhd_integ_level = ac and A320_ovhd_integ_knob or 0
	-- FLOOD LT MAIN PNL / FLOOD LT PED: the floodlights (DC); INTEG LT MAIN PNL & PED: the main panel and pedestal
	-- legends' integral lighting (AC), as OVHD INTEG LT for the overhead
	local dc = A320DR_intlt_dc_ess > 0.5 or A320DR_intlt_dc1 > 0.5
	simDR_flood_main = dc and A320_flood_main_knob or 0
	simDR_flood_ped = dc and A320_flood_ped_knob or 0
	A320_main_integ_level = ac and A320_integ_main_knob or 0
	A320_stby_compass_on = (A320_ice_ind_compass >= 1 and A320DR_intlt_dc_ess > 0.5) and 1 or 0
	simDR_stby_compass_light = A320_stby_compass_on		-- the light at the compass card (FDOther)
	local step = SIM_PERIOD / 0.6
	A320_compass_deploy = math.max(math.min(A320_compass_target, A320_compass_deploy + step), A320_compass_deploy - step)

end

function A333_extra_cockpit_spills()

	simDR_transponder_fail_spill = A333DR_trans_fail_annun
	simDR_generic_spill = A333DR_unspecified_annun

	if A333DR_door_status_annun == 0 then
		simDR_door_open_spill = 1
		simDR_door_closed_spill = 0
	 elseif A333DR_door_status_annun == 1 then
		simDR_door_open_spill = 0
		simDR_door_closed_spill = 1
	end

end

function A333_beacons_strobes()


	local bus1_status = 0
	local bus2_status = 0


	if A333_strobe_switch_pos == 0 then
		simDR_strobe_on = 0
	elseif A333_strobe_switch_pos == 1 then
		if simDR_gear_on_ground == 1 then
			simDR_strobe_on = 0
		elseif simDR_gear_on_ground == 0 then
			simDR_strobe_on = 1
		end
	elseif A333_strobe_switch_pos == 2 then
		simDR_strobe_on = 1
	end

	-- NAV & LOGO 1 or 2: nav lights; logo lights with the main gear compressed or flaps 15 or more
	local nav = A333_nav_light_switch_pos ~= 0
	simDR_nav_lights_on = nav and 1 or 0
	simDR_logo_lights = (nav and (simDR_gear_on_ground == 1 or simDR_flap_deploy_ratio >= 0.5)) and 1 or 0

	-- LAND L / R: the light extends (OFF / ON) or retracts (RETRACT) in 8 s; it lights only extended and ON
	local step = SIM_PERIOD / 8
	A320_land_L_ext = math.max(0, math.min(1, A320_land_L_ext + (A320_land_L_pos >= 1 and step or -step)))
	A320_land_R_ext = math.max(0, math.min(1, A320_land_R_ext + (A320_land_R_pos >= 1 and step or -step)))
	simDR_ext_landing[0] = (A320_land_L_pos == 2 and A320_land_L_ext >= 1) and 1 or 0
	simDR_ext_landing[2] = (A320_land_R_pos == 2 and A320_land_R_ext >= 1) and 1 or 0
	-- NOSE (TAXI: taxi light, T.O: taxi and take-off lights) and RWY TURN OFF: nose gear lights, off with the
	-- nose gear not down and locked
	local nose_down = simDR_ext_nose_gear >= 0.99
	simDR_ext_taxi = (A320_nose_lt_pos >= 1 and nose_down) and 1 or 0
	simDR_ext_generic[27] = (A320_nose_lt_pos == 2 and nose_down) and 1 or 0
	simDR_ext_generic[25] = (A320_rwy_turnoff_pos >= 1 and nose_down) and 1 or 0
	simDR_ext_generic[26] = simDR_ext_generic[25]
	-- WING: wing and engine scan lights
	simDR_ext_generic[24] = A320_wing_lt_pos >= 1 and 1 or 0

	if simDR_bus1_volts > 20 then
		bus1_status = 1
	elseif simDR_bus1_volts <= 20 then
		bus1_status = A333_rescale(4, 0, 20, 1, simDR_bus1_volts)
	end

	if simDR_bus2_volts > 20 then
		bus2_status = 1
	elseif simDR_bus2_volts <= 20 then
		bus2_status = A333_rescale(4, 0, 20, 1, simDR_bus2_volts)
	end

	simDR_beacon_strobe_ovrd = 1

	local strobe1 = 0
	local strobe2 = 0
	local beacon = 0
	local sim_time_factor = math.fmod(simDR_flight_time, 1.1)

	if sim_time_factor >= 0 and sim_time_factor <= 0.05 then
		strobe1 = 1
	elseif sim_time_factor >= 0.2 and sim_time_factor <= 0.25 then
		strobe2 = 1
	end
	-- anti-collision beacon: about 0.15 s flashes once a second (it was 0.05 s, hard to see)
	if sim_time_factor >= 0.6 and sim_time_factor <= 0.75 then
		beacon = 1
	end

	simDR_strobe1 = strobe1 * simDR_strobe_on * bus2_status
	simDR_strobe2 = strobe2 * simDR_strobe_on * bus2_status
	simDR_beacon = beacon * simDR_beacon_on * bus1_status

	A333_wing_strobe_brightness = simDR_strobe1 + simDR_strobe2




end



--*************************************************************************************--
--** 				                  EVENT CALLBACKS           	    			 **--
--*************************************************************************************--

function A333_ALL_lighting()

	A333_lights_rheo_listen()
	A333_beacons_strobes()
	A333_dome_lighting()
	A333_extra_cockpit_spills()

end

--function aircraft_load() end

--function aircraft_unload() end

--function flight_start() end

--function flight_crash() end

--function before_physics()

-- The EWD has priority: with the upper DU OFF it goes to the lower DU (the SD is then only on an ND
-- through ECAM/ND XFR). The SD on an ND takes that ND's brightness.
function A320_ecam_display_units()
	local up = A320DR_ecam_upper_knob
	local lo = A320DR_ecam_lower_knob
	local ewd_lower = up < 0.01 and lo >= 0.01
	local sd_lower = up >= 0.01 and lo >= 0.01
	local xfr = A333DR_switching_ecam_nd_lt
	local nd = (xfr < -0.5 and simDR_capt_nd_brightness) or (xfr > 0.5 and simDR_fo_nd_brightness) or 0
	simDR_ewd_brightness = ewd_lower and lo or up
	simDR_sd_brightness = sd_lower and lo or nd
	A320DR_ecam_upper_du_off = up < 0.01 and 1 or 0
	A320DR_ecam_lower_du_off = lo < 0.01 and 1 or 0
	A320DR_ecam_ewd_on_lower = ewd_lower and 1 or 0
end

local function A320_tablet_battery()
	local dt = SIM_PERIOD
	local power = simDR_bus1_volts > 100 or simDR_bus2_volts > 100
	local b = A320DR_tab_battery
	if simDR_avitab_powered == 1 then b = b - dt / TAB_RUN_TIME end
	local charging = power and (A320DR_tab_charger.capt == 1 or A320DR_tab_charger.fo == 1)
	if charging then b = b + dt / TAB_CHARGE_TIME end
	b = math.max(0, math.min(1, b))
	A320DR_tab_battery = b
	if b <= 0 and simDR_avitab_powered == 1 then simDR_avitab_powered = 0 end		-- empty: the tablet goes off
	for _, side in ipairs({"capt", "fo"}) do
		local on = power and A320DR_tab_charger[side] == 1
		A320DR_tab_led_amber[side] = (on and b < 0.995) and 1 or 0
		A320DR_tab_led_green[side] = (on and b >= 0.995) and 1 or 0
	end
end

function after_physics()

	A333_ALL_lighting()
	A320_tablet_battery()
	A320_ecam_display_units()
	A320_mcdu_annunciators()

end

function after_replay()

	A333_ALL_lighting()

end
