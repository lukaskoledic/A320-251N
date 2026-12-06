--[[
*****************************************************************************************
* Script Name :  A333.ckptdoor320.lua
* Process: the cockpit door leaf and its handle (flight deck side)
*
* As on the A320, the door opens into the cockpit, and from the cockpit it can be opened with its handle at any time:
* the CDLS lock (COCKPIT DOOR switch on the pedestal, A333.switches) only keeps the door shut against the cabin. Closed,
* the door latches by itself.
*   laminar/A333/cockpit_door/handle    command: open the door (the handle turns, then the door swings in), or, while it
*                                       is open or opening, close it (it swings shut and latches)
*   laminar/A333/cockpit_door/open_cmd, close_cmd    open / close only
*   laminar/A333/cockpit_door/leaf       0 closed .. 1 open (90 deg; objects/FDOther.obj, cockpit_3d/a320_cockpit.obj click area)
*   laminar/A333/cockpit_door/handle_pos 0 .. 1 (60 deg turn)
*   laminar/A333/cockpit_door/clunk      counts the handle turns and the latching (for the sound)
* The CDLS (A333.switches) reads the leaf: the pedestal OPEN light is on while the door is not shut. (X-Plane's own
* door_open_ratio[11] cannot be driven from here: X-Plane sets it every frame.)
*****************************************************************************************
--]]

local HANDLE_TIME = 0.35		-- s, the handle's turn
local SWING_TIME = 2.2			-- s, closed to fully open (and back)

A320DR_ckd_leaf		= create_dataref("laminar/A333/cockpit_door/leaf", "number")
A320DR_ckd_handle	= create_dataref("laminar/A333/cockpit_door/handle_pos", "number")
A320DR_ckd_clunk	= create_dataref("laminar/A333/cockpit_door/clunk", "number")

local ckd = {target = 0, x = 0, release = false}
-- x: the swing 0 .. 1 (linear in time); the leaf follows it with an ease-in / ease-out

local function ckd_open()
	if ckd.target == 1 then return end
	ckd.target = 1
	if ckd.x <= 0 then						-- latched: turn the handle first
		ckd.release = true
		A320DR_ckd_clunk = A320DR_ckd_clunk + 1
	end
end

local function ckd_close()
	ckd.target = 0
	ckd.release = false
end

create_command("laminar/A333/cockpit_door/handle", "COCKPIT DOOR: open / close", function(phase)
	if phase ~= 0 then return end
	if ckd.target == 1 then ckd_close() else ckd_open() end
end)
create_command("laminar/A333/cockpit_door/open_cmd", "COCKPIT DOOR open", function(phase) if phase == 0 then ckd_open() end end)
create_command("laminar/A333/cockpit_door/close_cmd", "COCKPIT DOOR close", function(phase) if phase == 0 then ckd_close() end end)

function after_physics()
	local dt = SIM_PERIOD
	-- handle: turned while the latches are being released, back once the door has swung out a little
	local h = A320DR_ckd_handle
	if ckd.release then
		h = math.min(1, h + dt / HANDLE_TIME)
		if h >= 1 then ckd.release = false end
	elseif ckd.target == 1 and ckd.x < 0.15 then
		h = 1
	else
		h = math.max(0, h - dt / HANDLE_TIME)
	end
	A320DR_ckd_handle = h
	-- the swing starts once the handle is fully turned
	local x = ckd.x
	if ckd.target == 1 and not ckd.release then
		x = math.min(1, x + dt / SWING_TIME)
	elseif ckd.target == 0 and x > 0 then
		x = math.max(0, x - dt / SWING_TIME)
		if x == 0 then A320DR_ckd_clunk = A320DR_ckd_clunk + 1 end	-- latched
	end
	ckd.x = x
	local leaf = 0.5 - 0.5 * math.cos(math.pi * x)
	A320DR_ckd_leaf = leaf
end

function flight_start()
	ckd.target, ckd.x, ckd.release = 0, 0, false
	A320DR_ckd_leaf, A320DR_ckd_handle = 0, 0
end
