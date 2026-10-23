--[[
*****************************************************************************************
* Program Script Name	:	A333.antiice
*
* A320 overhead ANTI ICE panel and PROBE / WINDOW HEAT (the pushbuttons are A333.switches,
* the lights A333.annunciators):
*   ENG 1 / 2: the nacelle anti-ice valve opens with the pushbutton ON when the engine gives
*   HP bleed air (running); without air it stays closed. It is electrically controlled: with
*   its DC bus lost it opens (air permitting). FAULT: valve position disagrees with the
*   pushbutton (also briefly in transit). Open valve with the pushbutton ON: continuous
*   ignition (A320neo, IGNITION memo).
*   WING: both wing valves open with the pushbutton ON in flight; on the ground only for a
*   30 s test after it is set ON. They need bleed pressure, close with their DC bus lost and
*   with a leak (X-Plane's surface heat failure). FAULT: valve position disagrees with the
*   commanded position, or low pressure downstream.
*   PROBE / WINDOW HEAT: AUTO heats the probes and windows in flight, or on the ground with at
*   least one engine running; ON heats them permanently. TAT probes are never heated on the
*   ground. CAPT probes on AC ESS, F/O probes on AC 2, STBY probes on AC 1, left windows on
*   AC 1, right windows on AC 2.
*   ECAM cautions: datarefs laminar/A333/anti_ice/fws/* (A333.ecam_fws).
*****************************************************************************************
--]]

simDR_ai_on_ground		= find_dataref("sim/flightmodel/failures/onground_any")
simDR_ai_running		= find_dataref("sim/flightmodel/engine/ENGN_running")
simDR_ai_N2				= find_dataref("sim/flightmodel2/engines/N2_percent")
simDR_ai_igniter		= find_dataref("sim/cockpit2/engine/actuators/igniter_on")
simDR_ai_cowl			= find_dataref("sim/cockpit2/ice/cowling_thermal_anti_ice_per_engine")
simDR_ai_wing_l			= find_dataref("sim/cockpit2/ice/ice_surface_hot_bleed_air_left_on")
simDR_ai_wing_r			= find_dataref("sim/cockpit2/ice/ice_surface_hot_bleed_air_right_on")
simDR_ai_duct_l			= find_dataref("sim/cockpit2/bleedair/indicators/bleed_available_left")
simDR_ai_duct_r			= find_dataref("sim/cockpit2/bleedair/indicators/bleed_available_right")
simDR_ai_window			= find_dataref("sim/cockpit2/ice/ice_window_heat_on_window")
simDR_ai_ice_detect		= find_dataref("sim/cockpit2/ice/ice_detect_on")

local A320_AI_PROBE_DREFS = {
	pitot_capt = "sim/cockpit2/ice/ice_pitot_heat_on_pilot", pitot_fo = "sim/cockpit2/ice/ice_pitot_heat_on_copilot",
	pitot_stby = "sim/cockpit2/ice/ice_pitot_heat_on_standby",
	stat_capt = "sim/cockpit2/ice/ice_static_heat_on_pilot", stat_fo = "sim/cockpit2/ice/ice_static_heat_on_copilot",
	stat_stby = "sim/cockpit2/ice/ice_static_heat_on_standby",
	aoa_capt = "sim/cockpit2/ice/ice_AOA_heat_on", aoa_fo = "sim/cockpit2/ice/ice_AOA_heat_on_copilot",
	aoa_stby = "sim/cockpit2/ice/ice_AOA_heat_on_stby",
	tat_capt = "sim/cockpit2/ice/ice_TAT_heat_on", tat_fo = "sim/cockpit2/ice/ice_TAT_heat_on_copilot",
}
local A320_AI_FAIL_DREFS = {
	pitot_capt = "rel_ice_pitot_heat1", pitot_fo = "rel_ice_pitot_heat2", pitot_stby = "rel_ice_pitot_heat_stby",
	stat_capt = "rel_ice_static_heat", stat_fo = "rel_ice_static_heat2", stat_stby = "rel_ice_static_heat_stby",
	aoa_capt = "rel_ice_AOA_heat", aoa_fo = "rel_ice_AOA_heat2", aoa_stby = "rel_dice_AOA_heat3",
	tat_capt = "rel_ice_TAT_heat", tat_fo = "rel_ice_TAT_heat2",
	windshield_l = "rel_ice_window_heat", windshield_r = "rel_ice_window_heat_cop",
	window_l = "rel_ice_window_heat_l_side", window_r = "rel_ice_window_heat_r_side",
	eng1 = "rel_ice_inlet_heat", eng2 = "rel_ice_inlet_heat2", wing_l = "rel_ice_surf_heat", wing_r = "rel_ice_surf_heat2",
}
-- window heat index (ice_window_heat_on_window) and power of each heated item
local A320_AI_WINDOW = {windshield_l = 0, windshield_r = 1, window_l = 2, window_r = 3}
local A320_AI_POWER = {
	pitot_capt = "ac_ess", stat_capt = "ac_ess", aoa_capt = "ac_ess", tat_capt = "ac_ess",
	pitot_fo = "ac2", stat_fo = "ac2", aoa_fo = "ac2", tat_fo = "ac2",
	pitot_stby = "ac1", stat_stby = "ac1", aoa_stby = "ac1",
	windshield_l = "ac1", window_l = "ac1", windshield_r = "ac2", window_r = "ac2",
}

simDR_ai_probe = {}
for k, d in pairs(A320_AI_PROBE_DREFS) do simDR_ai_probe[k] = find_dataref(d) end
simDR_ai_fail = {}
for k, d in pairs(A320_AI_FAIL_DREFS) do simDR_ai_fail[k] = find_dataref("sim/operation/failures/" .. d) end
A333DR_ai_bus = {}
for _, b in ipairs({"ac1", "ac2", "ac_ess", "dc1", "dc2"}) do A333DR_ai_bus[b] = find_dataref("laminar/A333/ecam/elec320/" .. b) end

-- selections (A333.switches) and the panel outputs
A333DR_ai_eng1_sel		= find_dataref("laminar/A333/anti_ice/eng1_sel")
A333DR_ai_eng2_sel		= find_dataref("laminar/A333/anti_ice/eng2_sel")
A333DR_ai_wing_sel		= find_dataref("laminar/A333/anti_ice/wing_sel")
A333DR_ai_probe_on		= find_dataref("laminar/A333/monitors/probe_window_heat")
A333DR_ai_wing_vlv_l	= find_dataref("laminar/A333/anti_ice/status/left_wing_valve_pos")
A333DR_ai_wing_vlv_r	= find_dataref("laminar/A333/anti_ice/status/right_wing_valve_pos")

AI_eng1_valve_pos		= create_dataref("laminar/A333/anti_ice/status/eng1_valve_pos", "number")
AI_eng2_valve_pos		= create_dataref("laminar/A333/anti_ice/status/eng2_valve_pos", "number")
AI_eng1_fault			= create_dataref("laminar/A333/anti_ice/eng1_fault", "number")
AI_eng2_fault			= create_dataref("laminar/A333/anti_ice/eng2_fault", "number")
AI_wing_fault			= create_dataref("laminar/A333/anti_ice/wing_fault", "number")
AI_wing_test_time		= create_dataref("laminar/A333/anti_ice/wing_test_time", "number")		-- ground test time left, s
AI_wing_on				= create_dataref("laminar/A333/anti_ice/wing_on", "number")				-- a wing valve open (thrust limits)

local A320_AI_FWS = {"eng1_vlv_clsd", "eng2_vlv_clsd", "eng1_vlv_open", "eng2_vlv_open", "wing_l_lo_pr", "wing_r_lo_pr", "wing_lr_lo_pr",
	"pitot_capt", "pitot_fo", "pitot_stby", "stat_capt", "stat_fo", "stat_stby", "aoa_capt", "aoa_fo", "aoa_stby", "tat_capt", "tat_fo",
	"windshield_l", "windshield_r", "window_l", "window_r"}
AI_fws = {}
for _, k in ipairs(A320_AI_FWS) do AI_fws[k] = create_dataref("laminar/A333/anti_ice/fws/" .. k, "number") end

A320_ai = {eng_pos = {0, 0}, ign_set = {false, false}, wing_pos = {0, 0}, wing_sel_last = 0, test = 0}
A320_ai_lo_pr_time = {0, 0}

local VALVE_RATE = 0.5		-- valve travel 2 s
local LO_PR = 0.3			-- bleed duct pressure ratio for the wing anti-ice

local function move(pos, target)
	local step = VALVE_RATE * SIM_PERIOD
	if target > pos then return math.min(target, pos + step) end
	return math.max(target, pos - step)
end

function A320_ai_engines()
	local sel = {A333DR_ai_eng1_sel, A333DR_ai_eng2_sel}
	local fail = {simDR_ai_fail.eng1, simDR_ai_fail.eng2}
	local dc = {A333DR_ai_bus.dc1, A333DR_ai_bus.dc2}
	local st = A320_ai
	for i = 1, 2 do
		local on = sel[i] >= 0.5
		local air = simDR_ai_running[i - 1] == 1 and simDR_ai_N2[i - 1] >= 50
		local commanded = on or dc[i] < 0.5									-- de-energised open
		local target = (commanded and air and fail[i] ~= 6) and 1 or 0
		st.eng_pos[i] = move(st.eng_pos[i], target)
		local pos = st.eng_pos[i]
		simDR_ai_cowl[i - 1] = pos > 0.5 and 1 or 0
		local fault = (on and pos < 1) or (not on and pos > 0)
		-- A320neo: open valve with the pushbutton ON gives continuous ignition
		local ign = on and pos >= 1 and simDR_ai_running[i - 1] == 1
		if ign then
			simDR_ai_igniter[i - 1] = 1
		elseif st.ign_set[i] then
			simDR_ai_igniter[i - 1] = 0
		end
		st.ign_set[i] = ign
		if i == 1 then
			AI_eng1_valve_pos = pos
			AI_eng1_fault = fault and 1 or 0
		else
			AI_eng2_valve_pos = pos
			AI_eng2_fault = fault and 1 or 0
		end
		AI_fws["eng" .. i .. "_vlv_clsd"] = (on and air and pos == 0) and 1 or 0
		AI_fws["eng" .. i .. "_vlv_open"] = (not on and pos >= 1) and 1 or 0
	end
end

function A320_ai_wing()
	local st = A320_ai
	local on = A333DR_ai_wing_sel >= 0.5
	local ground = simDR_ai_on_ground == 1
	-- ground test: 30 s from the pushbutton set ON on the ground
	if on and st.wing_sel_last == 0 and ground then st.test = 30 end
	if not on or not ground then st.test = 0 end
	st.test = math.max(0, st.test - SIM_PERIOD)
	st.wing_sel_last = on and 1 or 0
	AI_wing_test_time = st.test
	local commanded = on and (not ground or st.test > 0)
	local duct = {simDR_ai_duct_l, simDR_ai_duct_r}
	local dc = {A333DR_ai_bus.dc1, A333DR_ai_bus.dc2}
	local fail = {simDR_ai_fail.wing_l, simDR_ai_fail.wing_r}
	local lo = {}
	local fault = false
	for i = 1, 2 do
		local press = duct[i] >= LO_PR
		local target = (commanded and dc[i] >= 0.5 and press and fail[i] ~= 6) and 1 or 0
		st.wing_pos[i] = move(st.wing_pos[i], target)
		local pos = st.wing_pos[i]
		-- the pressure switch is downstream of the valve: valve not open or no bleed = low pressure
		lo[i] = commanded and (pos < 1 or not press)
		fault = fault or lo[i] or (not commanded and pos > 0)
	end
	A333DR_ai_wing_vlv_l = st.wing_pos[1]
	A333DR_ai_wing_vlv_r = st.wing_pos[2]
	simDR_ai_wing_l = (st.wing_pos[1] > 0.5 and duct[1] >= LO_PR) and 1 or 0
	simDR_ai_wing_r = (st.wing_pos[2] > 0.5 and duct[2] >= LO_PR) and 1 or 0
	AI_wing_on = (simDR_ai_wing_l == 1 or simDR_ai_wing_r == 1) and 1 or 0
	AI_wing_fault = fault and 1 or 0
	-- the ECAM caution 5 s after the valve travel (and not for the ground test)
	local caution = {}
	for i = 1, 2 do
		A320_ai_lo_pr_time[i] = (lo[i] and not ground) and A320_ai_lo_pr_time[i] + SIM_PERIOD or 0
		caution[i] = A320_ai_lo_pr_time[i] > 5
	end
	AI_fws.wing_lr_lo_pr = (caution[1] and caution[2]) and 1 or 0
	AI_fws.wing_l_lo_pr = (caution[1] and not caution[2]) and 1 or 0
	AI_fws.wing_r_lo_pr = (caution[2] and not caution[1]) and 1 or 0
end

function A320_ai_probes()
	local ground = simDR_ai_on_ground == 1
	local engine = simDR_ai_running[0] == 1 or simDR_ai_running[1] == 1
	local demand = A333DR_ai_probe_on >= 0.5 or not ground or engine
	for k, b in pairs(A320_AI_POWER) do
		local want = demand and not (ground and k:sub(1, 3) == "tat")
		local heat = want and A333DR_ai_bus[b] >= 0.5
		local w = A320_AI_WINDOW[k]
		if w then simDR_ai_window[w] = heat and 1 or 0 else simDR_ai_probe[k] = heat and 1 or 0 end
		AI_fws[k] = (want and (not heat or simDR_ai_fail[k] == 6)) and 1 or 0
	end
	simDR_ai_ice_detect = 0			-- no ice detector on this A320
end

function after_physics()
	if IN_REPLAY == 1 then return end
	A320_ai_engines()
	A320_ai_wing()
	A320_ai_probes()
end
