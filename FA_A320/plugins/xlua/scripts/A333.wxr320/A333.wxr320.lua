--[[
*****************************************************************************************
* Program Script Name	:	A333.wxr320
*
* The weather radar control panel (pedestal, captain's side; Collins Multiscan): its controls.
*  - GAIN knob: laminar/A333/wxr/gain_knob 0 (MIN) .. 1 (MAX), the knob's travel; it rests in the CAL detent
*    (12 o'clock, 0.5) when let go within 0.03 of it. Dragged round or the wheel (Cockpit.obj).
*  - MODE selector: laminar/A333/wxr/mode 0 WX, 1 WX+T, 2 TURB, 3 MAP (laminar/A333/wxr/mode_cw / _ccw).
*  - TILT knob: laminar/A333/wxr/tilt_knob 0 .. 1, the knob's travel from DN 15 to UP 15 (its scale is expanded near 0:
*    0 .. 5 deg over 80 deg of turn, 5 .. 15 over 46); laminar/A333/wxr/tilt_deg the tilt it reads.
*  - MULTISCAN MAN / AUTO, CCS OFF / AUTO, PWS OFF / AUTO toggles: laminar/A333/wxr/multiscan, ccs, pws (0 left, 1 right;
*    laminar/A333/wxr/<name>_left / _right).
*  - SYS 1 / OFF / 2: A333.switches' laminar/A333/switches/weather_radar_pos (-1 / 0 / 1).
* The radar's response to them: the next part.
*****************************************************************************************
--]]

local P = "laminar/A333/wxr/"

function WXR_knob_written() end		-- writable: the knobs' drag / wheel areas write them

WXR_gain_knob	= create_dataref(P .. "gain_knob", "number", WXR_knob_written)
WXR_tilt_knob	= create_dataref(P .. "tilt_knob", "number", WXR_knob_written)
WXR_tilt_deg	= create_dataref(P .. "tilt_deg", "number")
WXR_mode		= create_dataref(P .. "mode", "number")
WXR_multiscan	= create_dataref(P .. "multiscan", "number")
WXR_ccs			= create_dataref(P .. "ccs", "number")
WXR_pws			= create_dataref(P .. "pws", "number")

-- the TILT knob's scale (knob travel 0 .. 1 = 254 deg of turn, DN 15 .. UP 15): turn from 0 deg at 9 o'clock
local TILT_SPAN = 254
local function tilt_of(k)
	local a = -218 + TILT_SPAN * k			-- clockwise from 12 o'clock
	local d = a + 90						-- from the 0 mark, + up
	local s = d >= 0 and 1 or -1
	d = math.abs(d)
	local t = d <= 80 and d / 16 or 5 + (d - 80) / 4.6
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
WXR_cmd_ccs_left		= create_command(P .. "ccs_left", "WXR CCS OFF", WXR_ccs_left)
WXR_cmd_ccs_right		= create_command(P .. "ccs_right", "WXR CCS AUTO", WXR_ccs_right)
WXR_cmd_pws_left		= create_command(P .. "pws_left", "WXR PWS OFF", WXR_pws_left)
WXR_cmd_pws_right		= create_command(P .. "pws_right", "WXR PWS AUTO", WXR_pws_right)

local gain_last = -1
local still = 0

function after_physics()
	-- GAIN: the CAL detent catches the knob once it has stopped near it
	local g = WXR_gain_knob
	if math.abs(g - gain_last) < 1e-6 then still = still + SIM_PERIOD else still = 0 end
	gain_last = g
	if still > 0.15 and math.abs(g - 0.5) < 0.03 and g ~= 0.5 then
		WXR_gain_knob = 0.5
		gain_last = 0.5
	end
	WXR_tilt_deg = tilt_of(WXR_tilt_knob)
end

function flight_start()
	WXR_gain_knob = 0.5						-- CAL
	WXR_tilt_knob = (128 + 2 * 16) / TILT_SPAN	-- 2 deg up (0 deg: 128 deg of turn from DN 15)
	WXR_mode = 0
	WXR_multiscan, WXR_ccs, WXR_pws = 1, 1, 1
end
