--[[
*****************************************************************************************
* Program Script Name	:	A333.reading320
*
* READING LT knobs (overhead, aft: captain's left, first officer's right): the knobs turn from OFF to BRT
* (laminar/A333/lights/reading_capt / reading_fo, 0 OFF .. 1 BRT; writable: the knobs' drag / wheel areas in
* cockpit_3d/a320_cockpit.obj write them; commands ..._up / _dn step 10 %). They light nothing: the reading lights are left out
* (on request); X-Plane's generic lights [11] / [12] are kept at 0.
* Glareshield underside knobs (on the A320, left to right: sliding table and map holder light captain, glareshield
* integral lighting, FCU displays, sliding table and map holder light F/O): they turn 270 deg with stops
* (laminar/A333/glareshield/table_lt_capt, integ_lt, fcu_disp, table_lt_fo, 0 .. 1; writable: their drag / wheel
* areas in cockpit_3d/a320_cockpit.obj) and do nothing else (on request).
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

-- glareshield underside knobs: no function. X-Plane's drag_rotate maps a whole turn of the mouse onto 0 .. 1, so
-- dragging on past a stop would jump to the other end: a write that jumps more than 0.4 at once is refused.
local TLT_last = {capt = 0, fo = 0, integ = 0, fcu = 0}
function TLT_written()
	for s, last in pairs(TLT_last) do
		local v = math.max(0, math.min(1, TLT_knob[s]))
		if math.abs(v - last) > 0.4 then TLT_knob[s] = last else TLT_knob[s] = v; TLT_last[s] = v end
	end
end
TLT_knob = {}
TLT_knob.capt = create_dataref("laminar/A333/glareshield/table_lt_capt", "number", TLT_written)
TLT_knob.fo = create_dataref("laminar/A333/glareshield/table_lt_fo", "number", TLT_written)
TLT_knob.integ = create_dataref("laminar/A333/glareshield/integ_lt", "number", TLT_written)
TLT_knob.fcu = create_dataref("laminar/A333/glareshield/fcu_disp", "number", TLT_written)

function after_physics()
	RLT_capt = math.max(0, math.min(1, RLT_capt))
	RLT_fo = math.max(0, math.min(1, RLT_fo))
	for k, _ in pairs(TLT_last) do TLT_last[k] = math.max(0, math.min(1, TLT_knob[k])) end
	simDR_rlt_generic[11] = 0		-- no reading light (on request)
	simDR_rlt_generic[12] = 0
end

function flight_start()
	RLT_capt, RLT_fo = 0, 0
	for k, _ in pairs(TLT_last) do TLT_knob[k], TLT_last[k] = 0, 0 end
end
