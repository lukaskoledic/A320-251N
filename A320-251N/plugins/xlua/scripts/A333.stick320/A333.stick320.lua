--[[
*****************************************************************************************
* Program Script Name	:	A333.stick320
*
* The sidesticks with the mouse: their grips carry a drag area (cockpit_3d/a320_cockpit.obj, ATTR_manip_drag_xy) on
* laminar/A333/sidestick/mouse_roll (left -1 .. right 1) and mouse_fwd (pull -1 .. push 1). While the mouse holds
* the stick out of neutral, its deflection overrides X-Plane's joystick pitch and roll (as a stick would); the
* stick stays where the mouse left it (X-Plane gives no mouse-up to spring it back), so a flight control check
* can hold full deflection. Back near neutral (both within 0.05) it snaps to neutral and gives the joystick back;
* a hardware stick that moves (0.2 from where it was when the mouse took over) takes over at once.
*****************************************************************************************
--]]

local P = "laminar/A333/sidestick/"

simDR_stk_ovr_pitch		= find_dataref("sim/operation/override/override_joystick_pitch")
simDR_stk_ovr_roll		= find_dataref("sim/operation/override/override_joystick_roll")
simDR_stk_joy_pitch		= find_dataref("sim/joystick/yoke_pitch_ratio")
simDR_stk_joy_roll		= find_dataref("sim/joystick/yoke_roll_ratio")
simDR_stk_axis_avail	= find_dataref("sim/joystick/joy_mapped_axis_avail")
simDR_stk_axis_value	= find_dataref("sim/joystick/joy_mapped_axis_value")
local AX_PITCH, AX_ROLL = 1, 2				-- X-Plane's mapped axis types

local active = false
local hw0 = {0, 0}

local function hw(ax)
	if simDR_stk_axis_avail[ax] == 1 then return simDR_stk_axis_value[ax] end
	return nil
end

function STK_mouse_written()
	if not active then
		active = true
		hw0 = {hw(AX_PITCH), hw(AX_ROLL)}		-- (nil until the hardware reports the axis)
	end
end

STK_mouse_roll	= create_dataref(P .. "mouse_roll", "number", STK_mouse_written)
STK_mouse_fwd	= create_dataref(P .. "mouse_fwd", "number", STK_mouse_written)
STK_mouse_on	= create_dataref(P .. "mouse_on", "number")		-- 1 while the mouse flies

local function release()
	active = false
	STK_mouse_roll, STK_mouse_fwd, STK_mouse_on = 0, 0, 0
	simDR_stk_ovr_pitch, simDR_stk_ovr_roll = 0, 0
end

function before_physics()
	if not active then return end
	local r, f = STK_mouse_roll, STK_mouse_fwd
	local hp, hr = hw(AX_PITCH), hw(AX_ROLL)
	hw0[1], hw0[2] = hw0[1] or hp, hw0[2] or hr
	local hw_moved = (hp and math.abs(hp - hw0[1]) > 0.2) or (hr and math.abs(hr - hw0[2]) > 0.2)
	if (math.abs(r) < 0.05 and math.abs(f) < 0.05) or hw_moved then
		release()
		return
	end
	STK_mouse_on = 1
	simDR_stk_ovr_pitch, simDR_stk_ovr_roll = 1, 1
	simDR_stk_joy_roll = math.max(-1, math.min(1, r))
	simDR_stk_joy_pitch = math.max(-1, math.min(1, -f))		-- pushed: nose down
end

function flight_start()
	release()
end

function aircraft_unload()
	simDR_stk_ovr_pitch, simDR_stk_ovr_roll = 0, 0
end
