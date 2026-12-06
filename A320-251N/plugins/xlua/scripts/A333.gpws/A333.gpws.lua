-- *******************************************************************
-- A320 EGPWS (Honeywell MK V / MK VIII basic modes, as on the A320)
-- Started from the Laminar GPWS (Daniela Rodríguez Careri, Laminar Research); the A320's five basic
-- modes rewritten from the Honeywell envelopes:
--   Mode 1  excessive descent rate          SINK RATE / PULL UP
--   Mode 2  excessive terrain closure rate  PULL UP (2A); light only in the landing configuration (2B)
--   Mode 3  altitude loss after T/O or G/A  DON'T SINK
--   Mode 4  unsafe terrain clearance        TOO LOW GEAR / TOO LOW FLAPS / TOO LOW TERRAIN (4A, 4B, 4C)
--   Mode 5  descent below the glideslope    GLIDESLOPE (soft, loud)
-- (no mode 6 BANK ANGLE on the A320; the radio altitude callouts are the FWC's, A333.ecam_fws)
-- Terrain ahead (TAD) stands in X-Plane's own terrain warning (sim/cockpit2/annunciators/GPWS).
--
-- Overhead GPWS panel: SYS OFF inhibits modes 1 to 5 (and the lights), G/S MODE OFF mode 5, FLAP MODE
-- OFF the TOO LOW FLAPS alert, LDG FLAP 3 ON makes CONF 3 the landing configuration (modes 2 and 4),
-- TERR OFF the terrain-ahead warning. FAULT: SYS with the GPWS failed, TERR with the GPWS failed or no IR
-- position in flight; not with the pushbutton OFF.
-- Each pilot's PULL UP / GPWS pushbutton (main panel, outboard): PULL UP (red) on with a mode 1 to 4 or
-- terrain alert, GPWS (amber) with mode 5; a press cancels the GLIDESLOPE alert (until a new, deeper
-- penetration) and on the ground runs the GPWS test (both lights, GLIDESLOPE, PULL UP).
-- The aural alerts repeat while the aircraft is in an envelope; their messages (laminar/gpws/message)
-- use the Laminar A330's ids, the FMOD events are the A330 bank's (a320.snd).
-- *******************************************************************

DR_pull_up_annun = find_dataref("sim/cockpit2/annunciators/GPWS")
DR_rad_alt = find_dataref("sim/cockpit2/gauges/indicators/radio_altimeter_height_ft_pilot")
DR_vario = find_dataref("sim/cockpit2/gauges/indicators/vvi_fpm_pilot")
DR_elevation = find_dataref("sim/flightmodel/position/elevation")
DR_gear_ratio = find_dataref("sim/flightmodel2/gear/deploy_ratio")
DR_airspeed = find_dataref("sim/flightmodel/position/indicated_airspeed2")
DR_on_ground = find_dataref("sim/flightmodel/failures/onground_any")
DR_running_time = find_dataref("sim/time/total_running_time_sec")
DR_frame_time = find_dataref("sim/operation/misc/frame_rate_period")
DR_flap_CONF = find_dataref("laminar/A333/levers320/flap_config")	-- debounced X-Plane flap_config: CONF 3 = 6, FULL = 7
DR_pow_req = find_dataref("sim/flightmodel/engine/ENGN_fadec_pow_req")	-- 3 = TOGA
DR_nav_vert_signal = find_dataref("sim/cockpit2/radios/indicators/nav1_display_vertical")
DR_gs_flag = find_dataref("sim/cockpit2/radios/indicators/nav1_flag_glideslope")
DR_vdef_dots_capt = find_dataref("sim/cockpit2/radios/indicators/nav1_vdef_dots_pilot")	-- negative: below the beam
DR_windshear_ws = find_dataref("sim/cockpit2/annunciators/windshear_warning_systems")

DR_gpws_sys = find_dataref("laminar/A333/buttons/gpws/system_status")
DR_gpws_terr = find_dataref("laminar/A333/buttons/gpws/terrain_status")
DR_gpws_gs = find_dataref("laminar/A333/buttons/gpws/glideslope_status")
DR_gpws_flap = find_dataref("laminar/A333/buttons/gpws/flap_status")
DR_gpws_ldg3 = find_dataref("laminar/A333/buttons/gpws/ldg_flap3_status")
DR_gpws_failed = find_dataref("sim/cockpit/warnings/annunciators/GPWS")		-- X-Plane: "GPWS failed"
DR_gpws_ir_count = find_dataref("laminar/A333/adirs/ir_count")
DR_gpws_sys_fault = create_dataref("laminar/A333/gpws/sys_fault", "number")
DR_gpws_terr_fault = create_dataref("laminar/A333/gpws/terr_fault", "number")

-- the PULL UP (red) and GPWS (amber, mode 5) lights of the pilots' pushbuttons (A333.annunciators_2)
DR_gpws_pull_up_lt = create_dataref("laminar/A333/gpws/pull_up_lt", "number")
DR_gpws_gs_lt = create_dataref("laminar/A333/gpws/gs_lt", "number")
-- the active alert, for the ND / debugging: 0 none, 1 sink rate, 2 pull up, 3 terrain closure, 4 don't sink,
-- 5 too low gear, 6 too low flaps, 7 too low terrain, 8 glideslope, 9 terrain ahead
DR_gpws_mode = create_dataref("laminar/A333/gpws/alert", "number")
DR_gpws_capt_pb_pos = create_dataref("laminar/A333/buttons/gpws/capt_gs_pb_pos", "number")
DR_gpws_fo_pb_pos = create_dataref("laminar/A333/buttons/gpws/fo_gs_pb_pos", "number")

A333DR_fws_aco_5 = find_dataref("laminar/A333/fws/aco_5")
A333DR_fws_aco_10 = find_dataref("laminar/A333/fws/aco_10")
A333DR_fws_aco_20 = find_dataref("laminar/A333/fws/aco_20")
A333DR_fws_aco_30 = find_dataref("laminar/A333/fws/aco_30")
A333DR_fws_aco_40 = find_dataref("laminar/A333/fws/aco_40")
A333DR_fws_aco_50 = find_dataref("laminar/A333/fws/aco_50")
A333DR_fws_aco_100 = find_dataref("laminar/A333/fws/aco_100")
A333DR_fws_aco_200 = find_dataref("laminar/A333/fws/aco_200")
A333DR_fws_aco_300 = find_dataref("laminar/A333/fws/aco_300")
A333DR_fws_aco_400 = find_dataref("laminar/A333/fws/aco_400")
A333DR_fws_aco_500 = find_dataref("laminar/A333/fws/aco_500")
A333DR_fws_aco_1000 = find_dataref("laminar/A333/fws/aco_1000")
A333DR_fws_aco_2000 = find_dataref("laminar/A333/fws/aco_2000")
A333DR_fws_aco_2500 = find_dataref("laminar/A333/fws/aco_2500")
A333DR_fws_aco_2500B = find_dataref("laminar/A333/fws/aco_2500B")
A333DR_fws_aco_10_retard = find_dataref("laminar/A333/fws/aco_10_retard")
A333DR_fws_aco_20_retard= find_dataref("laminar/A333/fws/aco_20_retard")
A333DR_fws_aco_retard = find_dataref("laminar/A333/fws/aco_retard")
A333DR_fws_aco_stall = find_dataref("laminar/A333/fws/aco_stall")
A333DR_fws_aco_windshear = find_dataref("laminar/A333/fws/aco_windshear")
A333DR_fws_aco_speed = find_dataref("laminar/A333/fws/aco_speed")
A333DR_fws_aco_hndrd_abv = find_dataref("laminar/A333/fws/aco_hndrd_abv")
A333DR_fws_aco_minimum = find_dataref("laminar/A333/fws/aco_minimum")

A333DR_fws_aco_priority_left = find_dataref("laminar/A333/fws/aco_priority_left")
A333DR_fws_aco_priority_right = find_dataref("laminar/A333/fws/aco_priority_right")
A333DR_fws_aco_dual_input = find_dataref("laminar/A333/fws/aco_dual_input")

A333DR_fws_aco_ap_off = find_dataref("laminar/A333/fws/aco_ap_off")

A333DR_fws_aco_5_playing = create_dataref("laminar/A333/aco_5_playing", "number")
A333DR_fws_aco_10_playing = create_dataref("laminar/A333/aco_10_playing", "number")
A333DR_fws_aco_20_playing = create_dataref("laminar/A333/aco_20_playing", "number")
A333DR_fws_aco_30_playing = create_dataref("laminar/A333/aco_30_playing", "number")
A333DR_fws_aco_40_playing = create_dataref("laminar/A333/aco_40_playing", "number")
A333DR_fws_aco_50_playing = create_dataref("laminar/A333/aco_50_playing", "number")
A333DR_fws_aco_100_playing = create_dataref("laminar/A333/aco_100_playing", "number")
A333DR_fws_aco_200_playing = create_dataref("laminar/A333/aco_200_playing", "number")
A333DR_fws_aco_300_playing = create_dataref("laminar/A333/aco_300_playing", "number")
A333DR_fws_aco_400_playing = create_dataref("laminar/A333/aco_400_playing", "number")
A333DR_fws_aco_500_playing = create_dataref("laminar/A333/aco_500_playing", "number")
A333DR_fws_aco_500C_playing = create_dataref("laminar/A333/aco_500C_playing", "number")
A333DR_fws_aco_1000_playing = create_dataref("laminar/A333/aco_1000_playing", "number")
A333DR_fws_aco_2000_playing = create_dataref("laminar/A333/aco_2000_playing", "number")
A333DR_fws_aco_2500_playing = create_dataref("laminar/A333/aco_2500_playing", "number")
A333DR_fws_aco_2500B_playing = create_dataref("laminar/A333/aco_2500B_playing", "number")
A333DR_fws_aco_stall_playing = create_dataref("laminar/A333/aco_stall_playing", "number")
A333DR_fws_aco_windshear_playing = create_dataref("laminar/A333/aco_windshear_playing", "number")
A333DR_fws_aco_speed_playing = create_dataref("laminar/A333/aco_speed_playing", "number")
A333DR_fws_aco_hundred_above_playing = create_dataref("laminar/A333/aco_hundred_above_playing", "number")
A333DR_fws_aco_minimum_playing = create_dataref("laminar/A333/aco_minimum_playing", "number")
A333DR_fws_aco_10_retard_playing = create_dataref("laminar/A333/fws/aco_10_retard_playing", "number")
A333DR_fws_aco_20_retard_playing = create_dataref("laminar/A333/fws/aco_20_retard_playing", "number")
A333DR_fws_aco_retard_playing = create_dataref("laminar/A333/fws/aco_retard_playing", "number")

A333DR_fws_aco_priority_left_playing = create_dataref("laminar/A333/aco_priority_left_playing", "number")
A333DR_fws_aco_priority_right_playing = create_dataref("laminar/A333/aco_priority_right_playing", "number")
A333DR_fws_aco_dual_input_playing = create_dataref("laminar/A333/aco_dual_input_playing", "number")

A333DR_fws_aco_ap_off_playing = create_dataref("laminar/A333/fws/aco_ap_off_playing", "number")

DR_gpws_message = create_dataref("laminar/gpws/message", "number")
DR_gpws_message_debug = create_dataref("laminar/gpws/message_debug", "string")

-- *******************************************************************
-- Messages: the id is the priority (lower first) and the value of laminar/gpws/message (A330 ids, the
-- FMOD events in a320.snd). Durations in ms (the A330 bank's).
-- *******************************************************************

local messages
local keys
local max_index
local is_replay_initialized
local last_time
local last_windshear

local function bool2num(b) if b then return 1 else return 0 end end

function bool2logic(bool) return bool2num(bool == true) end

function ternary(condition, ifTrue, ifFalse)
	if condition then return ifTrue else return ifFalse end
end

local function msg(id, duration) return {id = id, is_playing = false, wants_play = false, duration = duration, ended = -100} end

local function initialize()
	messages = {
		[1] = msg('pull_up', 1900),
		[9] = msg('too_low_terrain', 1400),
		[100] = msg('stall', 2400),
		[110] = msg('windshear', 2100),
		[111] = msg('monitor_radar_display', 1700),
		[112] = msg('windshear_ahead', 2600),
		[113] = msg('go_around_windshear_ahead', 2200),
		[120] = msg('speed', 3000),
		[130] = msg('hundred_above', 900),
		[140] = msg('minimums', 720),
		[150] = msg('50ft', 600),
		[160] = msg('5ft', 420),
		[170] = msg('10ft', 650),
		[180] = msg('20ft', 650),
		[190] = msg('30ft', 650),
		[200] = msg('40ft', 650),
		[210] = msg('100ft', 750),
		[220] = msg('200ft', 800),
		[230] = msg('300ft', 800),
		[240] = msg('400ft', 800),
		[250] = msg('500ft', 800),
		[260] = msg('1000ft', 900),
		[270] = msg('2000ft', 900),
		[280] = msg('2500Bft', 1500),
		[290] = msg('2500ft', 1500),
		[300] = msg('10ft_retard', 1300),
		[310] = msg('20ft_retard', 1400),
		[320] = msg('retard', 1400),
		[330] = msg('too_low_flaps', 1800),
		[340] = msg('too_low_gear', 1800),
		[350] = msg('sinkrate', 1800),
		[360] = msg('dont_sink', 2000),
		[370] = msg('glideslope', 2000),
		[375] = msg('glideslope_loud', 1500),
		[400] = msg('priority_left', 1400),
		[410] = msg('priority_right', 1400),
		[420] = msg('dual_input', 1400),
		[430] = msg('ap_off', 1400),
	}
	keys = {}
	for key in pairs(messages) do table.insert(keys, key) end
	table.sort(keys)
	max_index = keys[#keys]
	is_replay_initialized = false
	last_time = 0
	last_windshear = 0
end

local function set_gpws_message()
	local highest_playing = max_index + 1
	local clear_rest = false
	for _, i in ipairs(keys) do
		local cur = messages[i]
		if clear_rest then
			if cur.is_playing then cur.ended = DR_running_time end
			cur.is_playing = false
			cur.wants_play = false
		end
		if cur.is_playing and i < highest_playing then
			highest_playing = i
			clear_rest = true
		end
		if cur.wants_play and highest_playing > i and not cur.is_playing then
			cur.is_playing = true
			cur.wants_play = false
			run_after_time(function()
				if cur.is_playing then
					cur.is_playing = false
					cur.ended = DR_running_time
				end
			end, cur.duration / 1000)
			highest_playing = i
			clear_rest = true
		end
	end
	if messages[highest_playing] ~= nil and messages[highest_playing].is_playing then
		DR_gpws_message = highest_playing
		DR_gpws_message_debug = messages[highest_playing].id
	else
		DR_gpws_message = 0
		DR_gpws_message_debug = "-"
	end
end

local function get_message_by_id(id)
	for _, message in pairs(messages) do
		if message.id == id then return message end
	end
	return nil
end

local function play_message(id, val)
	local message = get_message_by_id(id)
	if message == nil then return end
	if val then
		if not message.is_playing and not message.wants_play then message.wants_play = true end
	else
		message.wants_play = false
		message.is_playing = false
	end
end

-- an aural alert repeated while its condition lasts, with a pause of gap s between the repeats
local function repeat_message(id, active, gap)
	local message = get_message_by_id(id)
	if not active then
		message.wants_play = false			-- a request not yet played is dropped (the playing one finishes)
		return
	end
	if not message.is_playing and not message.wants_play and DR_running_time - message.ended >= gap then
		message.wants_play = true
	end
end

-- *******************************************************************
-- Aircraft state
-- *******************************************************************

local m = math

local function lin(x, x0, y0, x1, y1)			-- linear between two points, held beyond them
	if x <= x0 then return y0 end
	if x >= x1 then return y1 end
	return y0 + (y1 - y0) * (x - x0) / (x1 - x0)
end

local gear_down, flaps_landing, landing_config
local ra, ias, sink
local closure = 0				-- terrain closure rate (ft/min), filtered from the radio altitude
local last_ra = -1
local takeoff_phase = true		-- from the take-off (or a go-around) up to 1500 ft RA: modes 3 and 4C
local max_alt = 0				-- mode 3: highest barometric altitude since the take-off / go-around (ft)
local max_ra = 0				-- mode 4C: highest radio altitude since the take-off (ft)
local alerts = {}				-- active alerts this frame (light and the alert code)

local function basic_modes_on()
	return DR_gpws_sys == 1 and DR_gpws_failed == 0
end

local function update_state()
	gear_down = DR_gear_ratio[0] > 0.99 and DR_gear_ratio[1] > 0.99 and DR_gear_ratio[2] > 0.99
	-- the landing flaps: FULL, CONF 3 with LDG FLAP 3 ON
	flaps_landing = DR_flap_CONF >= 7 or (DR_flap_CONF == 6 and DR_gpws_ldg3 == 1)
	landing_config = gear_down and flaps_landing
	ra = DR_rad_alt
	ias = DR_airspeed
	sink = -DR_vario
	local dt = DR_frame_time
	if dt > 0 then
		if last_ra >= 0 and ra < 2500 then
			local rate = (last_ra - ra) / dt * 60			-- ft/min, positive closing
			rate = m.max(-20000, m.min(20000, rate))		-- a jump of the RA (a building, a cliff) is bounded
			local k = m.min(1, dt / 1.0)					-- 1 s filter
			closure = closure + (rate - closure) * k
		else
			closure = 0
		end
		last_ra = ra
	end
	local alt = DR_elevation * 3.28084
	if DR_on_ground == 1 then
		takeoff_phase = true
		max_alt, max_ra = alt, 0
	else
		if takeoff_phase and ra > 1500 then takeoff_phase = false end
		-- go-around: TOGA below 1500 ft RA
		if not takeoff_phase and ra < 1500 and DR_pow_req[0] == 3 and DR_pow_req[1] == 3 then
			takeoff_phase = true
			max_alt, max_ra = alt, ra
		end
		if alt > max_alt then max_alt = alt end
		if ra > max_ra then max_ra = ra end
	end
end

-- *******************************************************************
-- Mode 1: excessive descent rate (RA 10 .. 2450 ft)
-- SINK RATE: 964 ft/min at 10 ft .. 5007 ft/min at 2450 ft; PULL UP: 1710 ft/min at 10 ft .. 7125 ft/min at 2450 ft
-- *******************************************************************

local function mode_1()
	if not basic_modes_on() or DR_on_ground == 1 or ra < 10 or ra > 2450 then
		repeat_message('sinkrate', false)
		return false
	end
	local pull = sink >= lin(ra, 10, 1710, 2450, 7125)
	local sinkr = not pull and sink >= lin(ra, 10, 964, 2450, 5007)
	if pull then alerts.pull_up = true; alerts.code = 2 end
	if sinkr then alerts.pull_up = true; alerts.code = alerts.code or 1 end
	repeat_message('sinkrate', sinkr, 0.6)
	return pull
end

-- *******************************************************************
-- Mode 2: excessive terrain closure rate
-- 2A (flaps not in the landing configuration): from 2000 ft/min at 30 ft to the upper limit at 5600 ft/min; the
-- upper limit 1650 ft, rising to 2450 ft from 220 to 310 kt. PULL UP (the TERRAIN TERRAIN preface is not in the
-- sound bank). 2B (landing flaps): 30 .. 789 ft, 2000 .. 3000 ft/min; PULL UP with the gear up, otherwise the
-- light only (its TERRAIN aural is not in the bank). Not in the first part of the take-off phase (below 200 ft
-- climbing out).
-- *******************************************************************

local function mode_2()
	if not basic_modes_on() or DR_on_ground == 1 or ra < 30 or ra > 2450 then return false end
	if takeoff_phase and max_ra < 200 then return false end
	local pull, light = false, false
	if not flaps_landing then
		local upper = lin(ias, 220, 1650, 310, 2450)
		if closure >= 2000 and ra < m.min(upper, lin(closure, 2000, 30, 5600, upper)) then pull, light = true, true end
	else
		if closure >= 2000 and ra <= 789 and ra < lin(closure, 2000, 30, 3000, 789) then
			light = true
			pull = not gear_down
		end
	end
	if light then alerts.pull_up = true; alerts.code = alerts.code or 3 end
	return pull
end

-- *******************************************************************
-- Mode 3: altitude loss after take-off / go-around (take-off phase, 30 .. 1500 ft RA): the barometric altitude
-- lost from the highest since the take-off, 10 ft at 30 ft .. 143 ft at 1500 ft. DON'T SINK, until a climb again.
-- *******************************************************************

local function mode_3()
	local active = false
	if basic_modes_on() and DR_on_ground == 0 and takeoff_phase and ra >= 30 and ra <= 1500 then
		local loss = max_alt - DR_elevation * 3.28084
		active = loss >= lin(ra, 30, 10, 1500, 143) and DR_vario <= 0		-- it stops once climbing again
	end
	if active then alerts.pull_up = true; alerts.code = alerts.code or 4 end
	repeat_message('dont_sink', active, 0.6)
end

-- *******************************************************************
-- Mode 4: unsafe terrain clearance (30 .. 1000 ft RA)
-- 4A, gear not down: TOO LOW GEAR below 500 ft under 190 kt; TOO LOW TERRAIN 500 ft at 190 kt .. 1000 ft at 250 kt
-- 4B, gear down, flaps not landing: TOO LOW FLAPS below 245 ft under 159 kt (FLAP MODE ON); TOO LOW TERRAIN 245 ft
--     at 159 kt .. 1000 ft at 250 kt
-- 4C, take-off phase, gear or flaps not landing: TOO LOW TERRAIN below 75 % of the highest RA since the take-off
--     (the clearance at most 500 ft under 190 kt, 1000 ft at 250 kt)
-- *******************************************************************

local function mode_4()
	local gear, flaps, terrain = false, false, false
	if basic_modes_on() and DR_on_ground == 0 and ra >= 30 and ra <= 1000 and not landing_config then
		if takeoff_phase then
			local mtc = m.min(0.75 * max_ra, lin(ias, 190, 500, 250, 1000))
			terrain = ra < mtc
		elseif not gear_down then
			if ias < 190 then gear = ra < 500
			else terrain = ra < lin(ias, 190, 500, 250, 1000) end
		else
			if ias < 159 then flaps = ra < 245 and DR_gpws_flap == 1
			else terrain = ra < lin(ias, 159, 245, 250, 1000) end
		end
	end
	if gear then alerts.pull_up = true; alerts.code = alerts.code or 5 end
	if flaps then alerts.pull_up = true; alerts.code = alerts.code or 6 end
	if terrain then alerts.pull_up = true; alerts.code = alerts.code or 7 end
	repeat_message('too_low_gear', gear, 0.6)
	repeat_message('too_low_flaps', flaps, 0.6)
	return terrain
end

-- *******************************************************************
-- Mode 5: descent below the glideslope (ILS glideslope received, gear down, 30 .. 1000 ft RA, G/S MODE ON)
-- soft: 1.3 dot below from 1000 down to 150 ft, widening to 3 dots at 30 ft; loud: below 350 ft, 2 dots, widening
-- to 3.3 dots at 30 ft. The repeats come faster as the deviation grows and the aircraft gets lower. The GPWS
-- (G/S) pushbutton cancels it until a new, deeper penetration (soft -> loud) or the alert ends.
-- X-Plane's deflection stops at 2.5 dots (the A330 script's scale: 2.5 -> 4 dots).
-- *******************************************************************

local mode5_canx = 0
local gs_pb_pressed = false

local function mode_5()
	local mode5 = 0
	local dots = 0
	if basic_modes_on() and DR_gpws_gs == 1 and DR_on_ground == 0 and not takeoff_phase
		and DR_nav_vert_signal == 1 and DR_gs_flag == 0 and gear_down and ra >= 30 and ra <= 1000 then
		dots = lin(-DR_vdef_dots_capt, 0, 0, 2.5, 4.0)
		if ra <= 350 and dots >= lin(ra, 30, 3.3, 150, 2.0) then
			mode5 = 2
		elseif dots >= lin(ra, 30, 3.0, 150, 1.3) then
			mode5 = 1
		end
	end
	if gs_pb_pressed and mode5 > 0 and mode5_canx == 0 then mode5_canx = mode5 end
	if mode5 > 0 then
		if mode5_canx > 0 and mode5 <= mode5_canx then mode5 = 0 end
	else
		mode5_canx = 0
	end
	-- the repeat interval: 3 s at the edge of the envelope, down to 0.3 s deep in it and low
	local gap = lin(dots - 1.3, 0, 3.0, 2.0, 0.6) * lin(ra, 100, 0.5, 1000, 1.0)
	repeat_message('glideslope', mode5 == 1, gap)
	repeat_message('glideslope_loud', mode5 == 2, m.max(0.3, gap * 0.5))
	if mode5 > 0 then alerts.gs = true; alerts.code = alerts.code or 8 end
end

-- *******************************************************************
-- Terrain ahead (TAD stand-in): X-Plane's own terrain warning, TERR ON, in flight, not on a landing approach
-- *******************************************************************

local function terrain_ahead()
	if DR_gpws_terr == 1 and DR_gpws_failed == 0 and DR_on_ground == 0 and DR_pull_up_annun == 1
		and DR_vario < 0 and not (landing_config and ra < 1000) then
		alerts.pull_up = true; alerts.code = alerts.code or 9
		return true
	end
	return false
end

-- *******************************************************************
-- GPWS test (a pilot's GPWS pushbutton pressed on the ground): both lights, GLIDESLOPE, PULL UP
-- *******************************************************************

local test_t = -1

local function gpws_test()
	if test_t < 0 then return end
	local t = DR_running_time - test_t
	alerts.pull_up = true; alerts.gs = true
	if t > 0.3 and t < 0.4 then play_message('glideslope', true) end
	if t > 2.6 and t < 2.7 then play_message('pull_up', true) end
	if t > 4.8 or DR_on_ground == 0 or not basic_modes_on() then test_t = -1 end
end

function A333_gpws_pb_handler(side)
	return function(phase, duration)
		if phase == 0 then
			if side == 1 then DR_gpws_capt_pb_pos = 1 else DR_gpws_fo_pb_pos = 1 end
			gs_pb_pressed = true
			if DR_on_ground == 1 and basic_modes_on() and test_t < 0 then test_t = DR_running_time end
		elseif phase == 2 then
			if side == 1 then DR_gpws_capt_pb_pos = 0 else DR_gpws_fo_pb_pos = 0 end
		end
	end
end

A333CMD_gpws_capt_pb = create_command("laminar/A333/buttons/gpws/capt_gs_pb", "CAPT GPWS / G/S pushbutton (cancel GLIDESLOPE, test)", A333_gpws_pb_handler(1))
A333CMD_gpws_fo_pb = create_command("laminar/A333/buttons/gpws/fo_gs_pb", "F/O GPWS / G/S pushbutton (cancel GLIDESLOPE, test)", A333_gpws_pb_handler(2))

-- *******************************************************************
-- Airbus aural alerts (FWC) through the same priority queue
-- *******************************************************************

local function predictive_windshear()
	-- the X-Plane code stays set for a while: an alert only when it changes
	if DR_windshear_ws ~= last_windshear then
		last_windshear = DR_windshear_ws
		if DR_windshear_ws == 2 then play_message('monitor_radar_display', true) end
		if DR_windshear_ws == 3 then play_message('windshear_ahead', true) end
		if DR_windshear_ws == 4 then play_message('go_around_windshear_ahead', true) end
	end
end

local function airbus_overrides()
	if A333DR_fws_aco_stall == 1 then play_message('stall', true) end
	if A333DR_fws_aco_windshear == 1 then play_message('windshear', true) end
	if A333DR_fws_aco_speed == 1 then play_message('speed', true) end
	if A333DR_fws_aco_hndrd_abv == 1 then play_message('hundred_above', true) end
	if A333DR_fws_aco_minimum == 1 then play_message('minimums', true) end

	if A333DR_fws_aco_50 == 1 then play_message('50ft', true) end
	if A333DR_fws_aco_5 == 1 then play_message('5ft', true) end
	if A333DR_fws_aco_10 == 1 then play_message('10ft', true) end
	if A333DR_fws_aco_20 == 1 then play_message('20ft', true) end
	if A333DR_fws_aco_30 == 1 then play_message('30ft', true) end
	if A333DR_fws_aco_40 == 1 then play_message('40ft', true) end
	if A333DR_fws_aco_100 == 1 then play_message('100ft', true) end
	if A333DR_fws_aco_200 == 1 then play_message('200ft', true) end
	if A333DR_fws_aco_300 == 1 then play_message('300ft', true) end
	if A333DR_fws_aco_400 == 1 then play_message('400ft', true) end
	if A333DR_fws_aco_500 == 1 then play_message('500ft', true) end
	if A333DR_fws_aco_1000 == 1 then play_message('1000ft', true) end
	if A333DR_fws_aco_2000 == 1 then play_message('2000ft', true) end
	if A333DR_fws_aco_2500B == 1 then play_message('2500Bft', true) end
	if A333DR_fws_aco_2500 == 1 then play_message('2500ft', true) end

	if A333DR_fws_aco_10_retard == 1 then play_message('10ft_retard', true) end
	if A333DR_fws_aco_20_retard == 1 then play_message('20ft_retard', true) end
	if A333DR_fws_aco_retard == 1 then play_message('retard', true) end

	if A333DR_fws_aco_priority_left == 1 then play_message('priority_left', true) end
	if A333DR_fws_aco_priority_right == 1 then play_message('priority_right', true) end
	if A333DR_fws_aco_dual_input == 1 then play_message('dual_input', true) end

	A333DR_fws_aco_stall_playing = bool2num(messages[100].is_playing)
	A333DR_fws_aco_windshear_playing = bool2num(messages[110].is_playing)
	A333DR_fws_aco_speed_playing = bool2num(messages[120].is_playing)
	A333DR_fws_aco_hundred_above_playing = bool2num(messages[130].is_playing)
	A333DR_fws_aco_minimum_playing = bool2num(messages[140].is_playing)

	A333DR_fws_aco_50_playing = bool2num(messages[150].is_playing)
	A333DR_fws_aco_5_playing = bool2num(messages[160].is_playing)
	A333DR_fws_aco_10_playing = bool2num(messages[170].is_playing)
	A333DR_fws_aco_20_playing = bool2num(messages[180].is_playing)
	A333DR_fws_aco_30_playing = bool2num(messages[190].is_playing)
	A333DR_fws_aco_40_playing = bool2num(messages[200].is_playing)
	A333DR_fws_aco_100_playing = bool2num(messages[210].is_playing)
	A333DR_fws_aco_200_playing = bool2num(messages[220].is_playing)
	A333DR_fws_aco_300_playing = bool2num(messages[230].is_playing)
	A333DR_fws_aco_400_playing = bool2num(messages[240].is_playing)
	A333DR_fws_aco_500_playing = bool2num(messages[250].is_playing)
	A333DR_fws_aco_1000_playing = bool2num(messages[260].is_playing)
	A333DR_fws_aco_2000_playing = bool2num(messages[270].is_playing)
	A333DR_fws_aco_2500B_playing = bool2num(messages[280].is_playing)
	A333DR_fws_aco_2500_playing = bool2num(messages[290].is_playing)

	A333DR_fws_aco_10_retard_playing = bool2num(messages[300].is_playing)
	A333DR_fws_aco_20_retard_playing = bool2num(messages[310].is_playing)
	A333DR_fws_aco_retard_playing = bool2num(messages[320].is_playing)

	A333DR_fws_aco_priority_left_playing = bool2num(messages[400].is_playing)
	A333DR_fws_aco_priority_right_playing = bool2num(messages[410].is_playing)
	A333DR_fws_aco_dual_input_playing = bool2num(messages[420].is_playing)
end

local function gpws_panel()
	DR_gpws_sys_fault = (DR_gpws_sys == 1 and DR_gpws_failed == 1) and 1 or 0
	DR_gpws_terr_fault = (DR_gpws_terr == 1 and (DR_gpws_failed == 1 or (DR_on_ground == 0 and DR_gpws_ir_count == 0))) and 1 or 0
end

local function save_current_time()
	last_time = DR_running_time
end

-- reset on replay (also when the playhead goes back in time)
local function update_replay_status()
	if IN_REPLAY == 1 or last_time > DR_running_time then
		if not is_replay_initialized then
			initialize()
			is_replay_initialized = true
		end
	else
		is_replay_initialized = false
	end
end

-- *******************************************************************
-- Hooks
-- *******************************************************************

local function update_datarefs()
	alerts = {}
	gpws_panel()
	update_state()
	local pull = mode_1()
	pull = mode_2() or pull
	pull = terrain_ahead() or pull
	repeat_message('pull_up', pull, 0.4)
	mode_3()
	local terrain = mode_4()
	repeat_message('too_low_terrain', terrain and not pull, 0.6)
	mode_5()
	gpws_test()
	gs_pb_pressed = false
	predictive_windshear()
	airbus_overrides()
	set_gpws_message()
	local on = DR_gpws_sys == 1 or test_t >= 0
	DR_gpws_pull_up_lt = bool2num(on and alerts.pull_up == true)
	DR_gpws_gs_lt = bool2num(on and alerts.gs == true)
	DR_gpws_mode = alerts.code or 0
	update_replay_status()
	save_current_time()		-- must always be last
end

function after_physics()
	update_datarefs()
end

function after_replay()
	update_datarefs()
end

function flight_start()
	initialize()
	takeoff_phase = DR_on_ground == 1		-- a flight started in the air is not a take-off
	max_alt = DR_elevation * 3.28084
	max_ra = DR_rad_alt
	last_ra = -1
	closure = 0
	test_t = -1
end

initialize()
