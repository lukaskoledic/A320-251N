--[[
*****************************************************************************************
* Program Script Name	:	A333.maint320
*
* A320 maintenance panel (aft overhead, right of the circuit breakers), laminar/A333/maint/*:
*   SVCE INT OVRD (alternate action, white ON): the service interphone jacks work with the
*     main gear not compressed too (svce_int_active); in AUTO only on the ground, 10 s after
*     the gear is compressed.
*   AVIONICS COMPT LT (alternate action, white ON): ON the avionics compartment light is on;
*     AUTO it follows the avionics compartment doors (not modelled: closed).
*   HYD BLUE PUMP OVRD (guarded, ON): the blue electric pump runs on the ground with no engine
*     running, with AC power and the HYD BLUE ELEC PUMP pushbutton in AUTO (A333.switches).
*   HYD LEAK MEASUREMENT VALVES G / B / Y (guarded, normally pushed in = valve open, white OFF
*     released): OFF closes the valve, the system no longer supplies the primary flight
*     controls (the F/CTL page's ailerons, elevators, rudder and THS: A333.systems).
*   APU AUTO EXTING TEST (momentary): on the ground with the APU MASTER SW ON it tests the APU
*     fire warning, auto extinguishing and shutdown: APU FIRE warning (as the fire panel's TEST,
*     A333.fire), the APU shuts down (MASTER SW FAULT, A333.apu); the light (OK) comes on after
*     1 s with the circuits good. Afterwards the APU cannot be started until RESET is pushed.
*   APU AUTO EXTING RESET (momentary): resets the test circuit.
*   ENG FADEC GND PWR 1 / 2 (guarded, ON): on the ground the FADEC is supplied from the aircraft
*     network with the engine shut down (engine data instead of amber XX, A333.eng320) unless
*     the ENG FIRE pushbutton is released.
*   OXYGEN TMR RESET is in A333.switches / A333.annunciators_2.
* Guards: click to open / close (about 0.3 s); a guarded pushbutton works only with its guard
* open. *_pos: 1 while a pushbutton is held (press animation, click sound).
* Lights (laminar/A333/annun/maint/*): state times the annunciator brightness; ANN LT TEST
* lights them all.
*****************************************************************************************
--]]

simDR_mt_on_ground		= find_dataref("sim/flightmodel/failures/onground_any")
simDR_mt_annun_brt		= find_dataref("sim/cockpit2/electrical/instrument_brightness_ratio_manual[15]")
A333DR_mt_ann_lt		= find_dataref("laminar/a333/switches/ann_light_pos")
A333DR_mt_apu_master	= find_dataref("laminar/A333/buttons/APU_master")

local P = "laminar/A333/maint/"
local function dr(name) return create_dataref(P .. name, "number") end
local function lt(name) return create_dataref("laminar/A333/annun/maint/" .. name, "number") end

MT_svce_ovrd		= dr("svce_int_ovrd")
MT_svce_pos			= dr("svce_int_ovrd_pos")
MT_svce_active		= dr("svce_int_active")
MT_avncs			= dr("avncs_lt")
MT_avncs_pos		= dr("avncs_lt_pos")
MT_avncs_on			= dr("avncs_lt_on")
MT_blue_ovrd		= dr("blue_pump_ovrd")
MT_blue_pos			= dr("blue_pump_ovrd_pos")
MT_blue_guard		= dr("blue_pump_ovrd_guard_pos")
MT_leak_g			= dr("leak_g")				-- 1 valve open (normal), 0 OFF
MT_leak_b			= dr("leak_b")
MT_leak_y			= dr("leak_y")
MT_leak_g_pos		= dr("leak_g_pos")
MT_leak_b_pos		= dr("leak_b_pos")
MT_leak_y_pos		= dr("leak_y_pos")
MT_leak_g_guard		= dr("leak_g_guard_pos")
MT_leak_b_guard		= dr("leak_b_guard_pos")
MT_leak_y_guard		= dr("leak_y_guard_pos")
MT_apu_test_pos		= dr("apu_test_pos")
MT_apu_reset_pos	= dr("apu_reset_pos")
MT_apu_test			= dr("apu_test")			-- 1 while the test runs (A333.fire, A333.apu)
MT_apu_reset_req	= dr("apu_reset_needed")	-- 1 after a test until RESET: no APU start (A333.apu)
MT_fadec1			= dr("fadec_gnd_pwr1")
MT_fadec2			= dr("fadec_gnd_pwr2")
MT_fadec1_pos		= dr("fadec_gnd_pwr1_pos")
MT_fadec2_pos		= dr("fadec_gnd_pwr2_pos")
MT_fadec1_guard		= dr("fadec_gnd_pwr1_guard_pos")
MT_fadec2_guard		= dr("fadec_gnd_pwr2_guard_pos")

MT_lt_svce			= lt("svce_on")
MT_lt_avncs			= lt("avncs_on")
MT_lt_blue			= lt("blue_on")
MT_lt_leak_g		= lt("leak_g_off")
MT_lt_leak_b		= lt("leak_b_off")
MT_lt_leak_y		= lt("leak_y_off")
MT_lt_apu_ok		= lt("apu_test_ok")
MT_lt_fadec1		= lt("fadec1_on")
MT_lt_fadec2		= lt("fadec2_on")

MT_leak_g, MT_leak_b, MT_leak_y = 1, 1, 1

local mt = {ground_time = 0, test_time = 0}

-- guards: name -> {get, set, target}; XLua keeps each script's globals in its own environment,
-- so the datarefs are reached through closures, not _G
local GUARD = {
	blue_pump_ovrd = {function() return MT_blue_guard end, function(v) MT_blue_guard = v end},
	leak_g = {function() return MT_leak_g_guard end, function(v) MT_leak_g_guard = v end},
	leak_b = {function() return MT_leak_b_guard end, function(v) MT_leak_b_guard = v end},
	leak_y = {function() return MT_leak_y_guard end, function(v) MT_leak_y_guard = v end},
	fadec_gnd_pwr1 = {function() return MT_fadec1_guard end, function(v) MT_fadec1_guard = v end},
	fadec_gnd_pwr2 = {function() return MT_fadec2_guard end, function(v) MT_fadec2_guard = v end},
}
for name, g in pairs(GUARD) do
	g.target = 0
	create_command(P .. name .. "_guard_toggle", name .. " guard open / close",
		function(phase, duration)
			if phase == 0 then g.target = 1 - g.target end
		end)
end

-- alternate action pushbutton: the state flips on the press; pos 1 while held; a guarded one
-- only with its guard open
local function alt_pb(name, get, set, setpos)
	local g = GUARD[name]
	create_command(P .. name .. "_push", name .. " pushbutton",
		function(phase, duration)
			if g and g[1]() < 0.8 then return end
			if phase == 0 then
				set(1 - get())
				setpos(1)
			elseif phase == 2 then
				setpos(0)
			end
		end)
end

alt_pb("svce_int_ovrd", function() return MT_svce_ovrd end, function(v) MT_svce_ovrd = v end, function(v) MT_svce_pos = v end)
alt_pb("avncs_lt", function() return MT_avncs end, function(v) MT_avncs = v end, function(v) MT_avncs_pos = v end)
alt_pb("blue_pump_ovrd", function() return MT_blue_ovrd end, function(v) MT_blue_ovrd = v end, function(v) MT_blue_pos = v end)
alt_pb("leak_g", function() return MT_leak_g end, function(v) MT_leak_g = v end, function(v) MT_leak_g_pos = v end)
alt_pb("leak_b", function() return MT_leak_b end, function(v) MT_leak_b = v end, function(v) MT_leak_b_pos = v end)
alt_pb("leak_y", function() return MT_leak_y end, function(v) MT_leak_y = v end, function(v) MT_leak_y_pos = v end)
alt_pb("fadec_gnd_pwr1", function() return MT_fadec1 end, function(v) MT_fadec1 = v end, function(v) MT_fadec1_pos = v end)
alt_pb("fadec_gnd_pwr2", function() return MT_fadec2 end, function(v) MT_fadec2 = v end, function(v) MT_fadec2_pos = v end)

create_command(P .. "apu_test_push", "APU AUTO EXTING TEST (hold)",
	function(phase, duration)
		MT_apu_test_pos = (phase == 2) and 0 or 1
	end)
create_command(P .. "apu_reset_push", "APU AUTO EXTING RESET",
	function(phase, duration)
		if phase == 0 then
			MT_apu_reset_pos = 1
			if MT_apu_test == 0 then MT_apu_reset_req = 0 end
		elseif phase == 2 then
			MT_apu_reset_pos = 0
		end
	end)

function after_physics()
	local dt = SIM_PERIOD
	for _, g in pairs(GUARD) do
		local v = g[1]()
		if v < g.target then v = math.min(g.target, v + dt / 0.3) elseif v > g.target then v = math.max(g.target, v - dt / 0.3) end
		g[2](v)
	end

	local ground = simDR_mt_on_ground == 1
	mt.ground_time = ground and (mt.ground_time + dt) or 0
	MT_svce_active = (MT_svce_ovrd == 1 or mt.ground_time >= 10) and 1 or 0
	MT_avncs_on = MT_avncs							-- AUTO: the avionics doors (closed)

	-- APU AUTO EXTING TEST: on the ground, APU MASTER SW ON, while held
	local testing = MT_apu_test_pos == 1 and ground and A333DR_mt_apu_master >= 0.5
	MT_apu_test = testing and 1 or 0
	mt.test_time = testing and (mt.test_time + dt) or 0
	if testing then MT_apu_reset_req = 1 end

	local test = A333DR_mt_ann_lt == 2
	local brt = simDR_mt_annun_brt
	local function light(on) return ((on or test) and 1 or 0) * brt end
	MT_lt_svce = light(MT_svce_ovrd == 1)
	MT_lt_avncs = light(MT_avncs == 1)
	MT_lt_blue = light(MT_blue_ovrd == 1)
	MT_lt_leak_g = light(MT_leak_g == 0)
	MT_lt_leak_b = light(MT_leak_b == 0)
	MT_lt_leak_y = light(MT_leak_y == 0)
	MT_lt_apu_ok = light(testing and mt.test_time >= 1)
	MT_lt_fadec1 = light(MT_fadec1 == 1)
	MT_lt_fadec2 = light(MT_fadec2 == 1)
end
