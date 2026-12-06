--[[
*****************************************************************************************
* Program Script Name	:	A333.wheel320
*
* A320 ECAM WHEEL page values (acf group "WHEEL A320", laminar/A333/ecam/wheel320/*), after the
* FlyByWire A32NX documentation (ECAM SD WHEEL):
*   Gear (nose, left, right): green triangles down and locked, red in transit, none up and
*   locked. Doors: green in line closed (locked), amber diagonal in transit, amber vertical
*   open; they open when the gear lever is moved and close once that gear has locked (2 s each way).
*   L/G CTL (amber): the gear lever and the gear position disagree.
*   N/W STEERING (amber) with the A/SKID & N/W STRG switch off or no yellow pressure; Y green /
*   amber with the yellow system. ANTI SKID (amber): switched off or lost (no green and no
*   yellow pressure). NORM BRK (amber) with no green pressure or the anti-skid off, G green /
*   amber with the green system. ALTN BRK (green) when the normal brakes are lost: with yellow
*   pressure "-> ACCU PR", without it "<- ACCU ONLY" (the brake accumulator); amber ALTN BRK and
*   ACCU PR with no yellow pressure and the accumulator empty (about 7 full brake
*   applications after the yellow pressure is lost).
*   AUTO BRK (green) and LO / MED / MAX while armed; it flashes for 10 s after a disengagement.
*   Brakes 1-4 (°C, X-Plane's left / right brake temperatures, A333.systems): amber above
*   300 °C; the arc above the hottest brake green above 100 °C, amber above 300 °C.
* Values: code datarefs colour * 10 + integer digits (1 green, 2 amber).
*****************************************************************************************
--]]

simDR_w320_deploy		= find_dataref("sim/flightmodel2/gear/deploy_ratio")
simDR_w320_handle		= find_dataref("sim/cockpit2/controls/gear_handle_down")
simDR_w320_nws			= find_dataref("sim/cockpit2/controls/nosewheel_steer_on")
simDR_w320_abs			= find_dataref("sim/aircraft/gear/acf_has_abs")
simDR_w320_green		= find_dataref("sim/cockpit2/hydraulics/indicators/hydraulic_pressure_1")
simDR_w320_yellow		= find_dataref("sim/cockpit2/hydraulics/indicators/hydraulic_pressure_2")
simDR_w320_autobrake	= find_dataref("laminar/A333/autobrake/level")		-- A333.autobrk320 (X-Plane's autobrake is kept off)
simDR_w320_brake_l		= find_dataref("sim/cockpit2/controls/left_brake_ratio")
simDR_w320_brake_r		= find_dataref("sim/cockpit2/controls/right_brake_ratio")
simDR_w320_park			= find_dataref("sim/cockpit2/controls/parking_brake_ratio")
A333DR_w320_temp1		= find_dataref("laminar/A333/ecam/wheel/brake_temp_1")
A333DR_w320_temp2		= find_dataref("laminar/A333/ecam/wheel/brake_temp_2")
A333DR_w320_temp3		= find_dataref("laminar/A333/ecam/wheel/brake_temp_3")
A333DR_w320_temp4		= find_dataref("laminar/A333/ecam/wheel/brake_temp_4")

local P = "laminar/A333/ecam/wheel320/"
local function dr(name) return create_dataref(P .. name, "number") end
W320_gear_n		= dr("gear_n")
W320_gear_l		= dr("gear_l")
W320_gear_r		= dr("gear_r")
W320_door_n		= dr("door_n")
W320_door_l		= dr("door_l")
W320_door_r		= dr("door_r")
W320_lgctl		= dr("lgctl")
W320_anti_skid	= dr("anti_skid")
W320_nws		= dr("nws")
W320_nws_y		= dr("nws_y")
W320_norm		= dr("norm")
W320_norm_g		= dr("norm_g")
W320_altn		= dr("altn")
W320_accu		= dr("accu")
W320_autobrk	= dr("autobrk")
W320_ab_level	= dr("ab_level")
W320_temp		= create_dataref(P .. "temp", "array[4]")
W320_temp_c		= create_dataref(P .. "temp_c", "array[4]")
W320_arc		= create_dataref(P .. "arc", "array[4]")

local HYD_LO = 1450
local DOOR_T = 2
local st = {now = 0, doors = {}, accu = 7, brake_was = false, ab_was = nil, ab_flash = 0}

local function code(c, v)
	if c == 0 then return 0 end
	return c * 10 + math.max(1, string.len(tostring(math.floor(math.abs(v) + 0.5))))
end

-- doors: open (2) before and while the gear moves, closed (0) once it is locked; 1 in transit
local function door(i, ratio, down)
	local d = st.doors[i] or {pos = 0, target = 0}
	local locked = (down and ratio >= 0.999) or (not down and ratio <= 0.001)
	d.target = locked and 0 or 1
	local step = SIM_PERIOD / DOOR_T
	if d.target > d.pos then d.pos = math.min(1, d.pos + step) elseif d.target < d.pos then d.pos = math.max(0, d.pos - step) end
	st.doors[i] = d
	if d.pos <= 0 then return 0 elseif d.pos >= 1 then return 2 end
	return 1
end

local function gear(ratio)
	if ratio >= 0.999 then return 1 elseif ratio > 0.001 then return 2 end
	return 0
end

function A320_wheel320_run()
	st.now = st.now + SIM_PERIOD
	local r = {simDR_w320_deploy[0], simDR_w320_deploy[1], simDR_w320_deploy[2]}
	W320_gear_n, W320_gear_l, W320_gear_r = gear(r[1]), gear(r[2]), gear(r[3])
	local down = simDR_w320_handle == 1
	W320_door_n, W320_door_l, W320_door_r = door(1, r[1], down), door(2, r[2], down), door(3, r[3], down)
	local all_down = r[1] >= 0.999 and r[2] >= 0.999 and r[3] >= 0.999
	local all_up = r[1] <= 0.001 and r[2] <= 0.001 and r[3] <= 0.001
	W320_lgctl = ((down and not all_down) or (not down and not all_up)) and 1 or 0

	-- hydraulics, steering and brakes
	local green_ok = simDR_w320_green >= HYD_LO
	local yellow_ok = simDR_w320_yellow >= HYD_LO
	local switch_on = simDR_w320_nws == 1
	local skid_ok = simDR_w320_abs == 1 and switch_on and (green_ok or yellow_ok)
	W320_anti_skid = skid_ok and 0 or 2
	W320_nws = (switch_on and yellow_ok) and 0 or 2
	W320_nws_y = W320_nws == 0 and 0 or (yellow_ok and 1 or 2)
	local norm_ok = green_ok and switch_on
	W320_norm = norm_ok and 0 or 2
	W320_norm_g = norm_ok and 0 or (green_ok and 1 or 2)
	-- brake accumulator: recharged by the yellow system, a few applications without it
	local braking = simDR_w320_brake_l > 0.3 or simDR_w320_brake_r > 0.3 or simDR_w320_park > 0.3
	if yellow_ok then st.accu = 7
	elseif braking and not st.brake_was and not norm_ok then st.accu = math.max(0, st.accu - 1) end
	st.brake_was = braking
	if norm_ok then
		W320_altn, W320_accu = 0, 0
	elseif yellow_ok then
		W320_altn, W320_accu = 1, 1
	elseif st.accu > 0 then
		W320_altn, W320_accu = 1, 2
	else
		W320_altn, W320_accu = 2, 3
	end

	-- auto brake: 4 LO, 5 MED, 0 MAX, 1 OFF
	local ab = simDR_w320_autobrake
	local level = (ab == 4 and 1) or (ab == 5 and 2) or (ab == 0 and 3) or 0
	if level == 0 and st.ab_was ~= nil and st.ab_was ~= 0 then st.ab_flash = 10 end
	st.ab_was = level
	if level > 0 then st.ab_flash = 0 end
	st.ab_flash = math.max(0, st.ab_flash - SIM_PERIOD)
	if level > 0 then
		W320_autobrk = 1
	elseif st.ab_flash > 0 then
		W320_autobrk = ((st.now % 1.0) < 0.6) and 1 or 0
	else
		W320_autobrk = 0
	end
	W320_ab_level = level

	-- brake temperatures and the hot brake arcs
	local t = {A333DR_w320_temp1, A333DR_w320_temp2, A333DR_w320_temp3, A333DR_w320_temp4}
	local hot, hottest = -1000, 1
	for k = 1, 4 do if t[k] > hot then hot, hottest = t[k], k end end
	for k = 1, 4 do
		local v = math.floor(t[k] / 5 + 0.5) * 5
		W320_temp[k - 1] = v
		W320_temp_c[k - 1] = code(t[k] > 300 and 2 or 1, v)
		if t[k] > 300 then W320_arc[k - 1] = 2
		elseif k == hottest and hot > 100 then W320_arc[k - 1] = 1
		else W320_arc[k - 1] = 0 end
	end
end

function after_physics()
	A320_wheel320_run()
end
