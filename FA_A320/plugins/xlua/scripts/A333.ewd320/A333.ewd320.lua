--[[
*****************************************************************************************
* Program Script Name	:	A333.ewd320
*
* A320neo E/WD engine indications (after the FlyByWire A32NX documentation, ECAM E/WD):
*   N1 (needle and value): green; amber above the current thrust limit (+0.5 %, the N1
*   limit mark); red above 101 % (LEAP-1A N1 limit). laminar/A333/ecam/ewd320/n1_c[i]
*   (1 green, 2 amber, 3 red, 0 no data).
*   AVAIL (green, in the N1 dial): for 10 s once the engine has completed its start (N2 at
*   idle after the starter cut out). laminar/A333/ecam/ewd320/avail[i].
*   A.FLOOR (green): alpha floor active (X-Plane's Airbus alpha floor thrust request).
*   laminar/A333/ecam/ewd320/afloor.
*   EGT (laminar/A333/ecam/ewd320/egt[i]): X-Plane's EGT follows the power above the rated
*   N1 and went past the 1060 °C limit at TOGA. The E/WD shows an EGT model of the LEAP-1A:
*   from the corrected N1 (CN1 = N1 / sqrt(theta)) at sea level ISA about 450 °C at ground
*   idle and 880 °C at TOGA (CN1 83.8), in kelvin times theta (so about 940 °C at TOGA on a
*   30 °C day, about 790 °C in cruise at FL350 M 0.78), with a 3 s lag. During the start and
*   with the engine stopped it is X-Plane's EGT, blended into the model between 50 and 58 % N2.
*****************************************************************************************
--]]

simDR_e320w_n1			= find_dataref("sim/cockpit2/engine/indicators/N1_percent")
simDR_e320w_n2			= find_dataref("sim/cockpit2/engine/indicators/N2_percent")
simDR_e320w_starter		= find_dataref("sim/flightmodel2/engines/starter_is_running")
simDR_e320w_running		= find_dataref("sim/flightmodel/engine/ENGN_running")
simDR_e320w_afloor0		= find_dataref("sim/flightmodel2/controls/airbus_speed_warn_thro_0")
simDR_e320w_afloor1		= find_dataref("sim/flightmodel2/controls/airbus_speed_warn_thro_1")
A333DR_e320w_limit		= find_dataref("laminar/A333/ecam/thrust_limit_epr")
A333DR_e320w_display1	= find_dataref("laminar/A333/ecam/engine1_display")
A333DR_e320w_display2	= find_dataref("laminar/A333/ecam/engine2_display")

EWD320_n1_c		= create_dataref("laminar/A333/ecam/ewd320/n1_c", "array[2]")
EWD320_avail	= create_dataref("laminar/A333/ecam/ewd320/avail", "array[2]")
EWD320_afloor	= create_dataref("laminar/A333/ecam/ewd320/afloor", "number")
EWD320_egt		= create_dataref("laminar/A333/ecam/ewd320/egt", "array[2]")
simDR_e320w_egt			= find_dataref("sim/cockpit2/engine/indicators/EGT_deg_C")
simDR_e320w_oat			= find_dataref("sim/cockpit2/temperature/outside_air_temp_degc")
simDR_e320w_mach		= find_dataref("sim/flightmodel/misc/machno")

local st = {starting = {false, false}, avail_t = {0, 0}, egt = {nil, nil}}

local EGT_IDLE, EGT_TO, CN1_IDLE, CN1_TO = 450, 880, 21, 83.8

local function egt_model(n1, oat, mach)
	local theta = (oat + 273.15) * (1 + 0.2 * mach * mach) / 288.15
	local cn1 = n1 / math.sqrt(theta)
	local f = math.max(0, (cn1 - CN1_IDLE) / (CN1_TO - CN1_IDLE))
	local egt_isa = EGT_IDLE + (EGT_TO - EGT_IDLE) * f * f
	return (egt_isa + 273.15) * theta - 273.15
end

function A320_ewd320_run()
	for e = 1, 2 do
		local i = e - 1
		local shown = (e == 1 and A333DR_e320w_display1 or A333DR_e320w_display2) == 1
		local n1 = simDR_e320w_n1[i]
		if not shown then EWD320_n1_c[i] = 0
		elseif n1 > 101 then EWD320_n1_c[i] = 3
		elseif A333DR_e320w_limit > 10 and n1 > A333DR_e320w_limit + 0.5 then EWD320_n1_c[i] = 2
		else EWD320_n1_c[i] = 1 end

		-- AVAIL: the start is over when the starter has cut out with the engine running
		if simDR_e320w_starter[i] == 1 then st.starting[e] = true end
		if st.starting[e] and simDR_e320w_starter[i] == 0 and simDR_e320w_running[i] == 1 and simDR_e320w_n2[i] > 55 then
			st.starting[e] = false
			st.avail_t[e] = 10
		end
		if simDR_e320w_running[i] == 0 and simDR_e320w_starter[i] == 0 then st.starting[e] = false end
		st.avail_t[e] = math.max(0, st.avail_t[e] - SIM_PERIOD)
		EWD320_avail[i] = st.avail_t[e] > 0 and 1 or 0

		-- EGT: X-Plane's during the start / engine stopped, the LEAP model once running
		local sim_egt = simDR_e320w_egt[i]
		local target = sim_egt
		if simDR_e320w_running[i] == 1 then
			local w = math.max(0, math.min(1, (simDR_e320w_n2[i] - 50) / 8))
			target = sim_egt + (egt_model(n1, simDR_e320w_oat, simDR_e320w_mach) - sim_egt) * w
		end
		st.egt[e] = st.egt[e] and (st.egt[e] + (target - st.egt[e]) * math.min(1, SIM_PERIOD / 3)) or target
		EWD320_egt[i] = st.egt[e]
	end
	EWD320_afloor = (simDR_e320w_afloor0 > 0 or simDR_e320w_afloor1 > 0) and 1 or 0
end

function after_physics()
	A320_ewd320_run()
end
