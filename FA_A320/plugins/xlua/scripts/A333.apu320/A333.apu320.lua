--[[
*****************************************************************************************
* Program Script Name	:	A333.apu320
*
* A320 ECAM APU page values (acf group "APU A320", laminar/A333/ecam/apu320/*):
*   The ECB data (N, EGT, BLEED PSI) is shown while the ECB is powered: APU MASTER SW ON, the
*   APU running down or in its cooling period; otherwise amber XX.
*   N (%): amber above 102 %, red above 107 %. EGT (°C): amber within 33 °C of EGT MAX, red
*   above it (EGT MAX follows N during the start, the red mark on the gauge).
*   AVAIL: the ECB's AVAIL (A333.apu). FLAP OPEN: the air intake flap fully open. FUEL LO PR
*   (amber): APU MASTER SW ON with no fuel in the left inner tank that feeds the APU.
*   BLEED: the APU bleed valve (green open / closed, amber when it disagrees with APU BLEED
*   and AVAIL) and the APU bleed pressure.
*   APU GEN (with the MASTER SW ON): APU GEN white, amber with the generator fault or a
*   parameter out of limits; OFF with the pushbutton OFF; load / V / Hz with AVAIL, amber
*   above 100 %, outside 110-120 V or 390-410 Hz. The triangle: line contactor closed.
* Values: code datarefs colour * 10 + integer digits (1 green, 2 amber, 3 red) for centred values.
*****************************************************************************************
--]]

simDR_a320_sw			= find_dataref("sim/cockpit2/electrical/APU_starter_switch")
simDR_a320_n			= find_dataref("sim/cockpit2/electrical/APU_N1_percent")
simDR_a320_egt			= find_dataref("sim/cockpit2/electrical/APU_EGT_c")
simDR_a320_door			= find_dataref("sim/cockpit2/electrical/APU_door")
simDR_a320_gen_amps		= find_dataref("sim/cockpit2/electrical/APU_generator_amps")
simDR_a320_bleed_vlv	= find_dataref("sim/cockpit2/bleedair/actuators/apu_bleed")
simDR_a320_tank			= find_dataref("sim/flightmodel/weight/m_fuel")
A333DR_a320_master		= find_dataref("laminar/A333/buttons/APU_master")
A333DR_a320_bleed_pb	= find_dataref("laminar/A333/buttons/apu_bleed_pos")
A333DR_a320_avail		= find_dataref("laminar/A333/apu/avail")
A333DR_a320_cooling		= find_dataref("laminar/A333/apu/cooling_time")
A333DR_a320_gen_sel		= find_dataref("laminar/A333/apu/gen_sel")
A333DR_a320_gen_line	= find_dataref("laminar/A333/apu/gen_line")
A333DR_a320_gen_fault	= find_dataref("laminar/A333/apu/gen_fault")
A333DR_a320_volts		= find_dataref("laminar/A333/ecam/apu_volts")
A333DR_a320_hz			= find_dataref("laminar/A333/ecam/apu_hz")
A333DR_a320_psi			= find_dataref("laminar/A333/ecam/apu_psi")

local P = "laminar/A333/ecam/apu320/"
local function dr(name) return create_dataref(P .. name, "number") end
A320_apu320_valid	= dr("valid")
A320_apu320_xx		= dr("xx")
A320_apu320_n		= dr("n")
A320_apu320_n_c		= dr("n_c")
A320_apu320_egt		= dr("egt")
A320_apu320_egt_c	= dr("egt_c")
A320_apu320_avail	= dr("avail")
A320_apu320_flap	= dr("flap")
A320_apu320_fuel_lo	= dr("fuel_lo_pr")
A320_apu320_bleed_v	= dr("bleed_v")
A320_apu320_psi		= dr("bleed_psi")
A320_apu320_psi_c	= dr("bleed_psi_c")
A320_apu320_psi_xx	= dr("bleed_xx")
A320_apu320_gen_box	= dr("gen_box")
A320_apu320_gen_lbl	= dr("gen_lbl")
A320_apu320_gen_arr	= dr("gen_arrow")
A320_apu320_gen_off	= dr("gen_off")
A320_apu320_load	= dr("gen_load")
A320_apu320_load_c	= dr("gen_load_c")
A320_apu320_v		= dr("gen_v")
A320_apu320_v_c		= dr("gen_v_c")
A320_apu320_hz		= dr("gen_hz")
A320_apu320_hz_c	= dr("gen_hz_c")

local function code(c, v)
	if c == 0 then return 0 end
	return c * 10 + math.max(1, string.len(tostring(math.floor(math.abs(v) + 0.5))))
end

local function rescale(in1, out1, in2, out2, x)
	if x < in1 then return out1 end
	if x > in2 then return out2 end
	return out1 + (out2 - out1) * (x - in1) / (in2 - in1)
end

local function egt_max(n)			-- the red mark on the gauge
	if n <= 10 then return 1250
	elseif n <= 15 then return rescale(10, 1250, 15, 1020, n)
	elseif n <= 30 then return rescale(15, 1020, 30, 950, n)
	elseif n <= 40 then return 950
	elseif n <= 70 then return rescale(40, 950, 70, 720, n) end
	return rescale(70, 720, 100, 650, n)
end

function A320_apu320_run()
	local n = simDR_a320_n
	local master = A333DR_a320_master >= 0.5
	local valid = master or n > 5 or A333DR_a320_cooling > 0
	local avail = A333DR_a320_avail == 1
	A320_apu320_valid = valid and 1 or 0
	A320_apu320_xx = valid and 0 or 1

	local nv = math.floor(n + 0.5)
	A320_apu320_n = nv
	A320_apu320_n_c = valid and code(n > 107 and 3 or (n > 102 and 2 or 1), nv) or 0
	local egt = simDR_a320_egt
	local lim = egt_max(n)
	local ev = math.floor(egt / 5 + 0.5) * 5
	A320_apu320_egt = ev
	A320_apu320_egt_c = valid and code(egt > lim and 3 or (egt > lim - 33 and 2 or 1), ev) or 0

	A320_apu320_avail = avail and 1 or 0
	A320_apu320_flap = simDR_a320_door >= 0.99 and 1 or 0
	A320_apu320_fuel_lo = (master and simDR_a320_tank[0] < 1) and 1 or 0

	-- BLEED
	local open = simDR_a320_bleed_vlv == 1
	local pb_on = A333DR_a320_bleed_pb >= 0.5
	local wrong = (pb_on and avail and not open) or (open and not pb_on)
	if wrong then A320_apu320_bleed_v = open and 3 or 4 else A320_apu320_bleed_v = open and 1 or 2 end
	local psi = math.floor(A333DR_a320_psi + 0.5)
	A320_apu320_psi = psi
	A320_apu320_psi_c = valid and code(1, psi) or 0
	A320_apu320_psi_xx = valid and 0 or 1

	-- APU GEN
	local sel = A333DR_a320_gen_sel == 1
	local load = math.floor(simDR_a320_gen_amps / 333 * 100 + 0.5)
	local v = math.floor(A333DR_a320_volts + 0.5)
	local hz = math.floor(A333DR_a320_hz + 0.5)
	local show = master and sel and avail
	local load_ok, v_ok, hz_ok = load <= 100, v >= 110 and v <= 120, hz >= 390 and hz <= 410
	A320_apu320_gen_box = master and 1 or 0
	A320_apu320_gen_lbl = master and ((A333DR_a320_gen_fault == 1 or (show and not (load_ok and v_ok and hz_ok))) and 2 or 1) or 0
	A320_apu320_gen_off = (master and not sel) and 1 or 0
	A320_apu320_gen_arr = (master and A333DR_a320_gen_line == 1) and 1 or 0
	A320_apu320_load = load
	A320_apu320_load_c = show and code(load_ok and 1 or 2, load) or 0
	A320_apu320_v = v
	A320_apu320_v_c = show and code(v_ok and 1 or 2, v) or 0
	A320_apu320_hz = hz
	A320_apu320_hz_c = show and code(hz_ok and 1 or 2, hz) or 0
end

function after_physics()
	A320_apu320_run()
end
