--[[
*****************************************************************************************
* Program Script Name	:	A333.reading320
*
* READING LT knobs (overhead, aft: captain's left, first officer's right): the knobs turn from OFF to BRT
* (laminar/A333/lights/reading_capt / reading_fo, 0 OFF .. 1 BRT; writable: the knobs' drag / wheel areas in
* Cockpit.obj write them; commands ..._up / _dn step 10 %). They light nothing: the reading lights are left out
* (on request); X-Plane's generic lights [11] / [12] are kept at 0.
*****************************************************************************************
--]]

simDR_rlt_bus		= find_dataref("sim/cockpit2/electrical/bus_volts")
simDR_rlt_generic	= find_dataref("sim/cockpit2/switches/generic_lights_switch")

function RLT_written() end		-- writable: the knobs' drag / wheel areas write them

RLT_capt	= create_dataref("laminar/A333/lights/reading_capt", "number", RLT_written)
RLT_fo		= create_dataref("laminar/A333/lights/reading_fo", "number", RLT_written)

create_command("laminar/A333/lights/reading_capt_up", "Captain READING LT brighter",
	function(phase, duration) if phase == 0 then RLT_capt = math.min(1, RLT_capt + 0.1) end end)
create_command("laminar/A333/lights/reading_capt_dn", "Captain READING LT dimmer",
	function(phase, duration) if phase == 0 then RLT_capt = math.max(0, RLT_capt - 0.1) end end)
create_command("laminar/A333/lights/reading_fo_up", "F/O READING LT brighter",
	function(phase, duration) if phase == 0 then RLT_fo = math.min(1, RLT_fo + 0.1) end end)
create_command("laminar/A333/lights/reading_fo_dn", "F/O READING LT dimmer",
	function(phase, duration) if phase == 0 then RLT_fo = math.max(0, RLT_fo - 0.1) end end)

function after_physics()
	RLT_capt = math.max(0, math.min(1, RLT_capt))
	RLT_fo = math.max(0, math.min(1, RLT_fo))
	simDR_rlt_generic[11] = 0		-- no reading light (on request)
	simDR_rlt_generic[12] = 0
end

function flight_start()
	RLT_capt, RLT_fo = 0, 0
end
