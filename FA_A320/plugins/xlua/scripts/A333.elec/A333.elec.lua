--[[
*****************************************************************************************
* Program Script Name	:	A333.elec
*
* A320 electrical: galley / cabin and commercial loads, GEN / IDG faults, the ECAM ELEC page
*
*   COMMERCIAL OFF: all the commercial loads (galleys, cabin, in-seat power) are off.
*   GALY & CAB OFF: the galleys and the cabin loads are off.
*   GALY & CAB AUTO: the galleys are shed by themselves
*     - in flight with only one generator operating,
*     - on the ground with only one engine generator and neither the APU GEN nor EXT PWR.
*   AVIONICS: the A320 has no avionics switch; its avionics are powered whenever their buses are. X-Plane's own
*     avionics switch (sim/cockpit2/switches/avionics_power_on) is kept on, so that a cold & dark start, a situation
*     or a key bound to "avionics off" cannot leave the MCDU and the displays dark with the buses powered.
*     The same for X-Plane's GPS 1 / 2 power (sim/cockpit2/radios/actuators/gps_power / gps2_power), which X-Plane's
*     FMS needs: the MCDUs have no power switch either (MCDU 1 on AC ESS, MCDU 2 on AC 2).
*****************************************************************************************
--]]

A320_ELEC_GALLEY_AMPS = 40			-- per AC bus (main + secondary galley); the ECAM shows 333 A as 100 %
A320_ELEC_CABIN_AMPS = 15
A320_ELEC_COMMERCIAL_AMPS = 10		-- in-flight entertainment, in-seat power

simDR_elec_plugin_load	= find_dataref("sim/cockpit2/electrical/plugin_bus_load_amps")
simDR_elec_bus_volts	= find_dataref("sim/cockpit2/electrical/bus_volts")
simDR_elec_gen_on		= find_dataref("sim/cockpit2/electrical/generator_on")
simDR_elec_gen_fail0	= find_dataref("sim/operation/failures/rel_genera0")
simDR_elec_gen_fail1	= find_dataref("sim/operation/failures/rel_genera1")
simDR_elec_N2			= find_dataref("sim/cockpit2/engine/indicators/N2_percent")
simDR_elec_apu_gen_on	= find_dataref("sim/cockpit2/electrical/APU_generator_on")
simDR_elec_apu_N1		= find_dataref("sim/cockpit2/electrical/APU_N1_percent")
simDR_elec_gpu_on		= find_dataref("sim/cockpit/electrical/gpu_on")
simDR_elec_on_ground	= find_dataref("sim/flightmodel/failures/onground_all")
simDR_elec_avionics		= find_dataref("sim/cockpit2/switches/avionics_power_on")
simDR_elec_gps1_power	= find_dataref("sim/cockpit2/radios/actuators/gps_power")
simDR_elec_gps2_power	= find_dataref("sim/cockpit2/radios/actuators/gps2_power")

A333DR_elec_galley_pos		= find_dataref("laminar/A333/buttons/galley_pos")
A333DR_elec_commercial_pos	= find_dataref("laminar/A333/buttons/commercial_pos")

A320DR_elec_galley_shed		= create_dataref("laminar/A333/elec/galley_shed", "number")

-- GEN 1 / 2 FAULT (pushbutton ON, ENG MASTER ON, engine at idle, generator not supplying) and
-- IDG 1 / 2 oil overheat (outlet above 185 C with the engine turning, IDG connected)
simDR_elec_gen_amps		= find_dataref("sim/cockpit2/electrical/generator_amps")
simDR_elec_eng_master	= find_dataref("sim/cockpit2/engine/actuators/eng_master")
A333DR_elec_idg1_temp	= find_dataref("laminar/A333/ecam/elec/idg1_temp")
A333DR_elec_idg2_temp	= find_dataref("laminar/A333/ecam/elec/idg2_temp")
A333DR_elec_idg1_status	= find_dataref("laminar/A333/status/elec/IDG1")
A333DR_elec_idg2_status	= find_dataref("laminar/A333/status/elec/IDG2")
A320DR_elec_gen1_fault		= create_dataref("laminar/A333/elec/gen1_fault", "number")
A320DR_elec_gen2_fault		= create_dataref("laminar/A333/elec/gen2_fault", "number")
A320DR_elec_idg1_ovht		= create_dataref("laminar/A333/elec/idg1_ovht", "number")
A320DR_elec_idg2_ovht		= create_dataref("laminar/A333/elec/idg2_ovht", "number")
A320_elec_gen_fault_time = {0, 0}

function A320_elec_loads()

	local gen1 = simDR_elec_gen_on[0] == 1 and simDR_elec_gen_fail0 ~= 6 and simDR_elec_N2[0] >= 57
	local gen2 = simDR_elec_gen_on[1] == 1 and simDR_elec_gen_fail1 ~= 6 and simDR_elec_N2[1] >= 57
	local apu = simDR_elec_apu_gen_on == 1 and simDR_elec_apu_N1 >= 95
	local ext = simDR_elec_gpu_on == 1
	local eng_gens = (gen1 and 1 or 0) + (gen2 and 1 or 0)

	local shed
	if simDR_elec_on_ground == 0 then
		shed = eng_gens + (apu and 1 or 0) == 1
	else
		shed = eng_gens == 1 and not apu and not ext
	end
	A320DR_elec_galley_shed = shed and 1 or 0

	local commercial = A333DR_elec_commercial_pos >= 1
	local galy_cab = commercial and A333DR_elec_galley_pos >= 1
	local amps = (galy_cab and A320_ELEC_CABIN_AMPS or 0)
		+ ((galy_cab and not shed) and A320_ELEC_GALLEY_AMPS or 0)
		+ (commercial and A320_ELEC_COMMERCIAL_AMPS or 0)
	for bus = 0, 1 do
		simDR_elec_plugin_load[bus] = simDR_elec_bus_volts[bus] > 50 and amps or 0
	end

end

function A320_elec_faults()

	for e = 1, 2 do
		local i = e - 1
		local fault = simDR_elec_gen_on[i] == 1 and simDR_elec_eng_master[i] == 1 and simDR_elec_N2[i] >= 57
			and simDR_elec_gen_amps[i] < 10
		-- 3 s: the generator comes on line a moment after the engine reaches idle
		A320_elec_gen_fault_time[e] = fault and A320_elec_gen_fault_time[e] + SIM_PERIOD or 0
		local status = e == 1 and A333DR_elec_idg1_status or A333DR_elec_idg2_status
		local temp = e == 1 and A333DR_elec_idg1_temp or A333DR_elec_idg2_temp
		local ovht = status == 1 and simDR_elec_N2[i] > 14 and temp > 185
		if e == 1 then
			A320DR_elec_gen1_fault = A320_elec_gen_fault_time[e] > 3 and 1 or 0
			A320DR_elec_idg1_ovht = ovht and 1 or 0
		else
			A320DR_elec_gen2_fault = A320_elec_gen_fault_time[e] > 3 and 1 or 0
			A320DR_elec_idg2_ovht = ovht and 1 or 0
		end
	end

end

-- ECAM ELEC page (laminar/A333/ecam/elec320/*): bus bars 0 amber / 1 green; boxes 0 none, 1 white
-- label with values, 2 amber label with values, 3 OFF, 4 amber label, 5 white label, 6 label only;
-- lines 0 off / 1 on (battery lines 1 charging, 2 discharging); values with a colour, 0 hidden / 1 green / 2 amber
E320_dc_bat = create_dataref("laminar/A333/ecam/elec320/dc_bat", "number")
E320_dc1 = create_dataref("laminar/A333/ecam/elec320/dc1", "number")
E320_dc2 = create_dataref("laminar/A333/ecam/elec320/dc2", "number")
E320_dc_ess = create_dataref("laminar/A333/ecam/elec320/dc_ess", "number")
E320_ac1 = create_dataref("laminar/A333/ecam/elec320/ac1", "number")
E320_ac2 = create_dataref("laminar/A333/ecam/elec320/ac2", "number")
E320_ac_ess = create_dataref("laminar/A333/ecam/elec320/ac_ess", "number")
E320_bat1 = create_dataref("laminar/A333/ecam/elec320/bat1", "number")
E320_bat2 = create_dataref("laminar/A333/ecam/elec320/bat2", "number")
E320_tr1 = create_dataref("laminar/A333/ecam/elec320/tr1", "number")
E320_tr2 = create_dataref("laminar/A333/ecam/elec320/tr2", "number")
E320_ess_tr = create_dataref("laminar/A333/ecam/elec320/ess_tr", "number")
E320_emer_gen = create_dataref("laminar/A333/ecam/elec320/emer_gen", "number")
E320_gen1 = create_dataref("laminar/A333/ecam/elec320/gen1", "number")
E320_gen2 = create_dataref("laminar/A333/ecam/elec320/gen2", "number")
E320_apu_gen = create_dataref("laminar/A333/ecam/elec320/apu_gen", "number")
E320_ext_pwr = create_dataref("laminar/A333/ecam/elec320/ext_pwr", "number")
E320_bat1_line = create_dataref("laminar/A333/ecam/elec320/bat1_line", "number")
E320_bat2_line = create_dataref("laminar/A333/ecam/elec320/bat2_line", "number")
E320_dc1_dcbat = create_dataref("laminar/A333/ecam/elec320/dc1_dcbat", "number")
E320_dc2_dcbat = create_dataref("laminar/A333/ecam/elec320/dc2_dcbat", "number")
E320_dcbat_dcess = create_dataref("laminar/A333/ecam/elec320/dcbat_dcess", "number")
E320_tr1_dc1 = create_dataref("laminar/A333/ecam/elec320/tr1_dc1", "number")
E320_tr2_dc2 = create_dataref("laminar/A333/ecam/elec320/tr2_dc2", "number")
E320_esstr_dcess = create_dataref("laminar/A333/ecam/elec320/esstr_dcess", "number")
E320_ac1_tr1 = create_dataref("laminar/A333/ecam/elec320/ac1_tr1", "number")
E320_ac2_tr2 = create_dataref("laminar/A333/ecam/elec320/ac2_tr2", "number")
E320_acess_esstr = create_dataref("laminar/A333/ecam/elec320/acess_esstr", "number")
E320_emergen_acess = create_dataref("laminar/A333/ecam/elec320/emergen_acess", "number")
E320_ac1_acess = create_dataref("laminar/A333/ecam/elec320/ac1_acess", "number")
E320_ac2_acess = create_dataref("laminar/A333/ecam/elec320/ac2_acess", "number")
E320_gen1_ac1 = create_dataref("laminar/A333/ecam/elec320/gen1_ac1", "number")
E320_gen2_ac2 = create_dataref("laminar/A333/ecam/elec320/gen2_ac2", "number")
E320_tie_l = create_dataref("laminar/A333/ecam/elec320/tie_l", "number")
E320_tie_m = create_dataref("laminar/A333/ecam/elec320/tie_m", "number")
E320_tie_r = create_dataref("laminar/A333/ecam/elec320/tie_r", "number")
E320_apu_tie = create_dataref("laminar/A333/ecam/elec320/apu_tie", "number")
E320_ext_tie = create_dataref("laminar/A333/ecam/elec320/ext_tie", "number")
E320_tie_ac1 = create_dataref("laminar/A333/ecam/elec320/tie_ac1", "number")
E320_tie_ac2 = create_dataref("laminar/A333/ecam/elec320/tie_ac2", "number")
E320_stat_inv = create_dataref("laminar/A333/ecam/elec320/stat_inv", "number")
E320_ac_ess_shed = create_dataref("laminar/A333/ecam/elec320/ac_ess_shed", "number")
E320_dc_ess_shed = create_dataref("laminar/A333/ecam/elec320/dc_ess_shed", "number")
E320_idg1_disc = create_dataref("laminar/A333/ecam/elec320/idg1_disc", "number")
E320_idg2_disc = create_dataref("laminar/A333/ecam/elec320/idg2_disc", "number")
E320_galley_shed = create_dataref("laminar/A333/ecam/elec320/galley_shed", "number")
E320_bat1_v = create_dataref("laminar/A333/ecam/elec320/bat1_v", "number")
E320_bat1_v_c = create_dataref("laminar/A333/ecam/elec320/bat1_v_c", "number")
E320_bat1_a = create_dataref("laminar/A333/ecam/elec320/bat1_a", "number")
E320_bat1_a_c = create_dataref("laminar/A333/ecam/elec320/bat1_a_c", "number")
E320_bat2_v = create_dataref("laminar/A333/ecam/elec320/bat2_v", "number")
E320_bat2_v_c = create_dataref("laminar/A333/ecam/elec320/bat2_v_c", "number")
E320_bat2_a = create_dataref("laminar/A333/ecam/elec320/bat2_a", "number")
E320_bat2_a_c = create_dataref("laminar/A333/ecam/elec320/bat2_a_c", "number")
E320_tr1_v = create_dataref("laminar/A333/ecam/elec320/tr1_v", "number")
E320_tr1_v_c = create_dataref("laminar/A333/ecam/elec320/tr1_v_c", "number")
E320_tr1_a = create_dataref("laminar/A333/ecam/elec320/tr1_a", "number")
E320_tr1_a_c = create_dataref("laminar/A333/ecam/elec320/tr1_a_c", "number")
E320_tr2_v = create_dataref("laminar/A333/ecam/elec320/tr2_v", "number")
E320_tr2_v_c = create_dataref("laminar/A333/ecam/elec320/tr2_v_c", "number")
E320_tr2_a = create_dataref("laminar/A333/ecam/elec320/tr2_a", "number")
E320_tr2_a_c = create_dataref("laminar/A333/ecam/elec320/tr2_a_c", "number")
E320_ess_tr_v = create_dataref("laminar/A333/ecam/elec320/ess_tr_v", "number")
E320_ess_tr_v_c = create_dataref("laminar/A333/ecam/elec320/ess_tr_v_c", "number")
E320_ess_tr_a = create_dataref("laminar/A333/ecam/elec320/ess_tr_a", "number")
E320_ess_tr_a_c = create_dataref("laminar/A333/ecam/elec320/ess_tr_a_c", "number")
E320_emer_gen_v = create_dataref("laminar/A333/ecam/elec320/emer_gen_v", "number")
E320_emer_gen_v_c = create_dataref("laminar/A333/ecam/elec320/emer_gen_v_c", "number")
E320_emer_gen_hz = create_dataref("laminar/A333/ecam/elec320/emer_gen_hz", "number")
E320_emer_gen_hz_c = create_dataref("laminar/A333/ecam/elec320/emer_gen_hz_c", "number")
E320_gen1_load = create_dataref("laminar/A333/ecam/elec320/gen1_load", "number")
E320_gen1_load_c = create_dataref("laminar/A333/ecam/elec320/gen1_load_c", "number")
E320_gen1_v = create_dataref("laminar/A333/ecam/elec320/gen1_v", "number")
E320_gen1_v_c = create_dataref("laminar/A333/ecam/elec320/gen1_v_c", "number")
E320_gen1_hz = create_dataref("laminar/A333/ecam/elec320/gen1_hz", "number")
E320_gen1_hz_c = create_dataref("laminar/A333/ecam/elec320/gen1_hz_c", "number")
E320_gen2_load = create_dataref("laminar/A333/ecam/elec320/gen2_load", "number")
E320_gen2_load_c = create_dataref("laminar/A333/ecam/elec320/gen2_load_c", "number")
E320_gen2_v = create_dataref("laminar/A333/ecam/elec320/gen2_v", "number")
E320_gen2_v_c = create_dataref("laminar/A333/ecam/elec320/gen2_v_c", "number")
E320_gen2_hz = create_dataref("laminar/A333/ecam/elec320/gen2_hz", "number")
E320_gen2_hz_c = create_dataref("laminar/A333/ecam/elec320/gen2_hz_c", "number")
E320_apu_gen_load = create_dataref("laminar/A333/ecam/elec320/apu_gen_load", "number")
E320_apu_gen_load_c = create_dataref("laminar/A333/ecam/elec320/apu_gen_load_c", "number")
E320_apu_gen_v = create_dataref("laminar/A333/ecam/elec320/apu_gen_v", "number")
E320_apu_gen_v_c = create_dataref("laminar/A333/ecam/elec320/apu_gen_v_c", "number")
E320_apu_gen_hz = create_dataref("laminar/A333/ecam/elec320/apu_gen_hz", "number")
E320_apu_gen_hz_c = create_dataref("laminar/A333/ecam/elec320/apu_gen_hz_c", "number")
E320_ext_pwr_v = create_dataref("laminar/A333/ecam/elec320/ext_pwr_v", "number")
E320_ext_pwr_v_c = create_dataref("laminar/A333/ecam/elec320/ext_pwr_v_c", "number")
E320_ext_pwr_hz = create_dataref("laminar/A333/ecam/elec320/ext_pwr_hz", "number")
E320_ext_pwr_hz_c = create_dataref("laminar/A333/ecam/elec320/ext_pwr_hz_c", "number")
E320_idg1_temp = create_dataref("laminar/A333/ecam/elec320/idg1_temp", "number")
E320_idg1_temp_c = create_dataref("laminar/A333/ecam/elec320/idg1_temp_c", "number")
E320_idg2_temp = create_dataref("laminar/A333/ecam/elec320/idg2_temp", "number")
E320_idg2_temp_c = create_dataref("laminar/A333/ecam/elec320/idg2_temp_c", "number")

simDR_elec_bus_amps		= find_dataref("sim/cockpit2/electrical/bus_load_amps")
simDR_elec_cross_tie	= find_dataref("sim/cockpit2/electrical/cross_tie")
simDR_elec_ess_ties		= find_dataref("sim/aircraft/electrical/essential_ties")
simDR_elec_bat_on		= find_dataref("sim/cockpit2/electrical/battery_on")
simDR_elec_bat_volts	= find_dataref("sim/cockpit2/electrical/battery_voltage_actual_volts")
simDR_elec_bat_amps		= find_dataref("sim/cockpit2/electrical/battery_amps")
simDR_elec_bat_fail0	= find_dataref("sim/operation/failures/rel_batter0")
simDR_elec_bat_fail1	= find_dataref("sim/operation/failures/rel_batter1")
simDR_elec_apu_amps		= find_dataref("sim/cockpit2/electrical/APU_generator_amps")
simDR_elec_apu_master	= find_dataref("sim/cockpit2/electrical/APU_starter_switch")
simDR_elec_apu_fail		= find_dataref("sim/operation/failures/rel_apu")
simDR_elec_rat			= find_dataref("sim/cockpit2/hydraulics/actuators/ram_air_turbine_on")
simDR_elec_ias			= find_dataref("sim/flightmodel/position/indicated_airspeed")
A333DR_elec_gen1_volts	= find_dataref("laminar/A333/ecam/gen1_volts")
A333DR_elec_gen1_hz		= find_dataref("laminar/A333/ecam/gen1_hz")
A333DR_elec_gen2_volts	= find_dataref("laminar/A333/ecam/gen2_volts")
A333DR_elec_gen2_hz		= find_dataref("laminar/A333/ecam/gen2_hz")
A333DR_elec_apu_volts	= find_dataref("laminar/A333/ecam/apu_volts")
A333DR_elec_apu_hz		= find_dataref("laminar/A333/ecam/apu_hz")
A333DR_elec_apu_avail	= find_dataref("laminar/A333/apu/avail")
A333DR_elec_apu_master	= find_dataref("laminar/A333/buttons/APU_master")
A333DR_elec_apu_gen_sel	= find_dataref("laminar/A333/apu/gen_sel")
A333DR_elec_apu_gen_fault = find_dataref("laminar/A333/apu/gen_fault")
A333DR_elec_tr1_volts	= find_dataref("laminar/A333/ecam/elec/tr1_volts")
A333DR_elec_tr2_volts	= find_dataref("laminar/A333/ecam/elec/tr2_volts")
A333DR_elec_ess_tr_volts = find_dataref("laminar/A333/ecam/elec/ess_tr_volts")
A333DR_elec_gpu_avail	= find_dataref("laminar/A333/status/GPU_avail")
A333DR_elec_gen1_pb		= find_dataref("laminar/A333/buttons/gen1_pos")
A333DR_elec_gen2_pb		= find_dataref("laminar/A333/buttons/gen2_pos")
A333DR_elec_gen1_line	= find_dataref("laminar/A333/buttons/elec/gen1_line")
A333DR_elec_emer_test	= find_dataref("laminar/A333/buttons/elec/emer_gen_test_pos")
simDR_elec_blue_psi		= find_dataref("sim/cockpit2/hydraulics/indicators/hydraulic_pressure_3")
A320DR_elec_rat_emer_gen_fault	= create_dataref("laminar/A333/elec/rat_emer_gen_fault", "number")
A320DR_elec_galley_fault		= create_dataref("laminar/A333/elec/galley_fault", "number")
A320_elec_gen1_line_last = 1

local function colour(ok) return ok and 1 or 2 end

function A320_elec_gen1_line()
	if A333DR_elec_gen1_line == 0 then
		simDR_elec_gen_on[0] = 0
	elseif A320_elec_gen1_line_last == 0 then
		simDR_elec_gen_on[0] = A333DR_elec_gen1_pb >= 0.5 and 1 or 0
	end
	A320_elec_gen1_line_last = A333DR_elec_gen1_line
end

function A320_elec_page()

	local ac1 = simDR_elec_bus_volts[0] > 100
	local ac2 = simDR_elec_bus_volts[1] > 100
	local ess_ac = simDR_elec_bus_volts[3] > 100
	local in_flight = simDR_elec_on_ground == 0
	local gen1 = simDR_elec_gen_on[0] == 1 and simDR_elec_gen_fail0 ~= 6 and simDR_elec_N2[0] >= 57
	local gen2 = simDR_elec_gen_on[1] == 1 and simDR_elec_gen_fail1 ~= 6 and simDR_elec_N2[1] >= 57
	local apu_up = simDR_elec_apu_master >= 1 and simDR_elec_apu_N1 >= 95 and simDR_elec_apu_fail ~= 6
	local apu = simDR_elec_apu_gen_on == 1 and apu_up
	local ext = simDR_elec_gpu_on == 1
	local bat_on = {simDR_elec_bat_on[0] == 1 and simDR_elec_bat_fail0 ~= 6, simDR_elec_bat_on[1] == 1 and simDR_elec_bat_fail1 ~= 6}

	-- who feeds AC 1 / AC 2: own generator, then EXT PWR, then the APU, then the other generator
	-- through the bus tie (positions along the tie line: 1 GEN 1, 2 APU, 3 EXT, 4 GEN 2)
	local function feeder(own, own_pos, other, other_pos)
		if own then return own_pos end
		if ext then return 3 end
		if apu then return 2 end
		if other and simDR_elec_cross_tie == 1 then return other_pos end
		return nil
	end
	local f1 = ac1 and feeder(gen1, 1, gen2, 4) or nil
	local f2 = ac2 and feeder(gen2, 4, gen1, 1) or nil
	local seg = {false, false, false}		-- tie line: 1 GEN 1-APU, 2 APU-EXT, 3 EXT-GEN 2
	local function span(a, b)
		if not a or a == b then return end
		for k = math.min(a, b), math.max(a, b) - 1 do seg[k] = true end
	end
	span(f1, 1)
	span(f2, 4)
	E320_tie_l = seg[1] and 1 or 0
	E320_tie_m = seg[2] and 1 or 0
	E320_tie_r = seg[3] and 1 or 0
	E320_apu_tie = (f1 == 2 or f2 == 2) and 1 or 0
	E320_ext_tie = (f1 == 3 or f2 == 3) and 1 or 0
	E320_tie_ac1 = (f1 and f1 ~= 1) and 1 or 0
	E320_tie_ac2 = (f2 and f2 ~= 4) and 1 or 0
	E320_gen1_ac1 = (gen1 and ac1) and 1 or 0
	E320_gen2_ac2 = (gen2 and ac2) and 1 or 0

	-- emergency generator (RAT) and static inverter. EMER GEN TEST: the emergency generator
	-- (blue hydraulics pressurised) or else the static inverter takes AC ESS and DC ESS
	local test = A333DR_elec_emer_test >= 0.5
	local blue = simDR_elec_blue_psi >= 2000
	local emer_gen = (simDR_elec_rat == 1 and simDR_elec_ias > 100 and not ac1 and not ac2) or (test and blue)
	local stat_inv = (not ac1 and not ac2 and not emer_gen and in_flight and (bat_on[1] or bat_on[2]))
		or (test and not blue and (bat_on[1] or bat_on[2]))
	-- RAT & EMER GEN FAULT: the emergency generator not supplying with AC 1 and AC 2 lost (in flight)
	A320DR_elec_rat_emer_gen_fault = (in_flight and not ac1 and not ac2 and not emer_gen) and 1 or 0
	-- GALY & CAB FAULT: a generator above its rated load
	A320DR_elec_galley_fault = (simDR_elec_gen_amps[0] > 333 or simDR_elec_gen_amps[1] > 333 or simDR_elec_apu_amps > 333) and 1 or 0
	E320_emer_gen = emer_gen and 1 or 6		-- box and values only while it runs
	E320_emer_gen_v = emer_gen and 115 or 0
	E320_emer_gen_hz = emer_gen and 400 or 0
	E320_emer_gen_v_c = emer_gen and 1 or 0
	E320_emer_gen_hz_c = emer_gen and 1 or 0
	E320_stat_inv = stat_inv and 1 or 0
	E320_ac_ess_shed = stat_inv and 1 or 0
	E320_dc_ess_shed = stat_inv and 1 or 0

	-- AC buses; AC ESS from AC 1 (or AC 2 with AC ESS FEED ALTN), EMER GEN or STAT INV
	E320_ac1 = ac1 and 1 or 0
	E320_ac2 = ac2 and 1 or 0
	local ac_ess = ess_ac or stat_inv
	E320_ac_ess = ac_ess and 1 or 0
	local from_ac2 = ess_ac and not emer_gen and simDR_elec_ess_ties == 2 and ac2
	E320_ac1_acess = (ess_ac and not emer_gen and not from_ac2 and ac1) and 1 or 0
	E320_ac2_acess = from_ac2 and 1 or 0
	E320_emergen_acess = emer_gen and 1 or 0

	-- TRs: TR 1 and TR 2 from AC 1 / AC 2; the ESS TR takes over DC ESS when one of them is lost
	local tr1, tr2 = ac1, ac2
	local ess_tr = ac_ess and not stat_inv and (not tr1 or not tr2 or emer_gen)
	local function tr_amps(bus) return math.max(0, simDR_elec_bus_amps[bus] - simDR_elec_plugin_load[bus]) * 0.8 end
	E320_tr1 = tr1 and 1 or 4
	E320_tr2 = tr2 and 1 or 4
	E320_ess_tr = ess_tr and 1 or 6			-- box and values only while it supplies
	E320_tr1_v = tr1 and A333DR_elec_tr1_volts or 0
	E320_tr1_a = tr1 and tr_amps(0) or 0
	E320_tr2_v = tr2 and A333DR_elec_tr2_volts or 0
	E320_tr2_a = tr2 and tr_amps(1) or 0
	E320_ess_tr_v = ess_tr and A333DR_elec_ess_tr_volts or 0
	E320_ess_tr_a = ess_tr and tr_amps(3) * 0.5 or 0
	E320_tr1_v_c = tr1 and colour(E320_tr1_v >= 25 and E320_tr1_v <= 31) or 0
	E320_tr1_a_c = tr1 and colour(E320_tr1_a > 5) or 0
	E320_tr2_v_c = tr2 and colour(E320_tr2_v >= 25 and E320_tr2_v <= 31) or 0
	E320_tr2_a_c = tr2 and colour(E320_tr2_a > 5) or 0
	E320_ess_tr_v_c = ess_tr and colour(E320_ess_tr_v >= 25 and E320_ess_tr_v <= 31) or 0
	E320_ess_tr_a_c = ess_tr and colour(E320_ess_tr_a > 5) or 0
	E320_ac1_tr1 = tr1 and 1 or 0
	E320_ac2_tr2 = tr2 and 1 or 0
	E320_acess_esstr = ess_tr and 1 or 0
	E320_tr1_dc1 = tr1 and 1 or 0
	E320_tr2_dc2 = tr2 and 1 or 0
	E320_esstr_dcess = ess_tr and 1 or 0

	-- DC buses: DC BAT from DC 1 (DC 2 when TR 1 is lost), DC ESS from DC BAT or the ESS TR
	local dc1 = tr1 or tr2
	local dc2 = tr2 or tr1
	local dc_bat = dc1 or dc2 or bat_on[1] or bat_on[2]
	E320_dc1 = dc1 and 1 or 0
	E320_dc2 = dc2 and 1 or 0
	E320_dc_bat = dc_bat and 1 or 0
	E320_dc_ess = (dc_bat or ess_tr) and 1 or 0
	E320_dc1_dcbat = tr1 and 1 or 0
	E320_dc2_dcbat = (tr2 and not tr1) and 1 or 0
	E320_dcbat_dcess = (dc_bat and not ess_tr) and 1 or 0

	-- batteries: the line shows the current, green arrow to the battery when charging, amber to
	-- DC BAT when discharging
	for b = 1, 2 do
		local i = b - 1
		local amps = simDR_elec_bat_amps[i]
		local failed = (b == 1 and simDR_elec_bat_fail0 or simDR_elec_bat_fail1) == 6
		local box_state = failed and 2 or (simDR_elec_bat_on[i] == 1 and 1 or 3)
		local line_state = (bat_on[b] and amps > 1) and 1 or ((bat_on[b] and amps < -1) and 2 or 0)
		local v = simDR_elec_bat_volts[i]
		local v_c = box_state ~= 3 and colour(v >= 25 and v <= 31) or 0
		local a_c = box_state ~= 3 and colour(amps > -5) or 0
		if b == 1 then
			E320_bat1, E320_bat1_line = box_state, line_state
			E320_bat1_v, E320_bat1_a, E320_bat1_v_c, E320_bat1_a_c = v, math.abs(amps), v_c, a_c
		else
			E320_bat2, E320_bat2_line = box_state, line_state
			E320_bat2_v, E320_bat2_a, E320_bat2_v_c, E320_bat2_a_c = v, math.abs(amps), v_c, a_c
		end
	end

	-- generators
	local function gen_box(pb_on, online)
		if not pb_on then return 3 end
		return online and 1 or 4
	end
	local function v_ok(v) return v >= 110 and v <= 120 end
	local function hz_ok(hz) return hz >= 390 and hz <= 410 end
	-- running generators: GEN 1 LINE OFF leaves generator 1 running off the line
	local gen1_run = A333DR_elec_gen1_pb >= 0.5 and simDR_elec_gen_fail0 ~= 6 and simDR_elec_N2[0] >= 57
	local gen2_run = A333DR_elec_gen2_pb >= 0.5 and simDR_elec_gen_fail1 ~= 6 and simDR_elec_N2[1] >= 57
	gen1, gen2 = gen1_run, gen2_run
	E320_gen1 = gen_box(A333DR_elec_gen1_pb >= 0.5, gen1)
	E320_gen1_load = simDR_elec_gen_amps[0] / 333 * 100
	E320_gen1_v = A333DR_elec_gen1_volts
	E320_gen1_hz = A333DR_elec_gen1_hz
	E320_gen1_load_c = gen1 and colour(E320_gen1_load <= 100) or 0
	E320_gen1_v_c = gen1 and colour(v_ok(E320_gen1_v)) or 0
	E320_gen1_hz_c = gen1 and colour(hz_ok(E320_gen1_hz)) or 0
	E320_gen2 = gen_box(A333DR_elec_gen2_pb >= 0.5, gen2)
	E320_gen2_load = simDR_elec_gen_amps[1] / 333 * 100
	E320_gen2_v = A333DR_elec_gen2_volts
	E320_gen2_hz = A333DR_elec_gen2_hz
	E320_gen2_load_c = gen2 and colour(E320_gen2_load <= 100) or 0
	E320_gen2_v_c = gen2 and colour(v_ok(E320_gen2_v)) or 0
	E320_gen2_hz_c = gen2 and colour(hz_ok(E320_gen2_hz)) or 0

	-- APU GEN: the box comes with the APU MASTER SW; OFF with the pushbutton OFF, amber with the
	-- protection tripped, values with APU AVAIL (load 0 while EXT PWR / engine generators supply)
	local apu_avail = A333DR_elec_apu_avail == 1
	if A333DR_elec_apu_master < 0.5 then
		E320_apu_gen = 6
	elseif A333DR_elec_apu_gen_sel < 0.5 then
		E320_apu_gen = 3
	elseif A333DR_elec_apu_gen_fault == 1 then
		E320_apu_gen = 4
	else
		E320_apu_gen = apu_avail and 1 or 5
	end
	apu = apu_avail
	E320_apu_gen_load = simDR_elec_apu_amps / 333 * 100
	E320_apu_gen_v = A333DR_elec_apu_volts
	E320_apu_gen_hz = A333DR_elec_apu_hz
	E320_apu_gen_load_c = apu and colour(E320_apu_gen_load <= 100) or 0
	E320_apu_gen_v_c = apu and colour(v_ok(E320_apu_gen_v)) or 0
	E320_apu_gen_hz_c = apu and colour(hz_ok(E320_apu_gen_hz)) or 0

	-- EXT PWR: shown with the ground power connected
	local ext_avail = ext or A333DR_elec_gpu_avail == 1
	E320_ext_pwr = ext_avail and 1 or 0
	E320_ext_pwr_v = ext_avail and 115 or 0
	E320_ext_pwr_hz = ext_avail and 400 or 0
	E320_ext_pwr_v_c = ext_avail and 1 or 0
	E320_ext_pwr_hz_c = ext_avail and 1 or 0

	-- IDGs
	E320_idg1_temp = A333DR_elec_idg1_temp
	E320_idg2_temp = A333DR_elec_idg2_temp
	E320_idg1_temp_c = colour(A333DR_elec_idg1_temp < 185)
	E320_idg2_temp_c = colour(A333DR_elec_idg2_temp < 185)
	E320_idg1_disc = A333DR_elec_idg1_status == 0 and 1 or 0
	E320_idg2_disc = A333DR_elec_idg2_status == 0 and 1 or 0

	E320_galley_shed = A320DR_elec_galley_shed

end

function after_physics()
	if IN_REPLAY == 1 then return end
	if simDR_elec_avionics ~= 1 then simDR_elec_avionics = 1 end		-- no avionics switch on the A320
	if simDR_elec_gps1_power ~= 1 then simDR_elec_gps1_power = 1 end		-- nor an MCDU power switch
	if simDR_elec_gps2_power ~= 1 then simDR_elec_gps2_power = 1 end
	A320_elec_gen1_line()
	A320_elec_loads()
	A320_elec_faults()
	A320_elec_page()
end
