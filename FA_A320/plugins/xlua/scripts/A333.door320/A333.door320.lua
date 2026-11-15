--[[
*****************************************************************************************
* Program Script Name	:	A333.door320
*
* A320 ECAM DOOR/OXY page values (acf group "DOOR OXY A320", laminar/A333/ecam/door320/*), after
* the FlyByWire A32NX documentation (ECAM SD DOOR):
*   Doors: 0 green box (closed), 1 amber box and amber name (open). X-Plane's door_open_ratio:
*   0 / 1 forward cabin L / R, 2..5 the over-wing emergency exits, 6 / 7 aft cabin L / R,
*   8 forward cargo, 9 aft cargo, 10 bulk; the avionics doors are not modelled (closed).
*   SLIDE (white) at the over-wing exits, whose slides are always armed; hidden while an exit
*   on that side is open (its amber EMER EXIT takes the place).
*   CKPT OXY: the crew bottle pressure (PSI, 10 psi steps) green, pulsing below 1 000 psi,
*   amber below 300 psi; CKPT OXY white, amber with the pressure below 300 psi or the
*   OXYGEN CREW SUPPLY off. REGUL LO PR (amber): low-pressure circuit below 50 psi (no bottle
*   pressure or CREW SUPPLY off).
* Values: code datarefs colour * 10 + integer digits (1 green, 2 amber).
*****************************************************************************************
--]]

simDR_d320_ratio		= find_dataref("sim/flightmodel2/misc/door_open_ratio")
simDR_d320_oxy_psi		= find_dataref("sim/cockpit2/oxygen/indicators/o2_bottle_pressure_psi")
simDR_d320_crew_supply	= find_dataref("sim/cockpit2/oxygen/actuators/o2_valve_on")

local P = "laminar/A333/ecam/door320/"
D320_door		= create_dataref(P .. "door", "array[15]")
D320_oxy_lbl	= create_dataref(P .. "oxy_lbl", "number")
D320_oxy_psi	= create_dataref(P .. "oxy_psi", "number")
D320_oxy_psi_c	= create_dataref(P .. "oxy_psi_c", "number")
D320_regul		= create_dataref(P .. "regul", "number")
D320_slide_l	= create_dataref(P .. "slide_l", "number")
D320_slide_r	= create_dataref(P .. "slide_r", "number")

-- page door order (door_page.py) -> X-Plane door index, -1 not modelled
local DOOR_INDEX = {0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, -1, -1, -1, -1}
local st = {now = 0}

local function code(c, v)
	if c == 0 then return 0 end
	return c * 10 + math.max(1, string.len(tostring(math.floor(math.abs(v) + 0.5))))
end

function A320_door320_run()
	st.now = st.now + SIM_PERIOD
	local pulse = (st.now % 1.0) < 0.6
	for k = 1, #DOOR_INDEX do
		local i = DOOR_INDEX[k]
		D320_door[k - 1] = (i >= 0 and simDR_d320_ratio[i] > 0.01) and 1 or 0
	end
	-- SLIDE (over-wing exits, always armed) gives way to EMER EXIT when one of them is open
	D320_slide_l = (D320_door[2] == 1 or D320_door[4] == 1) and 1 or 0
	D320_slide_r = (D320_door[3] == 1 or D320_door[5] == 1) and 1 or 0

	local psi = simDR_d320_oxy_psi
	local shown = math.floor(psi / 10 + 0.5) * 10
	local supply = simDR_d320_crew_supply == 1
	D320_oxy_psi = shown
	if psi < 300 then
		D320_oxy_psi_c = code(2, shown)
	elseif psi < 1000 and not pulse then
		D320_oxy_psi_c = 0
	else
		D320_oxy_psi_c = code(1, shown)
	end
	D320_oxy_lbl = (psi < 300 or not supply) and 1 or 0
	D320_regul = (not supply or psi < 50) and 1 or 0
end

function after_physics()
	A320_door320_run()
end
