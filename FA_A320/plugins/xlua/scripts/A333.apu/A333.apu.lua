--[[
*****************************************************************************************
* Program Script Name	:	A333.apu
*
* A320 APU (the pushbuttons are A333.switches, the lights A333.annunciators / _2). X-Plane
* spools the APU, opens its air intake flap and burns its fuel; this script runs it like the
* A320's ECB:
*   MASTER SW ON (DC BAT bus powered): the flap opens (18 s). START: latched start request;
*   the starter engages once the flap is fully open and cuts out at N 55 %. START ON until
*   AVAIL: N 95 % for 2 s, or above 99.5 %. Only with AVAIL the APU GEN connects and the APU
*   bleed valve opens (APU BLEED ON, up to 22 500 ft).
*   MASTER SW OFF: the ON and AVAIL lights go out, the GEN disconnects and the bleed valve
*   closes; if the APU bleed was used in the last 60 s it runs on for a 60 s cooling period,
*   then it stops (the flap closes as it runs down). MASTER SW ON again during the cooling
*   period keeps it running.
*   Automatic shutdown (MASTER SW FAULT until it is set OFF): APU failure, DC BAT bus lost,
*   no fuel (no flame), fire on the ground, the maintenance panel's AUTO EXTING TEST. APU FIRE
*   pushbutton out: shutdown, no FAULT. After an AUTO EXTING TEST no start until its RESET.
*   APU BLEED FAULT: X-Plane's APU bleed failure (taken as a leak), the valve closes.
*   Fuel flow (from the left inner tank): about 85 kg/h unloaded, up to 130 kg/h with the
*   bleed in use and the generator loaded.
*****************************************************************************************
--]]

simDR_apu_sw			= find_dataref("sim/cockpit2/electrical/APU_starter_switch")
simDR_apu_n				= find_dataref("sim/cockpit2/electrical/APU_N1_percent")
simDR_apu_door			= find_dataref("sim/cockpit2/electrical/APU_door")
simDR_apu_gen_on		= find_dataref("sim/cockpit2/electrical/APU_generator_on")
simDR_apu_gen_amps		= find_dataref("sim/cockpit2/electrical/APU_generator_amps")
simDR_apu_bleed_vlv		= find_dataref("sim/cockpit2/bleedair/actuators/apu_bleed")
simDR_apu_fail			= find_dataref("sim/operation/failures/rel_apu")
simDR_apu_fire			= find_dataref("sim/operation/failures/rel_apu_fire")
simDR_apu_bleed_fail	= find_dataref("sim/operation/failures/rel_APU_press")
simDR_apu_ff			= find_dataref("sim/aircraft/engine/acf_APU_fuelflow_kgh")
simDR_apu_cooldown		= find_dataref("sim/aircraft/engine/acf_APU_cooldown_time")
simDR_apu_tank			= find_dataref("sim/flightmodel/weight/m_fuel")
simDR_apu_on_ground		= find_dataref("sim/flightmodel/failures/onground_any")
simDR_apu_elevation		= find_dataref("sim/flightmodel/position/elevation")

A333DR_apu_master		= find_dataref("laminar/A333/buttons/APU_master")
A333DR_apu_start_req	= find_dataref("laminar/A333/apu/start_request")
A333DR_apu_gen_pb		= find_dataref("laminar/A333/buttons/gen_apu_pos")
A333DR_apu_bleed_pb		= find_dataref("laminar/A333/buttons/apu_bleed_pos")
A333DR_apu_fire_pb		= find_dataref("laminar/A333/fire/switches/apu_handle")
A333DR_apu_exting_test	= find_dataref("laminar/A333/maint/apu_test")			-- A333.maint320
A333DR_apu_exting_reset	= find_dataref("laminar/A333/maint/apu_reset_needed")
A333DR_apu_dc_bat		= find_dataref("laminar/A333/ecam/elec320/dc_bat")

APU_avail				= create_dataref("laminar/A333/apu/avail", "number")
APU_start_on			= create_dataref("laminar/A333/apu/start_on", "number")
APU_fault				= create_dataref("laminar/A333/apu/fault", "number")
APU_bleed_fault			= create_dataref("laminar/A333/apu/bleed_fault", "number")
APU_cooling				= create_dataref("laminar/A333/apu/cooling_time", "number")		-- cooling period left, s
APU_gen_sel				= create_dataref("laminar/A333/apu/gen_sel", "number")			-- APU GEN pushbutton ON
APU_gen_line			= create_dataref("laminar/A333/apu/gen_line", "number")			-- line contactor closed
APU_gen_fault			= create_dataref("laminar/A333/apu/gen_fault", "number")

simDR_apu_eng_gen_on	= find_dataref("sim/cockpit2/electrical/generator_on")
simDR_apu_eng_gen_fail0	= find_dataref("sim/operation/failures/rel_genera0")
simDR_apu_eng_gen_fail1	= find_dataref("sim/operation/failures/rel_genera1")
simDR_apu_N2			= find_dataref("sim/cockpit2/engine/indicators/N2_percent")
simDR_apu_gpu_on		= find_dataref("sim/cockpit/electrical/gpu_on")

A320_apu = {start = false, starter = false, avail_time = 0, avail = false, fault = false, cooling = 0,
	running = false, bleed_used = -1e9, gen_sel = true, gen_trip = false, gen_over = 0, now = 0}

function A320_apu_run()
	local st = A320_apu
	st.now = st.now + SIM_PERIOD
	local master = A333DR_apu_master >= 0.5
	local power = A333DR_apu_dc_bat >= 0.5
	local n = simDR_apu_n
	local spinning = n > 1

	-- automatic shutdown: FAULT until MASTER SW OFF
	if master and (st.running or st.start) then
		local no_flame = simDR_apu_tank[0] < 1
		if simDR_apu_fail == 6 or not power or no_flame or (simDR_apu_fire == 6 and simDR_apu_on_ground == 1)
			or A333DR_apu_exting_test == 1 then
			st.fault = true
		end
	end
	if not master then st.fault = false end
	local fire_pb = A333DR_apu_fire_pb >= 0.5

	-- manual shutdown and the cooling period
	if not master and st.running and st.cooling == 0 then
		st.cooling = (st.now - st.bleed_used < 60) and 60 or 0.01
	end
	if master then st.cooling = 0 end
	if st.cooling > 0 then st.cooling = math.max(0, st.cooling - SIM_PERIOD) end

	local keep = master and power and not st.fault and not fire_pb			-- ECB runs the APU
	local cool = st.cooling > 0 and not st.fault and not fire_pb and power
	st.running = (keep or cool) and spinning
	if not keep then st.start = false end

	-- START: latched, the starter engages once the flap is fully open, cut out at N 55 %
	if A333DR_apu_start_req == 1 then
		A333DR_apu_start_req = 0
		if keep and n < 95 and A333DR_apu_exting_reset == 0 then st.start = true end
	end
	local starter = st.start and simDR_apu_door >= 1 and n < 55
	if keep or cool then
		simDR_apu_sw = starter and 2 or 1
	else
		simDR_apu_sw = 0
	end

	-- AVAIL: N 95 % for 2 s, or above 99.5 %
	if keep and n >= 95 then st.avail_time = st.avail_time + SIM_PERIOD else st.avail_time = 0 end
	st.avail = keep and (st.avail_time >= 2 or n > 99.5)
	if st.avail then st.start = false end

	-- APU GEN: the pushbutton selection (OFF resets the protection). The line contactor closes
	-- with AVAIL unless EXT PWR or both engine generators supply (they have priority).
	local pb = A333DR_apu_gen_pb
	if pb < 0.25 then st.gen_sel = false elseif pb > 0.75 and pb < 1.1 then st.gen_sel = true end
	if not st.gen_sel then st.gen_trip = false end
	local eng_gen = {}
	for i = 0, 1 do
		eng_gen[i] = simDR_apu_eng_gen_on[i] == 1 and simDR_apu_N2[i] >= 57
			and (i == 0 and simDR_apu_eng_gen_fail0 or simDR_apu_eng_gen_fail1) ~= 6
	end
	local priority = simDR_apu_gpu_on == 1 or (eng_gen[0] and eng_gen[1])
	local line = st.gen_sel and st.avail and not st.gen_trip and not priority
	-- protection: overload (above 100 % load) for 5 s trips the generator
	st.gen_over = (line and simDR_apu_gen_amps > 333) and st.gen_over + SIM_PERIOD or 0
	if st.gen_over > 5 then st.gen_trip = true end
	simDR_apu_gen_on = line and 1 or 0
	APU_gen_sel = st.gen_sel and 1 or 0
	APU_gen_line = line and 1 or 0
	-- FAULT: protection tripped, inhibited at low APU speed
	APU_gen_fault = (st.gen_trip and st.avail) and 1 or 0

	-- APU BLEED: valve open with the pushbutton ON and AVAIL, up to 22 500 ft; leak closes it
	local leak = simDR_apu_bleed_fail == 6
	local alt_ok = simDR_apu_elevation * 3.28084 <= 22500
	local valve = A333DR_apu_bleed_pb >= 0.5 and st.avail and alt_ok and not leak
	simDR_apu_bleed_vlv = valve and 1 or 0
	if valve then st.bleed_used = st.now end
	APU_bleed_fault = leak and 1 or 0

	-- fuel flow at 100 % N: unloaded, plus bleed and generator load
	local load = math.min(1, simDR_apu_gen_amps / 260)
	simDR_apu_ff = 85 + (valve and 30 or 0) + 15 * load

	APU_avail = st.avail and 1 or 0
	APU_start_on = st.start and 1 or 0
	APU_fault = st.fault and 1 or 0
	APU_cooling = st.cooling
end

function aircraft_load()
	simDR_apu_cooldown = 1		-- the cooling period is ours; X-Plane then stops the APU at once
end

function flight_start()
	simDR_apu_cooldown = 1
end

function after_physics()
	if IN_REPLAY == 1 then return end
	A320_apu_run()
end
