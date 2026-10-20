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

simDR_capt_PFD_brightness		= find_dataref("sim/cockpit2/switches/instrument_brightness_ratio[0]")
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
-- ECAM display units: UPPER / LOWER DISPLAY knobs (0 OFF .. 1 BRT) and what the DUs show (Cockpit.obj covers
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
A333_nav_light_switch_pos		= create_dataref("laminar/a333/switches/nav_pos", "number")

A333_dome_light_1_pos			= create_dataref("laminar/a333/switches/dome_1_pos", "number")
A333_dome_light_2_pos			= create_dataref("laminar/a333/switches/dome_2_pos", "number")
A333_dome_brightness_pos		= create_dataref("laminar/a333/switches/dome_brightness", "number")

A333_ann_light_switch_pos		= create_dataref("laminar/a333/switches/ann_light_pos", "number")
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

function A333_nav_light_switch_up_CMDhandler(phase, duration)
	if phase == 0 then
		if A333_nav_light_switch_pos == 0 then
			A333_nav_light_switch_pos = 1
		elseif A333_nav_light_switch_pos == 1 then
			A333_nav_light_switch_pos = 2
		end
	end
end

function A333_nav_light_switch_dn_CMDhandler(phase, duration)
	if phase == 0 then
		if A333_nav_light_switch_pos == 2 then
			A333_nav_light_switch_pos = 1
		elseif A333_nav_light_switch_pos == 1 then
			A333_nav_light_switch_pos = 0
		end
	end
end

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


function A333_capt_pfd_brightness_up_CMDhandler(phase, duration)
	if phase == 0 then
		simDR_capt_PFD_brightness = math.min(1, simDR_capt_PFD_brightness + 0.1)
	end
end

function A333_capt_pfd_brightness_dn_CMDhandler(phase, duration)
	if phase == 0 then
		simDR_capt_PFD_brightness = math.max(0, simDR_capt_PFD_brightness - 0.1)
	end
end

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
	"perf", "prev", "prog", "up"}
A333_mcdu_key_pos = {}
local mcdu_key_wraps = {}

local function mcdu_key_noop() end

for side = 1, 2 do
	local prefix = side == 1 and "sim/FMS/" or "sim/FMS2/"
	for _, key in ipairs(MCDU_KEYS) do
		local id = side .. key
		A333_mcdu_key_pos[id] = create_dataref("laminar/A333/buttons/mcdu" .. side .. "/" .. key, "number")
		mcdu_key_wraps[#mcdu_key_wraps + 1] = wrap_command(prefix .. key, function(phase)
			if phase == 0 then
				A333_mcdu_key_pos[id] = 1
			elseif phase == 2 then
				A333_mcdu_key_pos[id] = 0
			end
		end, mcdu_key_noop)
	end
end

-- Tablet buttons, one set per tablet so each one moves (objects/FDOther.obj). There is only
-- one AviTab: power and brightness are shared by both tablets.
A333_tablet_button_pos = {}
for _, side in ipairs({"capt", "fo"}) do
	for _, btn in ipairs({"power", "brt", "dim"}) do
		A333_tablet_button_pos[side .. btn] = create_dataref("laminar/A333/buttons/tablet_" .. side .. "_" .. btn .. "_pos", "number")
	end
end

local function tablet_button(side, btn, phase)
	if phase == 0 then
		A333_tablet_button_pos[side .. btn] = 1
		if btn == "power" then
			simDR_avitab_powered = 1 - simDR_avitab_powered
		elseif btn == "brt" then
			A333_tablet_brightness_up_CMDhandler(0, 0)
		else
			A333_tablet_brightness_dn_CMDhandler(0, 0)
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

A333CMD_emer_exit_lt_switch_up	= create_command("laminar/A333/toggle_switch/emer_exit_lt_up", "Emergency Exit Light Switch Up", A333_emer_exit_lt_up_CMDhandler)
A333CMD_emer_exit_lt_switch_dn	= create_command("laminar/A333/toggle_switch/emer_exit_lt_dn", "Emergency Exit Light Switch Down", A333_emer_exit_lt_dn_CMDhandler)

A333CMD_capt_pfd_brightness_up	= create_command("laminar/A333/buttons/capt_pfd_brightness_up", "Captain PFD Brightness Increase", A333_capt_pfd_brightness_up_CMDhandler)
A333CMD_capt_pfd_brightness_dn	= create_command("laminar/A333/buttons/capt_pfd_brightness_dn", "Captain PFD Brightness Decrease", A333_capt_pfd_brightness_dn_CMDhandler)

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


function A333_dome_lighting()

	local on_bat_only = 0
	local any_bat_on = 0
	local any_elec_on = 0
	local right_dome_bat_ground_on = 0

	local dome_brightness_factor = 0
	local left_dome_on = 0
	local right_dome_on = 0

	if simDR_battery1_on == 1 or simDR_battery2_on == 1 then
		any_bat_on = 1
	elseif simDR_battery1_on == 0 and simDR_battery2_on == 0 then
		any_bat_on = 0
	end

	if simDR_generator_amps1 > 0.1 or simDR_generator_amps2 > 0.1 or simDR_apu_gen_amps > 0.1 or simDR_external_pwr_on == 1 then
		any_elec_on = 1
	elseif simDR_generator_amps1 == 0 and simDR_generator_amps2 == 0 and simDR_apu_gen_amps == 0 and simDR_external_pwr_on == 0 then
		any_elec_on = 0
	end

	if any_bat_on == 1 then
		if any_elec_on == 0 then
			on_bat_only = 1
		elseif any_elec_on == 1 then
			on_bat_only = 0
		end
	elseif any_bat_on == 0 then
		on_bat_only = 0
	end

	if on_bat_only == 1 and simDR_gear_on_ground == 1 then
		right_dome_bat_ground_on = 1
	else right_dome_bat_ground_on = 0
	end

	if right_dome_bat_ground_on == 1 then
		right_dome_on = 1
	elseif right_dome_bat_ground_on == 0 then
		if A333_dome_light_1_pos == 0 then
			if A333_dome_light_2_pos == 0 then
				right_dome_on = 0
			elseif A333_dome_light_2_pos == 1 then
				right_dome_on = 1
			end
		elseif A333_dome_light_1_pos == 1 then
			if A333_dome_light_2_pos == 0 then
				right_dome_on = 1
			elseif A333_dome_light_2_pos == 1 then
				right_dome_on = 0
			end
		end
	end


	if A333_dome_light_1_pos == 0 then
		if A333_dome_light_2_pos == 0 then
			left_dome_on = 0
		elseif A333_dome_light_2_pos == 1 then
			left_dome_on = 1
		end
	elseif A333_dome_light_1_pos == 1 then
		if A333_dome_light_2_pos == 0 then
			left_dome_on = 1
		elseif A333_dome_light_2_pos == 1 then
			left_dome_on = 0
		end
	end


	if A333_dome_brightness_pos == 0 then
		dome_brightness_factor = 0.25
	elseif A333_dome_brightness_pos == 1 then
		dome_brightness_factor = 1
	end

	if A333_dome_brightness_pos <= 1 then
		simDR_instrument_flood = A333_flood_light_brightness ^ 3
		simDR_dome_left = left_dome_on * dome_brightness_factor
		simDR_dome_right = right_dome_on * dome_brightness_factor
	elseif A333_dome_brightness_pos == 2 then
		simDR_instrument_flood = 1
		simDR_dome_left = 1
		simDR_dome_right = 1
	end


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

	if A333_nav_light_switch_pos == 0 then
		simDR_nav_lights_on = 0
		simDR_logo_lights = 0
	elseif A333_nav_light_switch_pos == 1 then
		simDR_nav_lights_on = 1					-- set to nav index 1
		if simDR_gear_on_ground == 1 then
			simDR_logo_lights = 1
		elseif simDR_gear_on_ground == 0 then
			if simDR_flap_deploy_ratio >= 0.5 then
				simDR_logo_lights = 1
			elseif simDR_flap_deploy_ratio < 0.5 then
				simDR_logo_lights = 0
			end
		end
	elseif A333_nav_light_switch_pos == 2 then
		simDR_nav_lights_on = 1					-- set to nav index 2
		if simDR_gear_on_ground == 1 then
			simDR_logo_lights = 1
		elseif simDR_gear_on_ground == 0 then
			if simDR_flap_deploy_ratio >= 0.5 then
				simDR_logo_lights = 1
			elseif simDR_flap_deploy_ratio < 0.5 then
				simDR_logo_lights = 0
			end
		end
	end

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
	elseif sim_time_factor >= 0.6 and sim_time_factor <= 0.65 then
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

function after_physics()

	A333_ALL_lighting()
	A320_ecam_display_units()

end

function after_replay()

	A333_ALL_lighting()

end
