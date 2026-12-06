--[[
*****************************************************************************************
* Script Name :  A333.footrest320.lua
* Process: the pilots' footrests under the main instrument panel
*
* Each pilot's footrest has two side frames (left / right as seen from the seat), each folding out on its own about
* its forward end, the aft end swinging down 35 deg towards the feet (objects/FDOther.obj; a click area on each frame
* in cockpit_3d/a320_cockpit.obj), and folding back up when stowed. No sound.
*   laminar/A333/footrest/<frame>_toggle, _out, _stow   one frame (<frame> capt_l, capt_r, fo_l, fo_r)
*   laminar/A333/footrest/<side>_toggle, _out, _stow    both frames of a pilot (<side> capt, fo)
*   laminar/A333/footrest/<frame>_pos                   0 stowed .. 1 folded out (about 0.6 s, eased)
*   laminar/A333/footrest/<frame>_target                0 / 1
*
* The sliding tables, stowed in the slot under the main panel above the footrests: a click slides one out towards
* the pilot along its own plane (0.25 m; the rail, the centre handle and the end hinges with it), the top then levels
* on the end hinges (14 deg, its forward end rising), and last its upper leaf unfolds 180 deg over the hinges towards
* the pilot, lying level beyond them (_pos 0 .. 0.45 slide, 0.45 .. 0.60 level, 0.60 .. 1 unfold; about 2.2 s, eased).
* Another click folds and stows it the same way in reverse. No sound.
*   laminar/A333/table/<side>_toggle, _out, _stow       commands (<side> capt or fo)
*   laminar/A333/table/<side>_pos                       0 stowed .. 0.45 out .. 0.60 level .. 1 unfolded
*****************************************************************************************
--]]

local FRAMES = {"capt_l", "capt_r", "fo_l", "fo_r"}
local PILOTS = {capt = {"capt_l", "capt_r"}, fo = {"fo_l", "fo_r"}}
local NAME = {capt_l = "Captain left", capt_r = "Captain right", fo_l = "F/O left", fo_r = "F/O right"}
local FOLD_TIME = 0.6			-- s, stowed to folded out

A320DR_fr_pos, A320DR_fr_tar = {}, {}
local fr_x = {}				-- the fold 0 .. 1, linear in time; _pos eases it

local function fr_set(frames, how)		-- how: 1 out, 0 stow, -1 toggle
	for _, f in ipairs(frames) do
		if how < 0 then A320DR_fr_tar[f] = 1 - A320DR_fr_tar[f] else A320DR_fr_tar[f] = how end
	end
end

local function fr_commands(id, frames, name)
	create_command("laminar/A333/footrest/" .. id .. "_toggle", name .. " footrest fold out / stow",
		function(phase) if phase == 0 then fr_set(frames, -1) end end)
	create_command("laminar/A333/footrest/" .. id .. "_out", name .. " footrest fold out",
		function(phase) if phase == 0 then fr_set(frames, 1) end end)
	create_command("laminar/A333/footrest/" .. id .. "_stow", name .. " footrest stow",
		function(phase) if phase == 0 then fr_set(frames, 0) end end)
end

for _, f in ipairs(FRAMES) do
	fr_x[f] = 0
	A320DR_fr_pos[f] = create_dataref("laminar/A333/footrest/" .. f .. "_pos", "number")
	A320DR_fr_tar[f] = create_dataref("laminar/A333/footrest/" .. f .. "_target", "number")
	fr_commands(f, {f}, NAME[f])
end
fr_commands("capt", PILOTS.capt, "Captain (both frames)")
fr_commands("fo", PILOTS.fo, "F/O (both frames)")

local TABLE_TIME = 2.2			-- s, stowed to out, level and unfolded
A320DR_table_pos, A320DR_table_tar = {}, {}
local table_x = {capt = 0, fo = 0}
for _, s in ipairs({"capt", "fo"}) do
	local name = s == "capt" and "Captain" or "F/O"
	A320DR_table_pos[s] = create_dataref("laminar/A333/table/" .. s .. "_pos", "number")
	A320DR_table_tar[s] = create_dataref("laminar/A333/table/" .. s .. "_target", "number")
	create_command("laminar/A333/table/" .. s .. "_toggle", name .. " table slide out / stow",
		function(phase) if phase == 0 then A320DR_table_tar[s] = 1 - A320DR_table_tar[s] end end)
	create_command("laminar/A333/table/" .. s .. "_out", name .. " table slide out",
		function(phase) if phase == 0 then A320DR_table_tar[s] = 1 end end)
	create_command("laminar/A333/table/" .. s .. "_stow", name .. " table stow",
		function(phase) if phase == 0 then A320DR_table_tar[s] = 0 end end)
end

function after_physics()
	local step = SIM_PERIOD / FOLD_TIME
	for s, _ in pairs(table_x) do
		local t = A320DR_table_tar[s] > 0.5 and 1 or 0
		local x, st = table_x[s], SIM_PERIOD / TABLE_TIME
		if x < t then x = math.min(t, x + st) elseif x > t then x = math.max(t, x - st) end
		table_x[s] = x
		A320DR_table_pos[s] = 0.5 - 0.5 * math.cos(math.pi * x)
	end
	for _, f in ipairs(FRAMES) do
		local t = A320DR_fr_tar[f] > 0.5 and 1 or 0
		local x = fr_x[f]
		if x < t then x = math.min(t, x + step) elseif x > t then x = math.max(t, x - step) end
		fr_x[f] = x
		A320DR_fr_pos[f] = 0.5 - 0.5 * math.cos(math.pi * x)
	end
end

function flight_start()
	for s, _ in pairs(table_x) do
		table_x[s] = 0
		A320DR_table_pos[s], A320DR_table_tar[s] = 0, 0
	end
	for _, f in ipairs(FRAMES) do
		fr_x[f] = 0
		A320DR_fr_pos[f], A320DR_fr_tar[f] = 0, 0
	end
end
