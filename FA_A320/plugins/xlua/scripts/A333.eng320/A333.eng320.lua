--[[
*****************************************************************************************
* Program Script Name	:	A333.eng320
*
* A320neo (CFM LEAP-1A) ECAM ENGINE system page values (acf group "ENG A320"), per engine:
*   F.USED: fuel used since the engine start on the ground (ENG MASTER ON), in 10 kg steps.
*   OIL QT: tank quantity (about 18 qt full) less the oil "gulp" while running; 0.5 qt steps,
*   pulsing green below 1.4 qt. OIL PSI: red below 17.4 psi with the engine running (needle
*   and value), pulsing green below 29 psi above 75 % N2. OIL TEMP (°C, 5° steps): pulsing
*   green above 140 °C, amber above 155 °C. VIB N1 / N2 (cockpit units): pulsing green at the
*   advisory levels 6.0 / 4.3.
*   Without engine data (FADEC not powered) every value is an amber XX. The FADEC is powered
*   with the aircraft electrics for 5 min, then with the ENG MASTER ON, the ENG MODE at
*   IGN/START or CRANK, or the engine running (and 5 min after these), or on the ground with the
*   maintenance panel's FADEC GND PWR ON and the ENG FIRE pushbutton not released.
*   Start section (ENG MODE IGN/START or CRANK): the igniters in use (A / B alternately for an
*   automatic start on the ground, A B for a manual start, in flight or continuous ignition),
*   the start valve (open while the starter runs) and the start air pressure (amber below
*   21 psi with the start valve open).
* Colour datarefs (*_c): 0 hidden, 1 green, 2 amber, 3 red; pulsing toggles 1 / 0.
*****************************************************************************************
--]]

simDR_e320_n1			= find_dataref("sim/cockpit2/engine/indicators/N1_percent")
simDR_e320_n2			= find_dataref("sim/cockpit2/engine/indicators/N2_percent")
simDR_e320_oil_psi		= find_dataref("sim/cockpit2/engine/indicators/oil_pressure_psi")
simDR_e320_oil_t		= find_dataref("sim/cockpit2/engine/indicators/oil_temperature_deg_C")
simDR_e320_oil_qty		= find_dataref("sim/cockpit2/engine/indicators/oil_quantity_ratio")
simDR_e320_ff			= find_dataref("sim/cockpit2/engine/indicators/fuel_flow_kg_sec")
simDR_e320_starter		= find_dataref("sim/flightmodel2/engines/starter_is_running")
simDR_e320_igniter		= find_dataref("sim/cockpit2/engine/actuators/igniter_on")
simDR_e320_burning		= find_dataref("sim/flightmodel2/engines/engine_is_burning_fuel")
simDR_e320_mode			= find_dataref("sim/cockpit2/engine/actuators/eng_mode_selector")
simDR_e320_on_ground	= find_dataref("sim/flightmodel/failures/onground_any")
simDR_e320_bus_volts	= find_dataref("sim/cockpit2/electrical/bus_volts")
A333DR_e320_master1		= find_dataref("laminar/A333/switches/engine1_start_pos")
A333DR_e320_master2		= find_dataref("laminar/A333/switches/engine2_start_pos")
A333DR_e320_gnd_pwr1	= find_dataref("laminar/A333/maint/fadec_gnd_pwr1")		-- A333.maint320
A333DR_e320_gnd_pwr2	= find_dataref("laminar/A333/maint/fadec_gnd_pwr2")
A333DR_e320_fire_pb1	= find_dataref("laminar/A333/fire/switches/eng1_handle")
A333DR_e320_fire_pb2	= find_dataref("laminar/A333/fire/switches/eng2_handle")
A333DR_e320_man_start1	= find_dataref("laminar/A333/eng/man_start1")
A333DR_e320_man_start2	= find_dataref("laminar/A333/eng/man_start2")
A333DR_e320_precooler1	= find_dataref("laminar/A333/ecam/bleed/precooler1_psi")
A333DR_e320_precooler2	= find_dataref("laminar/A333/ecam/bleed/precooler2_psi")

local P = "laminar/A333/ecam/eng320/"
local function arr(name) return create_dataref(P .. name, "array[2]") end
E320_fused		= arr("fused")
E320_fused_c	= arr("fused_c")
E320_fclog		= arr("fclog")
E320_valid		= arr("valid")
E320_xx			= arr("xx")
E320_oil_qt		= arr("oil_qt")
E320_oil_qt_c	= arr("oil_qt_c")
E320_oil_qt_n	= arr("oil_qt_n")
E320_oil_psi	= arr("oil_psi")
E320_oil_psi_c	= arr("oil_psi_c")
E320_oil_psi_n	= arr("oil_psi_n")
E320_oclog		= arr("oclog")
E320_oil_t		= arr("oil_t")
E320_oil_t_c	= arr("oil_t_c")
E320_vib_n1		= arr("vib_n1")
E320_vib_n1_c	= arr("vib_n1_c")
E320_vib_n2		= arr("vib_n2")
E320_vib_n2_c	= arr("vib_n2_c")
E320_ign		= arr("ign")
E320_sv			= arr("sv")
E320_bleed		= arr("bleed")
E320_bleed_c	= arr("bleed_c")
E320_start_show	= create_dataref(P .. "start_show", "number")

local FADEC_GND_TIME = 300
local st = {now = 0, powered = false, fadec = {0, 0}, fused = {0, 0}, master = {0, 0}, gulp = {0, 0},
	vib1 = {0, 0}, vib2 = {0, 0}, oil_t_low = {0, 0}, next_ign = {1, 2}, start_ign = {0, 0}, was_starting = {false, false}}

local function round_to(v, s) return math.floor(v / s + 0.5) * s end

local function code(c, v)
	if c == 0 then return 0 end
	local n = math.max(1, string.len(tostring(math.floor(math.abs(v)))))
	if v < 0 then n = n + 1 end
	return c * 10 + n
end

local function interp(x, xs, ys)
	if x <= xs[1] then return ys[1] end
	for i = 2, #xs do
		if x <= xs[i] then return ys[i - 1] + (ys[i] - ys[i - 1]) * (x - xs[i - 1]) / (xs[i] - xs[i - 1]) end
	end
	return ys[#ys]
end
local PRECOOLER_IN = {0, 0.25, 0.5, 1, 2.5, 7.5}				-- as the BLEED page shows it
local PRECOOLER_PSI = {0, 9.5, 15, 21, 39, 50}

function A320_eng320_run()
	st.now = st.now + SIM_PERIOD
	local pulse = (st.now % 1.0) < 0.6
	local function col(c, pulsing) if pulsing and not pulse then return 0 end return c end

	local powered = simDR_e320_bus_volts[0] > 20 or simDR_e320_bus_volts[1] > 20
	if powered and not st.powered then st.fadec = {FADEC_GND_TIME, FADEC_GND_TIME} end	-- aircraft power-up
	st.powered = powered
	local mode_start = simDR_e320_mode ~= 0
	E320_start_show = (powered and mode_start) and 1 or 0
	local ground = simDR_e320_on_ground == 1

	for e = 1, 2 do
		local i = e - 1
		local n1, n2 = simDR_e320_n1[i], simDR_e320_n2[i]
		local master = (e == 1 and A333DR_e320_master1 or A333DR_e320_master2) >= 0.5 and 1 or 0
		local man_start = (e == 1 and A333DR_e320_man_start1 or A333DR_e320_man_start2) == 1
		local running = simDR_e320_burning[i] == 1
		-- FADEC power
		local gnd_pwr = ground and (e == 1 and A333DR_e320_gnd_pwr1 or A333DR_e320_gnd_pwr2) == 1
			and (e == 1 and A333DR_e320_fire_pb1 or A333DR_e320_fire_pb2) < 0.5
		if master == 1 or mode_start or n2 > 5 or gnd_pwr then st.fadec[e] = FADEC_GND_TIME
		else st.fadec[e] = math.max(0, st.fadec[e] - SIM_PERIOD) end
		local valid = powered and st.fadec[e] > 0
		E320_valid[i] = valid and 1 or 0
		E320_xx[i] = (powered and not valid) and 1 or 0

		-- fuel used: reset at the engine start on the ground
		if master == 1 and st.master[e] == 0 and ground then st.fused[e] = 0 end
		st.master[e] = master
		st.fused[e] = st.fused[e] + simDR_e320_ff[i] * SIM_PERIOD
		E320_fused[i] = round_to(st.fused[e], 10)
		E320_fused_c[i] = code(valid and 1 or 0, E320_fused[i])
		E320_fclog[i] = 0

		-- oil quantity: the gulp follows N2 slowly
		local gulp_target = 3.0 * math.min(1, n2 / 60)
		st.gulp[e] = st.gulp[e] + (gulp_target - st.gulp[e]) * math.min(1, SIM_PERIOD / 30)
		local qt = math.max(0, 18.0 * simDR_e320_oil_qty[i] - st.gulp[e])
		E320_oil_qt[i] = round_to(qt, 0.5)
		E320_oil_qt_c[i] = code(valid and col(1, qt < 1.4) or 0, E320_oil_qt[i])
		E320_oil_qt_n[i] = valid and 1 or 0

		-- oil pressure (X-Plane's 175 psi nominal scaled to the LEAP's)
		local psi = math.min(100, simDR_e320_oil_psi[i] * 0.3)
		E320_oil_psi[i] = round_to(psi, 1)
		local red = psi < 17.4 and n2 >= 10
		E320_oil_psi_c[i] = code(valid and (red and 3 or col(1, psi < 29 and n2 > 75)) or 0, E320_oil_psi[i])
		E320_oil_psi_n[i] = valid and (red and 3 or 1) or 0
		E320_oclog[i] = 0

		-- oil temperature
		local t = simDR_e320_oil_t[i]
		E320_oil_t[i] = round_to(t, 5)
		E320_oil_t_c[i] = code(valid and (t > 155 and 2 or col(1, t > 140)) or 0, E320_oil_t[i])

		-- vibrations (smoothed, rising with the rotor speeds)
		local v1 = running and (0.2 + 0.6 * n1 / 100 + 0.05 * math.sin(st.now * 0.7 + e)) or 0
		local v2 = running and (0.3 + 0.8 * n2 / 100 + 0.05 * math.sin(st.now * 0.5 + 2 * e)) or 0
		st.vib1[e] = st.vib1[e] + (v1 - st.vib1[e]) * math.min(1, SIM_PERIOD / 3)
		st.vib2[e] = st.vib2[e] + (v2 - st.vib2[e]) * math.min(1, SIM_PERIOD / 3)
		E320_vib_n1[i] = round_to(st.vib1[e], 0.1)
		E320_vib_n2[i] = round_to(st.vib2[e], 0.1)
		E320_vib_n1_c[i] = code(valid and col(1, st.vib1[e] >= 6.0) or 0, E320_vib_n1[i])
		E320_vib_n2_c[i] = code(valid and col(1, st.vib2[e] >= 4.3) or 0, E320_vib_n2[i])

		-- start section
		local starting = simDR_e320_starter[i] == 1
		if starting and not st.was_starting[e] then
			if ground and not man_start then								-- automatic start: A / B in turn
				st.start_ign[e] = st.next_ign[e]
				st.next_ign[e] = 3 - st.next_ign[e]
			else
				st.start_ign[e] = 3
			end
		end
		st.was_starting[e] = starting
		local ign = 0
		if starting and master == 1 and n2 >= 16 then ign = st.start_ign[e] end
		if simDR_e320_igniter[i] == 1 and running then ign = 3 end	-- continuous ignition
		if mode_start and running and not ground then ign = 3 end
		local show = E320_start_show == 1
		E320_ign[i] = show and ign or 0
		E320_sv[i] = show and (starting and 2 or 1) or 0
		local bpsi = interp(e == 1 and A333DR_e320_precooler1 or A333DR_e320_precooler2, PRECOOLER_IN, PRECOOLER_PSI)
		E320_bleed[i] = round_to(bpsi, 1)
		E320_bleed_c[i] = code(show and ((starting and bpsi < 21) and 2 or 1) or 0, E320_bleed[i])
	end
end

function after_physics()
	A320_eng320_run()
end
