--[[
*****************************************************************************************
* Program Script Name	:	A333.cond320
*
* A320 ECAM COND page values (acf group "COND A320", laminar/A333/ecam/cond320/*), after the
* FlyByWire A32NX documentation (ECAM SD COND). Zones 0 CKPT, 1 FWD, 2 AFT (A333.systems: the
* cockpit, forward and aft cabin temperatures, duct temperatures and trim valve needles of its
* zones 1, 2 and 7).
*   Zone temperature green. Duct temperature green, amber above 80 °C.
*   Trim air valves (C .. H) green; amber XX without electrical power (valve position lost).
*   Trim air manifold green with the HOT AIR valve open, amber with it closed.
*   HOT AIR valve: green in line open, green cross line closed with the pushbutton ON, amber
*   cross line with the pushbutton OFF or HOT AIR FAULT (duct overheat), amber in line open
*   with the pushbutton OFF.
*   FAN (amber): a cabin recirculation fan stopped with CAB FANS ON (no power).
*   ALTN MODE / PACK REG: the zone controller is not failed in this model (hidden).
* Values: code datarefs colour * 10 + integer digits (1 green, 2 amber).
*****************************************************************************************
--]]

A333DR_c320_zone1		= find_dataref("laminar/A333/ckpt_temp")
A333DR_c320_zone2		= find_dataref("laminar/A333/cabin_temp_fwd")
A333DR_c320_zone3		= find_dataref("laminar/A333/cabin_temp_aft")
A333DR_c320_duct1		= find_dataref("laminar/A333/ecam/COND/zone1_duct_temp")
A333DR_c320_duct2		= find_dataref("laminar/A333/ecam/COND/zone2_duct_temp")
A333DR_c320_duct3		= find_dataref("laminar/A333/ecam/COND/zone7_duct_temp")
A333DR_c320_trim1		= find_dataref("laminar/A333/ecam/COND/zone1_needle")
A333DR_c320_trim2		= find_dataref("laminar/A333/ecam/COND/zone2_needle")
A333DR_c320_trim3		= find_dataref("laminar/A333/ecam/COND/zone7_needle")
A333DR_c320_hot_valve	= find_dataref("laminar/A333/ecam/COND/hot_air_valve1")
A333DR_c320_hot_pb		= find_dataref("laminar/A333/buttons/hot_air1_pos")
A333DR_c320_hot_fault	= find_dataref("laminar/A333/cond/hot_air_fault")
A333DR_c320_fan_pb		= find_dataref("laminar/A333/buttons/cabin_fan_pos")
A333DR_c320_fan1_off	= find_dataref("laminar/A333/ecam/COND/cabin_fan1_ind")
A333DR_c320_fan2_off	= find_dataref("laminar/A333/ecam/COND/cabin_fan2_ind")
simDR_c320_bus			= find_dataref("sim/cockpit2/electrical/bus_volts")

local P = "laminar/A333/ecam/cond320/"
local function arr(name) return create_dataref(P .. name, "array[3]") end
C320_zone		= arr("zone")
C320_zone_c		= arr("zone_c")
C320_duct		= arr("duct")
C320_duct_c		= arr("duct_c")
C320_trim		= arr("trim")
C320_trim_c		= arr("trim_c")
C320_trim_xx	= arr("trim_xx")
C320_manifold	= create_dataref(P .. "manifold", "number")
C320_hot_air_v	= create_dataref(P .. "hot_air_v", "number")
C320_fan1		= create_dataref(P .. "fan1", "number")
C320_fan2		= create_dataref(P .. "fan2", "number")
C320_zone_ctl	= create_dataref(P .. "zone_ctl", "number")

local function code(c, v)
	if c == 0 then return 0 end
	return c * 10 + math.max(1, string.len(tostring(math.floor(math.abs(v) + 0.5))))
end

function A320_cond320_run()
	local powered = simDR_c320_bus[0] > 20 or simDR_c320_bus[1] > 20
	local zones = {A333DR_c320_zone1, A333DR_c320_zone2, A333DR_c320_zone3}
	local ducts = {A333DR_c320_duct1, A333DR_c320_duct2, A333DR_c320_duct3}
	local trims = {A333DR_c320_trim1, A333DR_c320_trim2, A333DR_c320_trim3}
	for k = 1, 3 do
		local z = math.floor(zones[k] + 0.5)
		local dt = math.floor(ducts[k] + 0.5)
		C320_zone[k - 1] = z
		C320_zone_c[k - 1] = code(1, z)
		C320_duct[k - 1] = dt
		C320_duct_c[k - 1] = code(dt > 80 and 2 or 1, dt)
		C320_trim[k - 1] = trims[k]
		C320_trim_c[k - 1] = powered and 1 or 0
		C320_trim_xx[k - 1] = powered and 0 or 1
	end

	local open = A333DR_c320_hot_valve == 1
	local pb_on = A333DR_c320_hot_pb >= 1
	C320_manifold = open and 0 or 1
	if open then
		C320_hot_air_v = pb_on and 1 or 3
	else
		C320_hot_air_v = (pb_on and A333DR_c320_hot_fault == 0) and 2 or 4
	end
	local fan_on = A333DR_c320_fan_pb >= 1
	C320_fan1 = (fan_on and A333DR_c320_fan1_off == 1) and 1 or 0
	C320_fan2 = (fan_on and A333DR_c320_fan2_off == 1) and 1 or 0
	C320_zone_ctl = 0
end

function after_physics()
	A320_cond320_run()
end
