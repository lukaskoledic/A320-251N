--[[
*****************************************************************************************
* Program Script Name	:	A333.press320
*
* A320 ECAM CAB PRESS page values (acf group "CAB PRESS A320", laminar/A333/ecam/press320/*):
*   LDG ELEV: AUTO (green) with the knob at AUTO, the elevation in green; not shown in MAN.
*   dP (PSI): amber below -0.4 or above 8.5 psi, pulsing above 1.5 psi on the ground.
*   V/S (FT/MIN, 50 ft steps): pulsing green above 1 800 ft/min until below 1 600 ft/min,
*   amber above 2 000 ft/min (needle and value). CAB ALT (FT, 50 ft steps): pulsing green from 8 800 ft, red from
*   9 550 ft (needle and value).
*   SYS 1 / SYS 2: the active cabin pressure controller in green (AUTO), a failed one in amber;
*   the controllers take turns after each landing, the other one takes over a failed one.
*   MAN (green) with MODE SEL MAN.
*   Outflow valve (X-Plane's outflow ratio): green, amber when more than 95 % open in flight.
*   SAFETY: the safety valves open (amber) above 8.6 psi or below -0.5 psi differential.
*   VENT INLET / EXTRACT (avionics ventilation): open circuit on the ground with the engines
*   below take-off power and a warm day (both open); closed circuit (both closed on the
*   ground, the extract partly open in flight); BLOWER and EXTRACT OVRD (smoke): inlet
*   closed, extract partly open; DITCHING: both closed.
*   PACK 1 / 2: green with the pack valve open, amber with it closed.
* Values: code datarefs colour * 10 + integer digits (1 green, 2 amber, 3 red). Valve frames:
* 0 closed, 1 partly open, 2 open (green), +3 amber. Layout after the FlyByWire A32NX
* documentation (pilots-corner/a32nx/a32nx-briefing/ecam/sd/press).
*****************************************************************************************
--]]

simDR_p320_dp			= find_dataref("sim/cockpit/pressure/cabin_pressure_differential_psi")
simDR_p320_vs			= find_dataref("sim/cockpit2/pressurization/indicators/cabin_vvi_fpm")
simDR_p320_alt			= find_dataref("sim/cockpit2/pressurization/indicators/cabin_altitude_ft")
simDR_p320_outflow		= find_dataref("sim/flightmodel2/misc/pressure_outflow_ratio")
simDR_p320_ground		= find_dataref("sim/flightmodel/failures/onground_any")
simDR_p320_n1			= find_dataref("sim/cockpit2/engine/indicators/N1_percent")
simDR_p320_oat			= find_dataref("sim/cockpit2/temperature/outside_air_temp_degc")
A333DR_p320_mode		= find_dataref("laminar/A333/press/mode_sel")
A333DR_p320_ldg_ft		= find_dataref("laminar/A333/press/ldg_elev_ft")
A333DR_p320_ldg_auto	= find_dataref("laminar/A333/press/ldg_elev_auto")
A333DR_p320_cpc1_fail	= find_dataref("laminar/A333/press/cpc1_fail")
A333DR_p320_cpc2_fail	= find_dataref("laminar/A333/press/cpc2_fail")
A333DR_p320_dc_ess		= find_dataref("laminar/A333/ecam/elec320/dc_ess")
A333DR_p320_dc2			= find_dataref("laminar/A333/ecam/elec320/dc2")
A333DR_p320_ditching	= find_dataref("laminar/A333/ditching_status")
A333DR_p320_extract		= find_dataref("laminar/A333/status/ventilation_extract")		-- 1 AUTO, 0 OVRD
A333DR_p320_blower		= find_dataref("laminar/A333/buttons/ventilation_blower_ovrd_pos")	-- >= 0.5 AUTO
A333DR_p320_pack_v		= find_dataref("laminar/A333/ecam/bleed320/pack_v")

local P = "laminar/A333/ecam/press320/"
local function dr(name) return create_dataref(P .. name, "number") end
P320_ldg_auto	= dr("ldg_auto")
P320_ldg		= dr("ldg")
P320_ldg_c		= dr("ldg_c")
P320_dp			= dr("dp")
P320_dp_c		= dr("dp_c")
P320_dp_n		= dr("dp_n")
P320_vs			= dr("vs")
P320_vs_raw		= dr("vs_raw")
P320_vs_c		= dr("vs_c")
P320_vs_n		= dr("vs_n")
P320_alt		= dr("alt")
P320_alt_c		= dr("alt_c")
P320_alt_n		= dr("alt_n")
P320_sys1		= dr("sys1")
P320_sys2		= dr("sys2")
P320_man		= dr("man")
P320_outflow	= dr("outflow")
P320_outflow_c	= dr("outflow_c")
P320_safety		= dr("safety")
P320_inlet		= dr("inlet")
P320_extract	= dr("extract")
P320_pack1		= dr("pack1")
P320_pack2		= dr("pack2")

local st = {now = 0, active = 1, was_ground = nil, air_time = 0, vs_pulse = false}

local function code(c, v)
	if c == 0 then return 0 end
	return c * 10 + math.max(1, string.len(tostring(math.floor(math.abs(v)))))
end

function A320_press320_run()
	st.now = st.now + SIM_PERIOD
	local pulse = (st.now % 1.0) < 0.6
	local ground = simDR_p320_ground == 1
	local man = A333DR_p320_mode >= 0.5

	-- active controller: they take turns after each landing (after at least a minute in flight)
	if not ground then st.air_time = st.air_time + SIM_PERIOD end
	if ground and st.was_ground == false and st.air_time > 60 then
		st.active = 3 - st.active
		st.air_time = 0
	end
	st.was_ground = ground
	local ok = {A333DR_p320_cpc1_fail < 0.5 and A333DR_p320_dc_ess > 0.5, A333DR_p320_cpc2_fail < 0.5 and A333DR_p320_dc2 > 0.5}
	if not ok[st.active] and ok[3 - st.active] then st.active = 3 - st.active end
	local sys = {0, 0}
	for k = 1, 2 do
		if not ok[k] then sys[k] = 2
		elseif k == st.active and not man then sys[k] = 1 end
	end
	P320_sys1, P320_sys2 = sys[1], sys[2]
	P320_man = man and 1 or 0

	-- LDG ELEV
	local ldg = math.floor(A333DR_p320_ldg_ft / 10 + 0.5) * 10
	P320_ldg = ldg
	P320_ldg_auto = (not man and A333DR_p320_ldg_auto == 1) and 1 or 0
	P320_ldg_c = man and 0 or code(1, ldg)

	-- dP, V/S, CAB ALT
	local dp = simDR_p320_dp
	local dp_bad = dp < -0.4 or dp > 8.5
	P320_dp = dp
	P320_dp_c = (not dp_bad and dp > 1.5 and ground and not pulse) and 0 or code(dp_bad and 2 or 1, dp)
	P320_dp_n = dp_bad and 2 or 1
	local vs = simDR_p320_vs
	local avs = math.abs(vs)
	local vs_disp = math.floor(avs / 50 + 0.5) * 50
	P320_vs_raw = vs
	P320_vs = vs_disp
	if avs > 1800 then st.vs_pulse = true elseif avs < 1600 then st.vs_pulse = false end
	if avs > 2000 then
		P320_vs_c, P320_vs_n = code(2, vs_disp), 2
	else
		P320_vs_c = (st.vs_pulse and not pulse) and 0 or code(1, vs_disp)
		P320_vs_n = 1
	end
	local alt = simDR_p320_alt
	local alt_disp = math.floor(alt / 50 + 0.5) * 50
	P320_alt = alt_disp
	if alt >= 9550 then
		P320_alt_c, P320_alt_n = code(3, alt_disp), 3
	else
		P320_alt_c = (alt >= 8800 and not pulse) and 0 or code(1, alt_disp)
		P320_alt_n = 1
	end

	-- valves
	local out = simDR_p320_outflow
	P320_outflow = out
	P320_outflow_c = (out > 0.95 and not ground) and 2 or 1
	P320_safety = (dp > 8.6 or dp < -0.5) and 1 or 0
	local inlet, extract
	local smoke = A333DR_p320_blower < 0.5 and A333DR_p320_extract == 0
	if A333DR_p320_ditching == 1 then
		inlet, extract = 0, 0
	elseif smoke then
		inlet, extract = 0, 1
	elseif ground and simDR_p320_n1[0] < 70 and simDR_p320_n1[1] < 70 and simDR_p320_oat > 12 then
		inlet, extract = 2, 2
	elseif ground then
		inlet, extract = 0, 0
	else
		inlet, extract = 0, 1
	end
	P320_inlet, P320_extract = inlet, extract
	local pv1, pv2 = A333DR_p320_pack_v[0], A333DR_p320_pack_v[1]
	P320_pack1 = (pv1 == 1 or pv1 == 3) and 1 or 0
	P320_pack2 = (pv2 == 1 or pv2 == 3) and 1 or 0
end

function after_physics()
	A320_press320_run()
end
