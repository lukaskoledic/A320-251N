--[[
*****************************************************************************************
* Program Script Name	:	A333.bleed320
*
* A320 ECAM BLEED page (acf group "BLEED A320", laminar/A333/ecam/bleed320/*). Valve symbols:
* 0 hidden, 1 open, 2 closed (green), 3 open, 4 closed (amber: not where it should be),
* 5 in transit (amber).
*   ENG bleed valve: pneumatic, so open only with its engine turning (and X-Plane's valve
*   open: ENG BLEED ON, no APU bleed, no engine start, no fire, no leak); amber closed with
*   ENG BLEED ON and the engine running unless the APU bleed, a start or the FIRE pushbutton
*   closed it. HP valve: open at low engine power (N2 below 80 %) with the bleed valve open.
*   Precooler inlet pressure (PSI): amber at 4 psi or less with the engine running and ENG
*   BLEED ON, or above 57 psi. Precooler outlet temperature (°C): amber above 257 °C, or below 150 °C with the
*   WING ANTI ICE on and that engine supplying.
*   APU bleed valve and APU duct only with the APU MASTER SW ON; amber when it disagrees
*   with the APU BLEED pushbutton (ON with the APU AVAIL).
*   X BLEED: amber in transit or not where the selector (AUTO: open with the APU bleed valve
*   open) commands it.
*   Pack flow control valves (pneumatic: closed without bleed pressure on their side, e.g.
*   ENG 1 BLEED OFF with the X BLEED closed): amber when they disagree with the PACK pushbuttons (not during
*   an engine start, ditching). Pack flow needle and bypass valve needle amber with the pack
*   valve closed (the flow needle then at LO). Compressor outlet temperature amber above 230 °C, pack outlet above 90 °C.
*   RAM AIR inlet: amber when it disagrees with the pushbutton.
*   Wing anti-ice: ANTI ICE and the arrow with the WING pushbutton ON, the arrow green with
*   the valve open, amber with it closed in flight.
*   Engine numbers amber with the engine not running. GND (HP ground connection) on the ground.
* Values: code datarefs colour * 10 + integer digits (1 green, 2 amber) for centred values.
*****************************************************************************************
--]]

simDR_b320_n2			= find_dataref("sim/cockpit2/engine/indicators/N2_percent")
simDR_b320_running		= find_dataref("sim/flightmodel2/engines/engine_is_burning_fuel")
simDR_b320_starter		= find_dataref("sim/flightmodel2/engines/starter_is_running")
simDR_b320_sov			= find_dataref("sim/cockpit2/bleedair/actuators/engine_bleed_sov")
simDR_b320_bleed_fail1	= find_dataref("sim/operation/failures/rel_bleed_air_lft")
simDR_b320_bleed_fail2	= find_dataref("sim/operation/failures/rel_bleed_air_rgt")
simDR_b320_apu_vlv		= find_dataref("sim/cockpit2/bleedair/actuators/apu_bleed")
simDR_b320_apu_master	= find_dataref("sim/cockpit2/electrical/APU_starter_switch")
simDR_b320_apu_n		= find_dataref("sim/cockpit2/electrical/APU_N1_percent")
simDR_b320_on_ground	= find_dataref("sim/flightmodel/failures/onground_any")
simDR_b320_tat			= find_dataref("sim/cockpit2/temperature/outside_air_temp_degc")
A333DR_b320_bleed_pb1	= find_dataref("laminar/A333/switch_memory/eng1_bleed_on_off")
A333DR_b320_bleed_pb2	= find_dataref("laminar/A333/switch_memory/eng2_bleed_on_off")
A333DR_b320_fire1		= find_dataref("laminar/A333/fire/switches/eng1_handle")
A333DR_b320_fire2		= find_dataref("laminar/A333/fire/switches/eng2_handle")
A333DR_b320_apu_pb		= find_dataref("laminar/A333/buttons/apu_bleed_pos")
A333DR_b320_apu_avail	= find_dataref("laminar/A333/apu/avail")
A333DR_b320_xb_sel		= find_dataref("laminar/A333/pressurization/knobs/pack_isol_valve_pos")
A333DR_b320_xb_pos		= find_dataref("laminar/A333/ecam/bleed/crossbleed_valve_pos")
A333DR_b320_pack_pb1	= find_dataref("laminar/A333/buttons/pack_1_pos")
A333DR_b320_pack_pb2	= find_dataref("laminar/A333/buttons/pack_2_pos")
A333DR_b320_pack_v1		= find_dataref("laminar/A333/ecam/bleed/pack1_valve_pos")
A333DR_b320_pack_v2		= find_dataref("laminar/A333/ecam/bleed/pack2_valve_pos")
A333DR_b320_pack_flow1	= find_dataref("laminar/A333/ecam/bleed/pack1_flow")
A333DR_b320_pack_flow2	= find_dataref("laminar/A333/ecam/bleed/pack2_flow")
A333DR_b320_pack_ch1	= find_dataref("laminar/A333/ecam/bleed/pack1_CH")
A333DR_b320_pack_ch2	= find_dataref("laminar/A333/ecam/bleed/pack2_CH")
A333DR_b320_pack_comp1	= find_dataref("laminar/A333/ecam/bleed/pack1_compressor_outlet_temp")
A333DR_b320_pack_comp2	= find_dataref("laminar/A333/ecam/bleed/pack2_compressor_outlet_temp")
A333DR_b320_pack_out1	= find_dataref("laminar/A333/ecam/bleed/pack1_outlet_temp")
A333DR_b320_pack_out2	= find_dataref("laminar/A333/ecam/bleed/pack2_outlet_temp")
A333DR_b320_user		= find_dataref("laminar/A333/ecam/bleed/user_status")
A333DR_b320_ditching	= find_dataref("laminar/A333/ditching_status")
A333DR_b320_ram_pb		= find_dataref("laminar/A333/buttons/ram_air_pos")
A333DR_b320_ram_vlv		= find_dataref("laminar/A333/ecam/BLEED/ram_air_status")
A333DR_b320_wing_sel	= find_dataref("laminar/A333/anti_ice/wing_sel")
A333DR_b320_wing_vlv1	= find_dataref("laminar/A333/anti_ice/status/left_wing_valve_pos")
A333DR_b320_wing_vlv2	= find_dataref("laminar/A333/anti_ice/status/right_wing_valve_pos")

local P = "laminar/A333/ecam/bleed320/"
local function arr(name) return create_dataref(P .. name, "array[2]") end
B320_eng		= arr("eng")
B320_bleed_v	= arr("bleed_v")
B320_hp_v		= arr("hp_v")
B320_psi		= arr("psi")
B320_psi_c		= arr("psi_c")
B320_temp		= arr("temp")
B320_temp_c		= arr("temp_c")
B320_pack_v		= arr("pack_v")
B320_pack_flow	= arr("pack_flow")
B320_pack_flow_c = arr("pack_flow_c")
B320_pack_ch	= arr("pack_ch")
B320_pack_ch_c	= arr("pack_ch_c")
B320_pack_comp	= arr("pack_comp")
B320_pack_comp_c = arr("pack_comp_c")
B320_pack_out	= arr("pack_out")
B320_pack_out_c	= arr("pack_out_c")
B320_ai_lbl		= arr("ai_lbl")
B320_ai_arr		= arr("ai_arr")
B320_xbleed		= create_dataref(P .. "xbleed", "number")
B320_apu		= create_dataref(P .. "apu", "number")
B320_ram		= create_dataref(P .. "ram", "number")			-- valve state - 1 (always shown)
B320_gnd		= create_dataref(P .. "gnd", "number")
B320_user		= create_dataref(P .. "user", "number")

local st = {psi = {0, 0}, temp = {nil, nil}}

local function code(c, v)
	if c == 0 then return 0 end
	return c * 10 + math.max(1, string.len(tostring(math.floor(math.abs(v) + 0.5))))
end

local function valve(open, wrong)			-- symbol: 1 / 2 green open / closed, 3 / 4 amber
	if wrong then return open and 3 or 4 end
	return open and 1 or 2
end

local function lag(v, target, tau) return v + (target - v) * math.min(1, SIM_PERIOD / tau) end

function A320_bleed320_run()
	local ground = simDR_b320_on_ground == 1
	local tat = simDR_b320_tat
	local apu_open = simDR_b320_apu_vlv == 1
	local starting = simDR_b320_starter[0] == 1 or simDR_b320_starter[1] == 1
	local xb = A333DR_b320_xb_pos							-- 0 closed, 1 transit, 2 / 3 open
	local xb_open = xb >= 2
	local wing_on = A333DR_b320_wing_sel >= 0.5

	-- engine bleed sources
	local src_psi, src_temp, eng_supply = {0, 0}, {nil, nil}, {false, false}
	for e = 1, 2 do
		local i = e - 1
		local n2 = simDR_b320_n2[i]
		local running = simDR_b320_running[i] == 1
		local pb = (e == 1 and A333DR_b320_bleed_pb1 or A333DR_b320_bleed_pb2) == 1
		local fire = (e == 1 and A333DR_b320_fire1 or A333DR_b320_fire2) >= 0.5
		local leak = (e == 1 and simDR_b320_bleed_fail1 or simDR_b320_bleed_fail2) == 6
		local open = simDR_b320_sov[i] == 1 and n2 > 15 and not fire and not leak
		local closed_auto = apu_open or simDR_b320_starter[i] == 1 or fire
		B320_bleed_v[i] = valve(open, pb and running and not open and not closed_auto)
		B320_hp_v[i] = valve(open and n2 < 80, false)
		B320_eng[i] = running and 1 or 0
		if open then
			local k = math.max(0, math.min(1, (n2 - 60) / 40))
			src_psi[e] = 38 + 8 * k
			src_temp[e] = 155 + 45 * k
			eng_supply[e] = true
		end
	end
	-- APU (left side of the X BLEED valve), the X BLEED joins both sides
	local apu_psi = apu_open and 36 * math.min(1, simDR_b320_apu_n / 100) or 0
	local side_psi = {math.max(src_psi[1], apu_psi), src_psi[2]}
	local side_temp = {src_temp[1] or (apu_open and 180 or nil), src_temp[2]}
	if xb_open then
		local p = math.max(side_psi[1], side_psi[2])
		local t = side_temp[1] or side_temp[2]
		side_psi = {p, p}
		side_temp = {side_temp[1] or t, side_temp[2] or t}
	end
	for e = 1, 2 do
		local i = e - 1
		st.psi[e] = lag(st.psi[e], side_psi[e], 1.5)
		st.temp[e] = lag(st.temp[e] or tat, side_temp[e] or tat, side_temp[e] and 8 or 90)
		local psi, t = math.floor(st.psi[e] + 0.5), math.floor(st.temp[e] + 0.5)
		local running = simDR_b320_running[i] == 1
		local pb = (e == 1 and A333DR_b320_bleed_pb1 or A333DR_b320_bleed_pb2) == 1
		B320_psi[i] = psi
		B320_psi_c[i] = code(((psi <= 4 and running and pb) or psi > 57) and 2 or 1, psi)
		B320_temp[i] = t
		B320_temp_c[i] = code((t > 257 or (t < 150 and wing_on and eng_supply[e])) and 2 or 1, t)
	end

	-- APU bleed valve
	if simDR_b320_apu_master >= 1 then
		local pb_on = A333DR_b320_apu_pb >= 0.5
		B320_apu = valve(apu_open, (pb_on and A333DR_b320_apu_avail == 1 and not apu_open) or (apu_open and not pb_on))
	else
		B320_apu = 0
	end

	-- X BLEED
	local sel = A333DR_b320_xb_sel								-- -1 SHUT, 0 AUTO, 1 OPEN
	local cmd_open = sel == 1 or (sel == 0 and apu_open)
	if xb == 1 then B320_xbleed = 5 else B320_xbleed = valve(xb_open, xb_open ~= cmd_open) end

	-- packs
	for e = 1, 2 do
		local i = e - 1
		local pb_on = (e == 1 and A333DR_b320_pack_pb1 or A333DR_b320_pack_pb2) >= 0.5
		-- pneumatic: closed without bleed pressure on its side
		local open = (e == 1 and A333DR_b320_pack_v1 or A333DR_b320_pack_v2) == 1 and st.psi[e] > 4
		local auto_closed = starting or A333DR_b320_ditching == 1
		B320_pack_v[i] = valve(open, (pb_on and not open and not auto_closed) or (open and not pb_on))
		B320_pack_flow[i] = open and (e == 1 and A333DR_b320_pack_flow1 or A333DR_b320_pack_flow2) or 0.8	-- closed: LO
		B320_pack_flow_c[i] = open and 1 or 2
		B320_pack_ch[i] = e == 1 and A333DR_b320_pack_ch1 or A333DR_b320_pack_ch2
		B320_pack_ch_c[i] = open and 1 or 2
		local comp = math.floor((e == 1 and A333DR_b320_pack_comp1 or A333DR_b320_pack_comp2) + 0.5)
		local out = math.floor((e == 1 and A333DR_b320_pack_out1 or A333DR_b320_pack_out2) + 0.5)
		B320_pack_comp[i] = comp
		B320_pack_comp_c[i] = code(comp > 230 and 2 or 1, comp)
		B320_pack_out[i] = out
		B320_pack_out_c[i] = code(out > 90 and 2 or 1, out)
	end
	B320_user = A333DR_b320_user

	-- RAM AIR
	local ram_open = A333DR_b320_ram_vlv == 1
	local ram_cmd = A333DR_b320_ram_pb >= 1 and A333DR_b320_ditching == 0
	B320_ram = valve(ram_open, ram_open ~= ram_cmd) - 1

	-- wing anti-ice
	for e = 1, 2 do
		local i = e - 1
		local vopen = (e == 1 and A333DR_b320_wing_vlv1 or A333DR_b320_wing_vlv2) >= 0.99
		B320_ai_lbl[i] = wing_on and 1 or 0
		if not wing_on then B320_ai_arr[i] = 0
		elseif vopen then B320_ai_arr[i] = 1
		elseif ground then B320_ai_arr[i] = 0
		else B320_ai_arr[i] = 2 end
	end

	B320_gnd = ground and 1 or 0
end

function after_physics()
	A320_bleed320_run()
end
