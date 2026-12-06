--[[
*****************************************************************************************
* Script Name :  A333.dcdu320.lua
* Process: A320 DCDU 1 / 2 (Datalink Control and Display Units, on the pedestal front above the MCDUs)
*
* There is no datalink (CPDLC / ACARS) in this aircraft, so, as on an A320 with no ATC connection, the screens stay
* blank. The keys work as keys: each one goes in while pressed (objects/FDButtons.obj, its legend with it in
* objects/DcduLegends.obj), from a click or from a bound command:
*   laminar/A333/dcdu/<n>/brt, dim                         BRT / DIM rocker (held: the brightness runs up / down)
*   laminar/A333/dcdu/<n>/msg_minus, msg_plus               MSG- / MSG+
*   laminar/A333/dcdu/<n>/pge_minus, pge_plus, print        PGE- / PGE+ / PRINT
*   laminar/A333/dcdu/<n>/lsk_1l, lsk_2l, lsk_1r, lsk_2r    line select keys
* laminar/A333/dcdu/<n>/<key>_pos: 1 while pressed. laminar/A333/dcdu/<n>/brightness: 0.1 .. 1 (BRT / DIM, about
* 3 s end to end). laminar/A333/dcdu/<n>/powered: DCDU 1 on AC ESS, DCDU 2 on AC 2 (X-Plane buses 4 / 2).
*****************************************************************************************
--]]

simDR_dcdu_ac_ess	= find_dataref("sim/cockpit2/electrical/bus_volts[3]")
simDR_dcdu_ac2		= find_dataref("sim/cockpit2/electrical/bus_volts[1]")

local KEYS = {"brt", "dim", "msg_minus", "msg_plus", "pge_minus", "pge_plus", "print", "lsk_1l", "lsk_2l", "lsk_1r", "lsk_2r"}
local BRT_RATE = 0.3			-- per s while BRT / DIM is held

A320DR_dcdu_pos = {}
A320DR_dcdu_brt = {}
A320DR_dcdu_power = {}
local held = {}					-- [n .. key] = true while held (BRT / DIM)
A320CMD_dcdu = {}

for n = 1, 2 do
	A320DR_dcdu_brt[n] = create_dataref("laminar/A333/dcdu/" .. n .. "/brightness", "number")
	A320DR_dcdu_power[n] = create_dataref("laminar/A333/dcdu/" .. n .. "/powered", "number")
	for _, key in ipairs(KEYS) do
		local id = n .. key
		A320DR_dcdu_pos[id] = create_dataref("laminar/A333/dcdu/" .. n .. "/" .. key .. "_pos", "number")
		A320CMD_dcdu[id] = create_command("laminar/A333/dcdu/" .. n .. "/" .. key, "DCDU " .. n .. " " .. key, function(phase)
			if phase == 0 then
				A320DR_dcdu_pos[id] = 1
				held[id] = true
			elseif phase == 2 then
				A320DR_dcdu_pos[id] = 0
				held[id] = false
			end
		end)
	end
end

function flight_start()
	for n = 1, 2 do A320DR_dcdu_brt[n] = 0.8 end
end

function after_physics()
	for n = 1, 2 do
		local volts = n == 1 and simDR_dcdu_ac_ess or simDR_dcdu_ac2
		A320DR_dcdu_power[n] = volts > 100 and 1 or 0
		local d = 0
		if held[n .. "brt"] then d = d + BRT_RATE * SIM_PERIOD end
		if held[n .. "dim"] then d = d - BRT_RATE * SIM_PERIOD end
		if d ~= 0 then A320DR_dcdu_brt[n] = math.max(0.1, math.min(1, A320DR_dcdu_brt[n] + d)) end
	end
end
