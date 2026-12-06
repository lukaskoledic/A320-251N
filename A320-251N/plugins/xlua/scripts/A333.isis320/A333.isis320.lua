--[[
*****************************************************************************************
* Program Script Name	:	A333.isis320
*
* ISIS (integrated standby instrument, centre panel), as on the A320:
*  - powered from the DC ESS bus (laminar/A333/isis/powered: the a320.acf panel shows nothing without it);
*  - at power-up the attitude aligns for 90 s (amber ATT flag and the seconds left, no horizon / roll / slip).
*    Excessive motion during an alignment stops it: ATT and RST, until a reset. ATT RST held 2 s with the
*    aircraft level and steady realigns it (ATT, 10 s); not level / steady, the reset is not taken;
*  - failures: the ISIS attitude (X-Plane's electric gyro 1 failure) a red ATT flag; its air data (the
*    pilot's steam airspeed / altimeter failures, not used otherwise on the A320) red SPD / ALT flags, the tape gone;
*  - brightness: set automatically from the light round the cockpit (a photo cell), + / - shift it;
*  - BARO knob: the wheel sets the baro (1 hPa a step), a click pushes it: STD (the standby altimeter on
*    1013 hPa, STD shown) / back to the QNH set before (turning it while in STD preselects that QNH);
*  - LS: the LOC / G/S deviation scales on / off (ls); the diamonds only with a signal received;
*  - BUGS: the bugs page, SPD BUG 1..4 and ALT BUG 1..2. In it - goes to the next box, + to the previous one
*    (the active box flashes), the BARO knob's wheel sets its value (1 kt, not under 30; 100 ft, not under 0;
*    a value set turns the bug on) and its push turns it OFF / on. BUGS again, or 15 s untouched, leaves the
*    page (the values are kept). The bugs that are on show on the tapes (cyan, numbered: spd_bug<n>_d /
*    alt_bug<n>_d, bug minus the present value, move them with the tapes);
*  - no metric altitude (an option, not standard: metric 0).
* The keys go in while held (key_<name>_pos, baro_push_pos: FDMain.obj / FDButtons.obj / IsisPanel1.obj),
* with no click sound.
*****************************************************************************************
--]]

simDR_isis_dc_ess		= find_dataref("laminar/A333/ecam/elec320/dc_ess")			-- 1: the DC ESS bus powered
simDR_isis_baro			= find_dataref("sim/cockpit2/gauges/actuators/barometer_setting_in_hg_stby")
simDR_isis_frame		= find_dataref("sim/operation/misc/frame_rate_period")
simDR_isis_hsi_vert		= find_dataref("sim/cockpit2/radios/indicators/hsi_display_vertical_pilot")	-- 1: a glideslope expected
simDR_isis_hsi_gs_flag	= find_dataref("sim/cockpit2/radios/indicators/hsi_flag_glideslope_pilot")	-- 1: expected, not received
simDR_isis_hsi_horiz	= find_dataref("sim/cockpit2/radios/indicators/hsi_display_horizontal_pilot")
simDR_isis_nav1_type	= find_dataref("sim/cockpit2/radios/indicators/nav1_type")		-- bits: 8 ILS, 16 LOC
simDR_isis_ias			= find_dataref("sim/cockpit2/gauges/indicators/airspeed_kts_stby")
simDR_isis_alt			= find_dataref("sim/cockpit2/gauges/indicators/altitude_ft_stby")
simDR_isis_roll			= find_dataref("sim/flightmodel/position/phi")
simDR_isis_pitch		= find_dataref("sim/flightmodel/position/theta")
simDR_isis_P			= find_dataref("sim/flightmodel/position/P")		-- body rates, deg / s
simDR_isis_Q			= find_dataref("sim/flightmodel/position/Q")
simDR_isis_R			= find_dataref("sim/flightmodel/position/R")
simDR_isis_gyro_fail	= find_dataref("sim/operation/failures/rel_elec_gyr")
simDR_isis_asi_fail		= find_dataref("sim/operation/failures/rel_ss_asi")
simDR_isis_alt_fail		= find_dataref("sim/operation/failures/rel_ss_alt")
simDR_isis_light_r		= find_dataref("sim/graphics/misc/outside_light_level_r")
simDR_isis_light_g		= find_dataref("sim/graphics/misc/outside_light_level_g")
simDR_isis_light_b		= find_dataref("sim/graphics/misc/outside_light_level_b")
simDR_isis_brightness	= find_dataref("sim/cockpit2/switches/instrument_brightness_ratio[9]")	-- the standby rheostat

ISIS_powered	= create_dataref("laminar/A333/isis/powered", "number")
ISIS_att_valid	= create_dataref("laminar/A333/isis/att_valid", "number")
ISIS_att_count	= create_dataref("laminar/A333/isis/att_count", "number")		-- seconds of alignment left
ISIS_att_amber	= create_dataref("laminar/A333/isis/att_amber", "number")		-- aligning (or waiting for a reset)
ISIS_att_tens	= create_dataref("laminar/A333/isis/att_tens", "number")
ISIS_att_units	= create_dataref("laminar/A333/isis/att_units", "number")
ISIS_att_tens_show = create_dataref("laminar/A333/isis/att_tens_show", "number")
ISIS_att_secs_show = create_dataref("laminar/A333/isis/att_secs_show", "number")
ISIS_att_rst_msg = create_dataref("laminar/A333/isis/att_rst_msg", "number")	-- the alignment needs a reset
ISIS_att_failed	= create_dataref("laminar/A333/isis/att_failed", "number")
ISIS_spd_failed	= create_dataref("laminar/A333/isis/spd_failed", "number")
ISIS_alt_failed	= create_dataref("laminar/A333/isis/alt_failed", "number")
ISIS_metric		= create_dataref("laminar/A333/isis/metric", "number")			-- metric altitude option (off)
ISIS_std		= create_dataref("laminar/A333/isis/std", "number")
ISIS_ls			= create_dataref("laminar/A333/isis/ls", "number")			-- 1: LOC / G/S deviation scales shown
ISIS_loc_valid	= create_dataref("laminar/A333/isis/loc_valid", "number")	-- a localizer received: its diamond
ISIS_gs_valid	= create_dataref("laminar/A333/isis/gs_valid", "number")	-- a glideslope received: its diamond

-- BUGS: the page, the bugs' values and on / off, their places on the tapes, the page's value / OFF boxes
ISIS_bugs_menu	= create_dataref("laminar/A333/isis/bugs_menu", "number")
ISIS_bugs_sel	= create_dataref("laminar/A333/isis/bugs_sel", "number")		-- 0..3 SPD BUG 1..4, 4..5 ALT BUG 1..2
ISIS_spd_bug1	= create_dataref("laminar/A333/isis/spd_bug1", "number")
ISIS_spd_bug2	= create_dataref("laminar/A333/isis/spd_bug2", "number")
ISIS_spd_bug3	= create_dataref("laminar/A333/isis/spd_bug3", "number")
ISIS_spd_bug4	= create_dataref("laminar/A333/isis/spd_bug4", "number")
ISIS_alt_bug1	= create_dataref("laminar/A333/isis/alt_bug1", "number")
ISIS_alt_bug2	= create_dataref("laminar/A333/isis/alt_bug2", "number")
ISIS_spd_bug1_on = create_dataref("laminar/A333/isis/spd_bug1_on", "number")
ISIS_spd_bug2_on = create_dataref("laminar/A333/isis/spd_bug2_on", "number")
ISIS_spd_bug3_on = create_dataref("laminar/A333/isis/spd_bug3_on", "number")
ISIS_spd_bug4_on = create_dataref("laminar/A333/isis/spd_bug4_on", "number")
ISIS_alt_bug1_on = create_dataref("laminar/A333/isis/alt_bug1_on", "number")
ISIS_alt_bug2_on = create_dataref("laminar/A333/isis/alt_bug2_on", "number")
ISIS_spd_bug1_d	= create_dataref("laminar/A333/isis/spd_bug1_d", "number")
ISIS_spd_bug2_d	= create_dataref("laminar/A333/isis/spd_bug2_d", "number")
ISIS_spd_bug3_d	= create_dataref("laminar/A333/isis/spd_bug3_d", "number")
ISIS_spd_bug4_d	= create_dataref("laminar/A333/isis/spd_bug4_d", "number")
ISIS_alt_bug1_d	= create_dataref("laminar/A333/isis/alt_bug1_d", "number")
ISIS_alt_bug2_d	= create_dataref("laminar/A333/isis/alt_bug2_d", "number")
ISIS_m_spd_bug1_val = create_dataref("laminar/A333/isis/m_spd_bug1_val", "number")
ISIS_m_spd_bug2_val = create_dataref("laminar/A333/isis/m_spd_bug2_val", "number")
ISIS_m_spd_bug3_val = create_dataref("laminar/A333/isis/m_spd_bug3_val", "number")
ISIS_m_spd_bug4_val = create_dataref("laminar/A333/isis/m_spd_bug4_val", "number")
ISIS_m_alt_bug1_val = create_dataref("laminar/A333/isis/m_alt_bug1_val", "number")
ISIS_m_alt_bug2_val = create_dataref("laminar/A333/isis/m_alt_bug2_val", "number")
ISIS_m_spd_bug1_off = create_dataref("laminar/A333/isis/m_spd_bug1_off", "number")
ISIS_m_spd_bug2_off = create_dataref("laminar/A333/isis/m_spd_bug2_off", "number")
ISIS_m_spd_bug3_off = create_dataref("laminar/A333/isis/m_spd_bug3_off", "number")
ISIS_m_spd_bug4_off = create_dataref("laminar/A333/isis/m_spd_bug4_off", "number")
ISIS_m_alt_bug1_off = create_dataref("laminar/A333/isis/m_alt_bug1_off", "number")
ISIS_m_alt_bug2_off = create_dataref("laminar/A333/isis/m_alt_bug2_off", "number")

ISIS_bugs_pos	= create_dataref("laminar/A333/isis/key_bugs_pos", "number")
ISIS_ls_pos		= create_dataref("laminar/A333/isis/key_ls_pos", "number")
ISIS_plus_pos	= create_dataref("laminar/A333/isis/key_plus_pos", "number")
ISIS_minus_pos	= create_dataref("laminar/A333/isis/key_minus_pos", "number")
ISIS_rst_pos	= create_dataref("laminar/A333/isis/key_rst_pos", "number")
ISIS_baro_push_pos = create_dataref("laminar/A333/isis/baro_push_pos", "number")

local ALIGN_POWER_UP, ALIGN_RESET, RST_HOLD = 90.0, 10.0, 2.0
local MOTION_RATE = 3.0			-- deg / s: more is excessive motion for the alignment
local LEVEL_LIMIT = 5.0			-- deg of bank / pitch: the reset needs the aircraft level
local INHG_PER_HPA = 1 / 33.8639
local STD_INHG = 29.92

local align_left = 0			-- s of attitude alignment left
local align_failed = false		-- excessive motion during the alignment: waiting for a reset
local was_powered = false
local start_pending = true		-- the first frame of a flight: powered then means a flight started with power (aligned)
local rst_done = false
local qnh_saved = STD_INHG		-- the QNH to come back to from STD
local brt_offset = 0			-- the crew's shift (+ / -) of the automatic brightness
local brt_next = 0

-- the bugs: SPD BUG 1..4 (kt), ALT BUG 1..2 (ft), on / off; the page's box and its idle time
local bug = {100, 120, 140, 160, 1000, 2000}
local bug_on = {false, false, false, false, false, false}
local BUG_STEP, BUG_MIN, BUG_MAX = {1, 1, 1, 1, 100, 100}, {30, 30, 30, 30, 0, 0}, {450, 450, 450, 450, 50000, 50000}
local MENU_TIMEOUT = 15.0
local menu_idle = 0
local blink = 0

local function steady()
	return math.abs(simDR_isis_P) < MOTION_RATE and math.abs(simDR_isis_Q) < MOTION_RATE and math.abs(simDR_isis_R) < MOTION_RATE
end

-- (XLua writes a dataref only through its global: one handler each)
-- BUGS: opens the bugs page / leaves it (the values are kept)
function ISIS_bugs_handler(phase, duration)
	if phase == 0 then
		ISIS_bugs_pos = 1
		if ISIS_powered == 1 then
			if ISIS_bugs_menu == 0 then
				ISIS_bugs_menu, ISIS_bugs_sel = 1, 0
				menu_idle, blink = 0, 0
			else
				ISIS_bugs_menu = 0
			end
		end
	elseif phase == 2 then
		ISIS_bugs_pos = 0
	end
end

-- LS: the LOC / G/S deviation scales on / off (the diamonds only with a signal: a320.acf)
function ISIS_ls_handler(phase, duration)
	if phase == 0 then
		ISIS_ls_pos = 1
		if ISIS_powered == 1 then ISIS_ls = 1 - ISIS_ls end
	elseif phase == 2 then
		ISIS_ls_pos = 0
	end
end

-- + / -: the brightness shift, repeating while held; on the bugs page the previous / next box
local function brightness(dir, phase, duration)
	if ISIS_powered == 0 then return end
	if phase == 0 then
		brt_offset = math.max(-1, math.min(1, brt_offset + 0.1 * dir))
		brt_next = 0.5
	elseif phase == 1 and duration >= brt_next then
		brt_offset = math.max(-1, math.min(1, brt_offset + 0.1 * dir))
		brt_next = brt_next + 0.15
	end
end

local function box_step(dir)
	ISIS_bugs_sel = math.max(0, math.min(5, ISIS_bugs_sel + dir))
	menu_idle, blink = 0, 0
end

function ISIS_plus_handler(phase, duration)
	if phase == 0 then ISIS_plus_pos = 1 elseif phase == 2 then ISIS_plus_pos = 0 end
	if ISIS_bugs_menu == 1 then
		if phase == 0 then box_step(-1) end
	else
		brightness(1, phase, duration)
	end
end

function ISIS_minus_handler(phase, duration)
	if phase == 0 then ISIS_minus_pos = 1 elseif phase == 2 then ISIS_minus_pos = 0 end
	if ISIS_bugs_menu == 1 then
		if phase == 0 then box_step(1) end
	else
		brightness(-1, phase, duration)
	end
end

-- ATT RST: held 2 s with the aircraft level and steady, the attitude realigns (10 s)
function ISIS_rst_handler(phase, duration)
	if phase == 0 then
		ISIS_rst_pos = 1
		rst_done = false
	elseif phase == 1 then
		if not rst_done and duration >= RST_HOLD and ISIS_powered == 1 and ISIS_att_failed == 0 then
			rst_done = true
			if steady() and math.abs(simDR_isis_roll) < LEVEL_LIMIT and math.abs(simDR_isis_pitch) < LEVEL_LIMIT then
				align_left = ALIGN_RESET
				align_failed = false
				ISIS_att_valid = 0
			end
		end
	elseif phase == 2 then
		ISIS_rst_pos = 0
	end
end

-- the BARO knob: 1 hPa a step (on the QNH kept while in STD); on the bugs page the active bug's value / OFF
local function baro_step(dir)
	if ISIS_bugs_menu == 1 then
		local k = ISIS_bugs_sel + 1
		bug[k] = math.max(BUG_MIN[k], math.min(BUG_MAX[k], bug[k] + dir * BUG_STEP[k]))
		bug_on[k] = true
		menu_idle = 0
	elseif ISIS_std == 1 then
		qnh_saved = (math.floor(qnh_saved / INHG_PER_HPA + 0.5) + dir) * INHG_PER_HPA
	else
		simDR_isis_baro = (math.floor(simDR_isis_baro / INHG_PER_HPA + 0.5) + dir) * INHG_PER_HPA
	end
end

local function baro_push()
	if ISIS_bugs_menu == 1 then
		local k = ISIS_bugs_sel + 1
		bug_on[k] = not bug_on[k]
		menu_idle = 0
	elseif ISIS_std == 0 then
		qnh_saved = simDR_isis_baro
		ISIS_std = 1
		simDR_isis_baro = STD_INHG
	else
		ISIS_std = 0
		simDR_isis_baro = qnh_saved
	end
end

-- one knob manipulator for both: a wheel step is an instant command (begin and end at once), a click lasts
local function baro_knob(dir, phase, duration)
	if phase == 0 then
		ISIS_baro_push_pos = 1
	elseif phase == 2 then
		ISIS_baro_push_pos = 0
		if duration > 0.001 then baro_push() else baro_step(dir) end
	end
end

function ISIS_baro_up_handler(phase, duration) baro_knob(1, phase, duration) end
function ISIS_baro_dn_handler(phase, duration) baro_knob(-1, phase, duration) end

ISIS_bugs_cmd		= create_command("laminar/A333/isis/bugs", "ISIS BUGS (bugs page on / off)", ISIS_bugs_handler)
ISIS_ls_cmd			= create_command("laminar/A333/isis/ls", "ISIS LS", ISIS_ls_handler)
ISIS_plus_cmd		= create_command("laminar/A333/isis/plus", "ISIS + (brightness; bugs page: previous box)", ISIS_plus_handler)
ISIS_minus_cmd		= create_command("laminar/A333/isis/minus", "ISIS - (brightness; bugs page: next box)", ISIS_minus_handler)
ISIS_rst_cmd		= create_command("laminar/A333/isis/rst", "ISIS ATT RST (hold 2 s, aircraft level: attitude reset)", ISIS_rst_handler)
ISIS_baro_up_cmd	= create_command("laminar/A333/isis/baro_up", "ISIS BARO up (a click: push, STD / QNH; bugs page: value, OFF)", ISIS_baro_up_handler)
ISIS_baro_dn_cmd	= create_command("laminar/A333/isis/baro_dn", "ISIS BARO down (a click: push, STD / QNH; bugs page: value, OFF)", ISIS_baro_dn_handler)

local function attitude(powered, dt)
	ISIS_att_failed = (simDR_isis_gyro_fail == 6) and 1 or 0
	if start_pending then
		start_pending = false
		was_powered = powered
		if powered then align_left, align_failed, ISIS_att_valid = 0, false, 1 end
	end
	if powered and not was_powered then					-- power-up: align
		align_left, align_failed = ALIGN_POWER_UP, false
		ISIS_att_valid = 0
	elseif not powered then
		align_left, align_failed = 0, false
		ISIS_att_valid = 0
	end
	was_powered = powered
	if powered and align_left > 0 and not align_failed then
		if not steady() then							-- excessive motion: the alignment stops, a reset is needed
			align_failed = true
		else
			align_left = align_left - dt
			if align_left <= 0 then
				align_left = 0
				ISIS_att_valid = 1
			end
		end
	end
	if ISIS_att_failed == 1 then ISIS_att_valid = 0 end
	local aligning = powered and ISIS_att_failed == 0 and (align_left > 0)
	local secs = math.ceil(align_left)
	ISIS_att_count = secs
	ISIS_att_amber = aligning and 1 or 0
	ISIS_att_rst_msg = (aligning and align_failed) and 1 or 0
	ISIS_att_secs_show = (aligning and not align_failed) and 1 or 0
	ISIS_att_tens_show = (aligning and not align_failed and secs >= 10) and 1 or 0
	ISIS_att_tens = math.floor(secs / 10) % 10
	ISIS_att_units = secs % 10
end

local function bugs(powered, dt)
	if ISIS_bugs_menu == 1 then							-- the page closes when untouched for 15 s or without power
		menu_idle = menu_idle + dt
		blink = (blink + dt) % 0.8
		if menu_idle >= MENU_TIMEOUT or not powered then ISIS_bugs_menu = 0 end
	end
	local m = ISIS_bugs_menu == 1
	local sel = ISIS_bugs_sel + 1
	local function val(k) return (m and bug_on[k] and not (sel == k and blink > 0.55)) and 1 or 0 end
	local function off(k) return (m and not bug_on[k] and not (sel == k and blink > 0.55)) and 1 or 0 end
	local ias = math.max(simDR_isis_ias, 30)			-- (the speed tape stops at 30 kt)
	local alt = simDR_isis_alt
	local spd_ok = ISIS_spd_failed == 0
	local alt_ok = ISIS_alt_failed == 0
	ISIS_spd_bug1, ISIS_spd_bug2, ISIS_spd_bug3, ISIS_spd_bug4 = bug[1], bug[2], bug[3], bug[4]
	ISIS_alt_bug1, ISIS_alt_bug2 = bug[5], bug[6]
	ISIS_spd_bug1_on = (bug_on[1] and spd_ok) and 1 or 0
	ISIS_spd_bug2_on = (bug_on[2] and spd_ok) and 1 or 0
	ISIS_spd_bug3_on = (bug_on[3] and spd_ok) and 1 or 0
	ISIS_spd_bug4_on = (bug_on[4] and spd_ok) and 1 or 0
	ISIS_alt_bug1_on = (bug_on[5] and alt_ok) and 1 or 0
	ISIS_alt_bug2_on = (bug_on[6] and alt_ok) and 1 or 0
	ISIS_spd_bug1_d = math.max(-100, math.min(100, bug[1] - ias))
	ISIS_spd_bug2_d = math.max(-100, math.min(100, bug[2] - ias))
	ISIS_spd_bug3_d = math.max(-100, math.min(100, bug[3] - ias))
	ISIS_spd_bug4_d = math.max(-100, math.min(100, bug[4] - ias))
	ISIS_alt_bug1_d = math.max(-2000, math.min(2000, bug[5] - alt))
	ISIS_alt_bug2_d = math.max(-2000, math.min(2000, bug[6] - alt))
	ISIS_m_spd_bug1_val, ISIS_m_spd_bug2_val, ISIS_m_spd_bug3_val, ISIS_m_spd_bug4_val = val(1), val(2), val(3), val(4)
	ISIS_m_alt_bug1_val, ISIS_m_alt_bug2_val = val(5), val(6)
	ISIS_m_spd_bug1_off, ISIS_m_spd_bug2_off, ISIS_m_spd_bug3_off, ISIS_m_spd_bug4_off = off(1), off(2), off(3), off(4)
	ISIS_m_alt_bug1_off, ISIS_m_alt_bug2_off = off(5), off(6)
end

function after_physics()
	local powered = simDR_isis_dc_ess == 1
	local dt = simDR_isis_frame
	ISIS_powered = powered and 1 or 0
	attitude(powered, dt)
	ISIS_spd_failed = (simDR_isis_asi_fail == 6) and 1 or 0
	ISIS_alt_failed = (simDR_isis_alt_fail == 6) and 1 or 0
	ISIS_metric = 0
	-- brightness: the photo cell (the light outside) plus the crew's shift
	local light = math.max(simDR_isis_light_r, simDR_isis_light_g, simDR_isis_light_b)
	simDR_isis_brightness = math.max(0.05, math.min(1, 0.45 + 0.55 * light + brt_offset))
	if ISIS_std == 1 and simDR_isis_baro ~= STD_INHG then simDR_isis_baro = STD_INHG end
	-- the LS diamonds: a localizer (ILS / LOC, not a VOR) and a glideslope actually received
	local t = simDR_isis_nav1_type
	local loc = (math.floor(t / 8) % 2 == 1) or (math.floor(t / 16) % 2 == 1)
	ISIS_loc_valid = (loc and simDR_isis_hsi_horiz == 1) and 1 or 0
	ISIS_gs_valid = (simDR_isis_hsi_vert == 1 and simDR_isis_hsi_gs_flag == 0) and 1 or 0
	bugs(powered, dt)
end

function flight_start()
	ISIS_bugs_pos, ISIS_ls_pos, ISIS_plus_pos, ISIS_minus_pos, ISIS_rst_pos = 0, 0, 0, 0, 0
	ISIS_baro_push_pos = 0
	ISIS_std = 0
	ISIS_ls = 0
	ISIS_bugs_menu, ISIS_bugs_sel = 0, 0
	bug_on = {false, false, false, false, false, false}
	brt_offset = 0
	start_pending = true
end
