--[[
*****************************************************************************************
* Script Name :  A333.crewfan320.lua
* Process: crew fans on the window pillars (captain left, first officer right)
*
* Each fan has a knurled speed knob and an ON / OFF rocker beside the fan head (objects/FDOther.obj animates them,
* Cockpit.obj has the click areas):
*   laminar/A333/fan/<side>_speed         0 OFF .. 1 MAX (writable: the knob's drag / wheel area; 270 deg clockwise)
*   laminar/A333/fan/<side>_on            rocker: 0 OFF, 1 ON (writable)
*   laminar/A333/fan/<side>_switch_pos    rocker position for the animation (0 OFF .. 1 ON, about 0.1 s)
*   laminar/A333/fan/<side>_rpm           fan speed 0 .. 1 (spins up in about 2 s, runs down in about 4 s)
*   laminar/A333/fan/<side>_running       1 while the fan turns (for the sound)
* Commands: laminar/A333/fan/<side>_switch_on, _switch_off, _switch_toggle, _speed_up, _speed_dn (10 %).
* <side> is capt or fo. Power: captain's fan from AC ESS, F/O's from AC 2 (X-Plane buses 4 / 2).
* The fan runs when the rocker is ON, the knob is out of OFF and its bus is powered.
*****************************************************************************************
--]]

simDR_fan_ac_ess	= find_dataref("sim/cockpit2/electrical/bus_volts[3]")
simDR_fan_ac2		= find_dataref("sim/cockpit2/electrical/bus_volts[1]")

local SIDES = {"capt", "fo"}
local SWITCH_TIME = 0.1			-- s, rocker travel
local SPIN_UP = 2.0				-- s, to full speed
local SPIN_DOWN = 4.0			-- s, from full speed to stop

-- The knob has stops at OFF and MAX. X-Plane's drag_rotate area maps a full turn of the mouse onto 0 .. 1, so dragging
-- on past a stop would jump the value to the other end (and the knob could be turned round and round): a write that
-- jumps more than 0.4 at once is refused, so the knob stays at the stop until it is dragged back.
local fan_last = {capt = 0, fo = 0}
function FAN_written()			-- writable: the click areas in Cockpit.obj write them
	for s, last in pairs(fan_last) do
		local v = math.max(0, math.min(1, A320DR_fan_speed[s]))
		if math.abs(v - last) > 0.4 then
			A320DR_fan_speed[s] = last
		else
			A320DR_fan_speed[s] = v
			fan_last[s] = v
		end
	end
end

A320DR_fan_speed, A320DR_fan_on, A320DR_fan_pos, A320DR_fan_rpm, A320DR_fan_run = {}, {}, {}, {}, {}

for _, s in ipairs(SIDES) do
	local name = s == "capt" and "Captain" or "F/O"
	A320DR_fan_speed[s] = create_dataref("laminar/A333/fan/" .. s .. "_speed", "number", FAN_written)
	A320DR_fan_on[s] = create_dataref("laminar/A333/fan/" .. s .. "_on", "number", FAN_written)
	A320DR_fan_pos[s] = create_dataref("laminar/A333/fan/" .. s .. "_switch_pos", "number")
	A320DR_fan_rpm[s] = create_dataref("laminar/A333/fan/" .. s .. "_rpm", "number")
	A320DR_fan_run[s] = create_dataref("laminar/A333/fan/" .. s .. "_running", "number")
	create_command("laminar/A333/fan/" .. s .. "_switch_on", name .. " FAN ON",
		function(phase) if phase == 0 then A320DR_fan_on[s] = 1 end end)
	create_command("laminar/A333/fan/" .. s .. "_switch_off", name .. " FAN OFF",
		function(phase) if phase == 0 then A320DR_fan_on[s] = 0 end end)
	create_command("laminar/A333/fan/" .. s .. "_switch_toggle", name .. " FAN ON / OFF",
		function(phase) if phase == 0 then A320DR_fan_on[s] = 1 - A320DR_fan_on[s] end end)
	create_command("laminar/A333/fan/" .. s .. "_speed_up", name .. " FAN faster",
		function(phase) if phase == 0 then A320DR_fan_speed[s] = math.min(1, A320DR_fan_speed[s] + 0.1) end end)
	create_command("laminar/A333/fan/" .. s .. "_speed_dn", name .. " FAN slower",
		function(phase) if phase == 0 then A320DR_fan_speed[s] = math.max(0, A320DR_fan_speed[s] - 0.1) end end)
end

local function toward(x, target, step)
	if x < target then return math.min(target, x + step) end
	return math.max(target, x - step)
end

function after_physics()
	local dt = SIM_PERIOD
	for _, s in ipairs(SIDES) do
		local spd = math.max(0, math.min(1, A320DR_fan_speed[s]))
		A320DR_fan_speed[s] = spd
		fan_last[s] = spd				-- the commands (_speed_up / _dn) move it too
		local on = A320DR_fan_on[s] > 0.5 and 1 or 0
		A320DR_fan_on[s] = on
		A320DR_fan_pos[s] = toward(A320DR_fan_pos[s], on, dt / SWITCH_TIME)
		local volts = s == "capt" and simDR_fan_ac_ess or simDR_fan_ac2
		-- OFF is the knob's first few degrees; above it the fan runs from 30 % to full speed
		local target = 0
		if on == 1 and spd > 0.05 and volts > 100 then target = 0.3 + 0.7 * (spd - 0.05) / 0.95 end
		local rpm = A320DR_fan_rpm[s]
		A320DR_fan_rpm[s] = toward(rpm, target, dt / (target > rpm and SPIN_UP or SPIN_DOWN))
		A320DR_fan_run[s] = A320DR_fan_rpm[s] > 0.15 and 1 or 0
	end
end

function flight_start()
	for _, s in ipairs(SIDES) do
		A320DR_fan_speed[s], A320DR_fan_on[s], A320DR_fan_pos[s], A320DR_fan_rpm[s], A320DR_fan_run[s] = 0, 0, 0, 0, 0
		fan_last[s] = 0
	end
end
