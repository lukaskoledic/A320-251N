--[[
*****************************************************************************************
* Program Script Name	:	A333.wxr320
*
* The weather radar control panel (pedestal, captain's side; Collins Multiscan) and the radar it works (X-Plane's,
* both NDs; whether an ND shows it: A333.switches, from SYS, TERR ON ND and the ND mode).
*  - SYS 1 / OFF / 2 (A333.switches' laminar/A333/switches/weather_radar_pos -1 / 0 / 1): transceiver 1 (AC 1) or 2
*    (AC 2) transmits; OFF, an unpowered transceiver or X-Plane's weather radar failure: standby, no picture.
*  - MODE: laminar/A333/wxr/mode 0 WX, 1 WX+T, 2 TURB, 3 MAP (laminar/A333/wxr/mode_cw / _ccw).
*  - GAIN: laminar/A333/wxr/gain_knob 0 (MIN) .. 1 (MAX), the knob's travel, its marks (from the panel, degrees
*    clockwise from 12 o'clock) MIN -124, -12 dB -92, -9 -61, -6 -36, -3 -10, CAL +17, +4 +41, +8 +61, +12 +89, MAX +120.
*    CAL is X-Plane's calibrated gain (1.0); the dB marks 1 + dB / 16 round it, MIN 0 and MAX 2 at the stops
*    (laminar/A333/wxr/gain_db). The knob rests in the CAL detent when let go within 4 deg of it.
*  - TILT: laminar/A333/wxr/tilt_knob 0 .. 1, the knob's travel from DN 15 (-223 deg) to UP 15 (+45); 0 at -89, 1 deg
*    each 16 deg up to 5, then 1 deg each 5.4 deg; laminar/A333/wxr/tilt_deg the tilt it reads. Used with MULTISCAN MAN.
*  - MULTISCAN AUTO: two beams combined, the tilt automatic (the TILT knob unused); MAN: the TILT knob's tilt.
*  - GCS (the "CCS" lever) AUTO: ground clutter suppressed, with MULTISCAN AUTO only (with MAN the ground returns stay).
*  - PWS AUTO: predictive windshear (X-Plane's take-off and approach scans) with the radar transmitting (SYS 1 or 2);
*    its W/S AHEAD alerts: the A333.gpws aurals and the PFD message (A320.acf).
* The toggles: laminar/A333/wxr/multiscan, ccs, pws (0 left, 1 right; laminar/A333/wxr/<name>_left / _right).
*****************************************************************************************
--]]

local P = "laminar/A333/wxr/"

simDR_wxr_mode		= find_dataref("sim/cockpit2/EFIS/EFIS_weather_mode")
simDR_wxr_mode_fo	= find_dataref("sim/cockpit2/EFIS/EFIS_weather_mode_copilot")
simDR_wxr_gain		= find_dataref("sim/cockpit2/EFIS/EFIS_weather_gain")
simDR_wxr_gain_fo	= find_dataref("sim/cockpit2/EFIS/EFIS_weather_gain_copilot")
simDR_wxr_tilt		= find_dataref("sim/cockpit2/EFIS/EFIS_weather_tilt")
simDR_wxr_tilt_fo	= find_dataref("sim/cockpit2/EFIS/EFIS_weather_tilt_copilot")
simDR_wxr_auto		= find_dataref("sim/cockpit2/EFIS/EFIS_weather_auto_tilt")
simDR_wxr_auto_fo	= find_dataref("sim/cockpit2/EFIS/EFIS_weather_auto_tilt_copilot")
simDR_wxr_mscan		= find_dataref("sim/cockpit2/EFIS/EFIS_weather_multiscan")
simDR_wxr_mscan_fo	= find_dataref("sim/cockpit2/EFIS/EFIS_weather_multiscan_copilot")
simDR_wxr_gcs		= find_dataref("sim/cockpit2/EFIS/EFIS_weather_gcs")
simDR_wxr_gcs_fo	= find_dataref("sim/cockpit2/EFIS/EFIS_weather_gcs_copilot")
simDR_wxr_pws		= find_dataref("sim/cockpit2/EFIS/EFIS_weather_pws")
simDR_wxr_stab		= find_dataref("sim/cockpit2/EFIS/EFIS_weather_stab")
simDR_wxr_stab_fo	= find_dataref("sim/cockpit2/EFIS/EFIS_weather_stab_copilot")
simDR_wxr_fail		= find_dataref("sim/operation/failures/rel_wxr_radar")
A333DR_wxr_sys		= find_dataref("laminar/A333/switches/weather_radar_pos")
A320DR_wxr_ac1		= find_dataref("laminar/A333/ecam/elec320/ac1")
A320DR_wxr_ac2		= find_dataref("laminar/A333/ecam/elec320/ac2")
local XP_MODE = {[0] = 2, [1] = 3, [2] = 5, [3] = 4}		-- WX, WX+T, TURB, MAP -> X-Plane's 2 WX, 3 WX+T, 5 TURB, 4 MAP

function WXR_knob_written() end		-- writable: the knobs' drag / wheel areas write them

WXR_gain_knob	= create_dataref(P .. "gain_knob", "number", WXR_knob_written)
WXR_gain_db		= create_dataref(P .. "gain_db", "number")
WXR_tilt_knob	= create_dataref(P .. "tilt_knob", "number", WXR_knob_written)
WXR_tilt_deg	= create_dataref(P .. "tilt_deg", "number")
WXR_mode		= create_dataref(P .. "mode", "number")
WXR_multiscan	= create_dataref(P .. "multiscan", "number")
WXR_ccs			= create_dataref(P .. "ccs", "number")
WXR_pws			= create_dataref(P .. "pws", "number")
WXR_on			= create_dataref(P .. "transmitting", "number")

-- GAIN: the knob's angle (MIN -124 .. MAX +120) and its marks
local GAIN_MIN, GAIN_SPAN = -124, 244
local GAIN_MARKS = {{-124, nil}, {-92, -12}, {-61, -9}, {-36, -6}, {-10, -3}, {17, 0}, {41, 4}, {61, 8}, {89, 12}, {120, nil}}
local GAIN_CAL = (17 - GAIN_MIN) / GAIN_SPAN
local function gain_of(k)
	local a = GAIN_MIN + GAIN_SPAN * k
	if a <= -92 then return 0.25 * (a + 124) / 32, -12 end				-- MIN .. -12 dB: X-Plane 0 .. 0.25
	if a >= 89 then return 1.75 + 0.25 * (a - 89) / 31, 12 end			-- +12 dB .. MAX: 1.75 .. 2
	for i = 2, #GAIN_MARKS - 2 do
		local a0, d0 = GAIN_MARKS[i][1], GAIN_MARKS[i][2]
		local a1, d1 = GAIN_MARKS[i + 1][1], GAIN_MARKS[i + 1][2]
		if a <= a1 then
			local db = d0 + (d1 - d0) * (a - a0) / (a1 - a0)
			return 1 + db / 16, db
		end
	end
	return 1, 0
end

-- TILT: the knob's angle (DN 15 -223 .. UP 15 +45), 0 at -89
local TILT_MIN, TILT_SPAN = -223, 268
local function tilt_of(k)
	local d = TILT_MIN + TILT_SPAN * k + 89
	local s = d >= 0 and 1 or -1
	d = math.abs(d)
	local t = d <= 80 and d / 16 or 5 + (d - 80) / 5.4
	return s * math.min(15, t)
end

function WXR_mode_cw(phase, duration) if phase == 0 then WXR_mode = math.min(3, WXR_mode + 1) end end
function WXR_mode_ccw(phase, duration) if phase == 0 then WXR_mode = math.max(0, WXR_mode - 1) end end
function WXR_multiscan_left(phase, duration) if phase == 0 then WXR_multiscan = 0 end end
function WXR_multiscan_right(phase, duration) if phase == 0 then WXR_multiscan = 1 end end
function WXR_ccs_left(phase, duration) if phase == 0 then WXR_ccs = 0 end end
function WXR_ccs_right(phase, duration) if phase == 0 then WXR_ccs = 1 end end
function WXR_pws_left(phase, duration) if phase == 0 then WXR_pws = 0 end end
function WXR_pws_right(phase, duration) if phase == 0 then WXR_pws = 1 end end

WXR_cmd_mode_cw			= create_command(P .. "mode_cw", "WXR MODE selector clockwise (WX > WX+T > TURB > MAP)", WXR_mode_cw)
WXR_cmd_mode_ccw		= create_command(P .. "mode_ccw", "WXR MODE selector anticlockwise", WXR_mode_ccw)
WXR_cmd_multiscan_left	= create_command(P .. "multiscan_left", "WXR MULTISCAN MAN", WXR_multiscan_left)
WXR_cmd_multiscan_right	= create_command(P .. "multiscan_right", "WXR MULTISCAN AUTO", WXR_multiscan_right)
WXR_cmd_ccs_left		= create_command(P .. "ccs_left", "WXR GCS OFF", WXR_ccs_left)
WXR_cmd_ccs_right		= create_command(P .. "ccs_right", "WXR GCS AUTO", WXR_ccs_right)
WXR_cmd_pws_left		= create_command(P .. "pws_left", "WXR PWS OFF", WXR_pws_left)
WXR_cmd_pws_right		= create_command(P .. "pws_right", "WXR PWS AUTO", WXR_pws_right)

local gain_last = -1
local still = 0

function after_physics()
	-- GAIN: the CAL detent catches the knob once it has stopped within 4 deg of it
	local g = WXR_gain_knob
	if math.abs(g - gain_last) < 1e-6 then still = still + SIM_PERIOD else still = 0 end
	gain_last = g
	if still > 0.15 and math.abs(g - GAIN_CAL) < 4 / GAIN_SPAN and g ~= GAIN_CAL then
		WXR_gain_knob = GAIN_CAL
		gain_last = GAIN_CAL
	end
	local xp_gain, db = gain_of(WXR_gain_knob)
	WXR_gain_db = db
	WXR_tilt_deg = tilt_of(WXR_tilt_knob)

	-- the radar: the selected transceiver powered and not failed
	local sys = A333DR_wxr_sys
	local powered = (sys < -0.5 and A320DR_wxr_ac1 > 0.5) or (sys > 0.5 and A320DR_wxr_ac2 > 0.5)
	local on = powered and simDR_wxr_fail ~= 6
	WXR_on = on and 1 or 0
	local mode = on and (XP_MODE[math.floor(WXR_mode + 0.5)] or 2) or 0
	local auto = WXR_multiscan == 1
	simDR_wxr_mode, simDR_wxr_mode_fo = mode, mode
	simDR_wxr_gain, simDR_wxr_gain_fo = xp_gain, xp_gain
	simDR_wxr_tilt, simDR_wxr_tilt_fo = WXR_tilt_deg, WXR_tilt_deg
	simDR_wxr_mscan, simDR_wxr_mscan_fo = auto and 1 or 0, auto and 1 or 0
	simDR_wxr_auto, simDR_wxr_auto_fo = auto and 1 or 0, auto and 1 or 0
	local gcs = (WXR_ccs == 1 and auto) and 1 or 0			-- GCS AUTO works with MULTISCAN AUTO only
	simDR_wxr_gcs, simDR_wxr_gcs_fo = gcs, gcs
	simDR_wxr_pws = (WXR_pws == 1 and on) and 1 or 0			-- PWS: with the radar transmitting (SYS 1 or 2)
	simDR_wxr_stab, simDR_wxr_stab_fo = 1, 1
end

function flight_start()
	WXR_gain_knob = GAIN_CAL							-- CAL
	WXR_tilt_knob = (-89 + 2 * 16 - TILT_MIN) / TILT_SPAN	-- 2 deg up
	WXR_mode = 0
	WXR_multiscan, WXR_ccs, WXR_pws = 1, 1, 1
end
