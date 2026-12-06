--[[
*****************************************************************************************
* Script Name :  A333.crewfan320.lua
* Process: the knob and the rocker switch on each window pillar (captain left, first officer right)
*
* On the A320 these are the pilots' reading light dimmer and its switch. Here they have no function (on request):
* the knob turns and the rocker rocks with its click (a320.snd), nothing else. (They were made a crew fan first.)
* objects/FDOther.obj animates them, cockpit_3d/a320_cockpit.obj has the click areas. The dataref and command names stay "fan":
*   laminar/A333/fan/<side>_speed         knob 0 .. 1 (writable: the knob's drag / wheel area; 270 deg clockwise, with
*                                         stops at both ends)
*   laminar/A333/fan/<side>_on            rocker: 0 / 1 (writable)
*   laminar/A333/fan/<side>_switch_pos    rocker position for the animation (0 .. 1, about 0.1 s)
* Commands: laminar/A333/fan/<side>_switch_on, _switch_off, _switch_toggle, _speed_up, _speed_dn (10 %).
* <side> is capt or fo.
*****************************************************************************************
--]]

local SIDES = {"capt", "fo"}
local SWITCH_TIME = 0.1			-- s, rocker travel

-- The knob has stops at both ends. X-Plane's drag_rotate area maps a full turn of the mouse onto 0 .. 1, so dragging
-- on past a stop would jump the value to the other end (and the knob could be turned round and round): a write that
-- jumps more than 0.4 at once is refused, so the knob stays at the stop until it is dragged back.
local fan_last = {capt = 0, fo = 0}
function FAN_written()			-- writable: the click areas in cockpit_3d/a320_cockpit.obj write them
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

A320DR_fan_speed, A320DR_fan_on, A320DR_fan_pos = {}, {}, {}

for _, s in ipairs(SIDES) do
	local name = s == "capt" and "Captain" or "F/O"
	A320DR_fan_speed[s] = create_dataref("laminar/A333/fan/" .. s .. "_speed", "number", FAN_written)
	A320DR_fan_on[s] = create_dataref("laminar/A333/fan/" .. s .. "_on", "number", FAN_written)
	A320DR_fan_pos[s] = create_dataref("laminar/A333/fan/" .. s .. "_switch_pos", "number")
	create_command("laminar/A333/fan/" .. s .. "_switch_on", name .. " pillar switch up",
		function(phase) if phase == 0 then A320DR_fan_on[s] = 1 end end)
	create_command("laminar/A333/fan/" .. s .. "_switch_off", name .. " pillar switch down",
		function(phase) if phase == 0 then A320DR_fan_on[s] = 0 end end)
	create_command("laminar/A333/fan/" .. s .. "_switch_toggle", name .. " pillar switch up / down",
		function(phase) if phase == 0 then A320DR_fan_on[s] = 1 - A320DR_fan_on[s] end end)
	create_command("laminar/A333/fan/" .. s .. "_speed_up", name .. " pillar knob up",
		function(phase) if phase == 0 then A320DR_fan_speed[s] = math.min(1, A320DR_fan_speed[s] + 0.1) end end)
	create_command("laminar/A333/fan/" .. s .. "_speed_dn", name .. " pillar knob down",
		function(phase) if phase == 0 then A320DR_fan_speed[s] = math.max(0, A320DR_fan_speed[s] - 0.1) end end)
end

local function toward(x, target, step)
	if x < target then return math.min(target, x + step) end
	return math.max(target, x - step)
end

function after_physics()
	for _, s in ipairs(SIDES) do
		local spd = math.max(0, math.min(1, A320DR_fan_speed[s]))
		A320DR_fan_speed[s] = spd
		fan_last[s] = spd				-- the commands (_speed_up / _dn) move it too
		local on = A320DR_fan_on[s] > 0.5 and 1 or 0
		A320DR_fan_on[s] = on
		A320DR_fan_pos[s] = toward(A320DR_fan_pos[s], on, SIM_PERIOD / SWITCH_TIME)
	end
end

function flight_start()
	for _, s in ipairs(SIDES) do
		A320DR_fan_speed[s], A320DR_fan_on[s], A320DR_fan_pos[s] = 0, 0, 0
		fan_last[s] = 0
	end
end
