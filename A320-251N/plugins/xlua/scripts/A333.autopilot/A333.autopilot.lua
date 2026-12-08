--[[
*****************************************************************************************
* Program Script Name	:	A333.autopilot
* Author Name			:	Alex Unruh
*
*   Revisions:
*   -- DATE --	--- REV NO ---		--- DESCRIPTION ---
*   2021-06-16	0.01a				Start of Dev
*
*
*
*
*****************************************************************************************
*        COPYRIGHT © 2021, 2022 Alex Unruh / LAMINAR RESEARCH - ALL RIGHTS RESERVED	    *
*****************************************************************************************
--]]


--*************************************************************************************--
--** 					              XLUA GLOBALS              				     **--
--*************************************************************************************--

--[[

SIM_PERIOD - this contains the duration of the current frame in seconds (so it is alway a
fraction).  Use this to normalize rates,  e.g. to add 3 units of fuel per second in a
per-frame callback you’d do fuel = fuel + 3 * SIM_PERIOD.

IN_REPLAY - evaluates to 0 if replay is off, 1 if replay mode is on

--]]


--*************************************************************************************--
--** 					               CONSTANTS                    				 **--
--*************************************************************************************--



--*************************************************************************************--
--** 					            GLOBAL VARIABLES                				 **--
--*************************************************************************************--



--*************************************************************************************--
--** 					            LOCAL VARIABLES                 				 **--
--*************************************************************************************--

local vvi_fpa_timer_running = 0
local vvi_fpa_timer_count = 0
local hdg_timer_running = 0
local hdg_timer_count = 0
local single_engine_status = 0

--*************************************************************************************--
--** 				                X-PLANE DATAREFS            			    	 **--
--*************************************************************************************--

simDR_startup_running               = find_dataref("sim/operation/prefs/startup_running")

simDR_gear_on_ground				= find_dataref("sim/flightmodel2/gear/on_ground[1]")

-- AUTOPILOT --

simDR_alt_step_size					= find_dataref("sim/aircraft/autopilot/alt_step_ft")
simDR_autothrottle_mode				= find_dataref("sim/cockpit2/autopilot/autothrottle_enabled")

simDR_capt_hsi						= find_dataref("sim/cockpit2/radios/actuators/HSI_source_select_pilot")
simDR_fo_hsi						= find_dataref("sim/cockpit2/radios/actuators/HSI_source_select_copilot")

simDR_speed_window_open				= find_dataref("sim/cockpit2/autopilot/vnav_speed_window_open")

simDR_gpss_status					= find_dataref("sim/cockpit2/autopilot/gpss_status")
simDR_heading_mode					= find_dataref("sim/cockpit2/autopilot/heading_mode")
simDR_vertical_mode					= find_dataref("sim/cockpit2/autopilot/altitude_mode") -- 4 or 19 for modes visible

simDR_fms_vnav						= find_dataref("sim/cockpit2/autopilot/fms_vnav")

simDR_trk_fpa_mode					= find_dataref("sim/cockpit2/autopilot/trk_fpa")
simDR_hdg_setting					= find_dataref("sim/cockpit2/autopilot/heading_dial_deg_mag_pilot")
simDR_vvi_setting					= find_dataref("sim/cockpit2/autopilot/vvi_dial_fpm")
simDR_fpa_setting					= find_dataref("sim/cockpit2/autopilot/fpa")
simDR_vvi_status					= find_dataref("sim/cockpit2/autopilot/vvi_status")
simDR_fpa_status					= find_dataref("sim/cockpit2/autopilot/fpa_status")
simDR_current_heading				= find_dataref("sim/cockpit2/gauges/indicators/heading_AHARS_deg_mag_pilot")

simDR_fadec_mode_eng1				= find_dataref("sim/flightmodel/engine/ENGN_fadec_pow_req[0]")
simDR_fadec_mode_eng2				= find_dataref("sim/flightmodel/engine/ENGN_fadec_pow_req[1]")
simDR_eng1_N2						= find_dataref("sim/flightmodel2/engines/N2_percent[0]")
simDR_eng2_N2						= find_dataref("sim/flightmodel2/engines/N2_percent[1]")

--*************************************************************************************--
--** 				              FIND CUSTOM DATAREFS             			    	 **--
--*************************************************************************************--

--A333_alt_star_flag					= find_dataref("laminar/A333/AP_flags/alt_star") -- 0 = no capture mode, 1 = capture mode triggered  -- SEE NEW LOGIC IN A333.systems

--*************************************************************************************--
--** 				        CREATE READ-ONLY CUSTOM DATAREFS               	         **--
--*************************************************************************************--

A333_spd_mach_pos					= create_dataref("laminar/A333/autopilot/spd_mach_pos", "number")
A333_hdgtrk_vsfpa_pos				= create_dataref("laminar/A333/autopilot/hdgtrk_vsfpa_pos", "number")
A333_metric_alt_pos					= create_dataref("laminar/A333/autopilot/metric_alt_pos", "number")
A333_alt_step_knob_pos				= create_dataref("laminar/A333/autopilot/alt_step_knob_pos", "number")
A333_ap1_pos						= create_dataref("laminar/A333/autopilot/ap1_pos", "number")
A333_ap2_pos						= create_dataref("laminar/A333/autopilot/ap2_pos", "number")
A333_athrottle_pos					= create_dataref("laminar/A333/autopilot/athrottle_pos", "number")
A333_loc_pos						= create_dataref("laminar/A333/autopilot/loc_pos", "number")
A333_alt_pos						= create_dataref("laminar/A333/autopilot/alt_pos", "number")
A333_appr_pos						= create_dataref("laminar/A333/autopilot/appr_pos", "number")

A333_a_thr_discon_thr1_pos			= create_dataref("laminar/A333/autopilot/a_thr_thr1_discon_pos", "number")
A333_a_thr_discon_thr2_pos			= create_dataref("laminar/A333/autopilot/a_thr_thr2_discon_pos", "number")
A333_capt_priority_pos				= create_dataref("laminar/A333/buttons/capt_priority_pos", "number")
A333_fo_priority_pos				= create_dataref("laminar/A333/buttons/fo_priority_pos", "number")

A333_speed_knob_pos					= create_dataref("laminar/A333/autopilot/knobs/speed_pos", "number")
A333_heading_knob_pos				= create_dataref("laminar/A333/autopilot/knobs/heading_pos", "number")
A333_altitude_knob_pos				= create_dataref("laminar/A333/autopilot/knobs/altitude_pos", "number")
A333_vertical_knob_pos				= create_dataref("laminar/A333/autopilot/knobs/vertical_pos", "number")

A333_speed_push_pos					= create_dataref("laminar/A333/autopilot/knobs/speed_push_pos", "number")
A333_heading_push_pos				= create_dataref("laminar/A333/autopilot/knobs/heading_push_pos", "number")
A333_altitude_push_pos				= create_dataref("laminar/A333/autopilot/knobs/altitude_push_pos", "number")
A333_vertical_push_pos				= create_dataref("laminar/A333/autopilot/knobs/vertical_push_pos", "number")

A333_metric_alt_mode				= create_dataref("laminar/A333/autopilot/metric_mode", "number")

A333_VVI_window_open				= create_dataref("laminar/A333/autopilot/vvi_fpa_window_open", "number")
A333_hdg_window_open				= create_dataref("laminar/A333/autopilot/hdg_window_open", "number")

---- AI ---------------------------------------------------------------------------------

A333DR_init_autopilot_CD           	= create_dataref("laminar/A333/init_CD/autopilot", "number")

--*************************************************************************************--
--** 				       READ-WRITE CUSTOM DATAREF HANDLERS     	        	     **--
--*************************************************************************************--


--*************************************************************************************--
--** 				       CREATE READ-WRITE CUSTOM DATAREFS                         **--
--*************************************************************************************--


--*************************************************************************************--
--** 				              FIND CUSTOM COMMANDS                   	    	 **--
--*************************************************************************************--


--*************************************************************************************--
--** 				             X-PLANE COMMAND HANDLERS               	    	 **--
--*************************************************************************************--


function A333_trkfpa_toggle_beforeCMDhandler(phase, duration) end
function A333_spd_mach_toggle_handler(phase, duration)
    if phase == 0 then
        local is_mach = simDR_exped_is_mach
        local spd = simDR_spd_dial
        local ias = simDR_ias_kts
        local mach = simDR_mach_no
        if ias > 0 and mach > 0 and spd > 0 then
            local ratio = mach / ias
            if is_mach == 0 then
                simDR_spd_dial = spd * ratio
            else
                simDR_spd_dial = spd / ratio
            end
        end
        simDR_exped_is_mach = is_mach == 0 and 1 or 0
        simDR_exped_is_mach_legacy = simDR_exped_is_mach
    end
end
function A333_ap1_toggle_beforeCMDhandler(phase, duration) if phase == 0 then A320_ap_before(1) end end
function A333_ap2_toggle_beforeCMDhandler(phase, duration) if phase == 0 then A320_ap_before(2) end end
function A333_loc_toggle_beforeCMDhandler(phase, duration) end
function A333_appr_toggle_beforeCMDhandler(phase, duration) end
function A333_alt_toggle_beforeCMDhandler(phase, duration) end

function A333_capt_priority_push_beforeCMDhandler(phase, duration) end
function A333_fo_priority_push_beforeCMDhandler(phase, duration) end

function A333_trkfpa_toggle_afterCMDhandler(phase, duration)
	if phase == 0 then
		A333_hdgtrk_vsfpa_pos = 1
	elseif phase == 2 then
		A333_hdgtrk_vsfpa_pos = 0
	end
end

function A333_ap1_toggle_afterCMDhandler(phase, duration)
	if phase == 0 then
		A320_ap_after(1)
		A333_ap1_pos = 1
	elseif phase == 2 then
		A333_ap1_pos = 0
	end
end

function A333_ap2_toggle_afterCMDhandler(phase, duration)
	if phase == 0 then
		A320_ap_after(2)
		A333_ap2_pos = 1
	elseif phase == 2 then
		A333_ap2_pos = 0
	end
end

function A333_loc_toggle_afterCMDhandler(phase, duration)
	if phase == 0 then
		A333_loc_pos = 1
	elseif phase == 2 then
		A333_loc_pos = 0
	end
end

function A333_appr_toggle_afterCMDhandler(phase, duration)
	if phase == 0 then
		A333_appr_pos = 1
		-- A333_alt_star_flag = 0 -- SEE NEW LOGIC IN A333.systems
	elseif phase == 2 then
		A333_appr_pos = 0
	end
end

function A333_alt_toggle_afterCMDhandler(phase, duration)
	if phase == 0 then
		A333_alt_pos = 1
		--A333_alt_star_flag = 0 -- SEE NEW LOGIC IN A333.systems
	elseif phase == 2 then
		A333_alt_pos = 0
	end
end

function A333_capt_priority_push_afterCMDhandler(phase, duration)
	if phase == 0 then
		A333_capt_priority_pos = 1
	elseif phase == 2 then
		A333_capt_priority_pos = 0
	end
end

function A333_fo_priority_push_afterCMDhandler(phase, duration)
	if phase == 0 then
		A333_fo_priority_pos = 1
	elseif phase == 2 then
		A333_fo_priority_pos = 0
	end
end

	A333_phase1_gate = function()
		phase1_gate = 1
		end

function simCMD_speed_up_beforeCMDhandler(phase, duration) end
function simCMD_speed_up_afterCMDhandler(phase, duration)
	if phase == 0 then
		A333_speed_knob_pos = A333_speed_knob_pos + 1
		run_after_time(A333_phase1_gate, 0.5)
	elseif phase == 1 then
		if phase1_gate == 0 then
		elseif phase1_gate == 1 then
			A333_speed_knob_pos = A333_speed_knob_pos + 1
		end
	elseif phase == 2 then
		phase1_gate = 0
		stop_timer(A333_phase1_gate)
	end
end

function simCMD_speed_dn_beforeCMDhandler(phase, duration) end
function simCMD_speed_dn_afterCMDhandler(phase, duration)
	if phase == 0 then
		A333_speed_knob_pos = A333_speed_knob_pos - 1
		run_after_time(A333_phase1_gate, 0.5)
	elseif phase == 1 then
		if phase1_gate == 0 then
		elseif phase1_gate == 1 then
			A333_speed_knob_pos = A333_speed_knob_pos - 1
		end
	elseif phase == 2 then
		phase1_gate = 0
		stop_timer(A333_phase1_gate)
	end
end

function simCMD_heading_up_beforeCMDhandler(phase, duration) end
function simCMD_heading_up_afterCMDhandler(phase, duration)
	if phase == 0 then
		A333_heading_knob_pos = A333_heading_knob_pos + 1
		run_after_time(A333_phase1_gate, 0.5)
		if simDR_gpss_status >= 1 then
			hdg_timer_running = 1
			hdg_timer_count = 0
		end
	elseif phase == 1 then
		if phase1_gate == 0 then
		elseif phase1_gate == 1 then
			A333_heading_knob_pos = A333_heading_knob_pos + 1
		end
	elseif phase == 2 then
		phase1_gate = 0
		stop_timer(A333_phase1_gate)
	end
end

function simCMD_heading_dn_beforeCMDhandler(phase, duration) end
function simCMD_heading_dn_afterCMDhandler(phase, duration)
	if phase == 0 then
		A333_heading_knob_pos = A333_heading_knob_pos - 1
		run_after_time(A333_phase1_gate, 0.5)
		if simDR_gpss_status >= 1 then
			hdg_timer_running = 1
			hdg_timer_count = 0
		end
	elseif phase == 1 then
		if phase1_gate == 0 then
		elseif phase1_gate == 1 then
			A333_heading_knob_pos = A333_heading_knob_pos - 1
		end
	elseif phase == 2 then
		phase1_gate = 0
		stop_timer(A333_phase1_gate)
	end
end

function simCMD_altitude_up_beforeCMDhandler(phase, duration) end
function simCMD_altitude_up_afterCMDhandler(phase, duration)
	if phase == 0 then
		A333_altitude_knob_pos = A333_altitude_knob_pos + 1
		run_after_time(A333_phase1_gate, 0.5)
	elseif phase == 1 then
		if phase1_gate == 0 then
		elseif phase1_gate == 1 then
			A333_altitude_knob_pos = A333_altitude_knob_pos + 1
		end
	elseif phase == 2 then
		phase1_gate = 0
		stop_timer(A333_phase1_gate)
	end
end

function simCMD_altitude_dn_beforeCMDhandler(phase, duration) end
function simCMD_altitude_dn_afterCMDhandler(phase, duration)
	if phase == 0 then
		A333_altitude_knob_pos = A333_altitude_knob_pos - 1
		run_after_time(A333_phase1_gate, 0.5)
	elseif phase == 1 then
		if phase1_gate == 0 then
		elseif phase1_gate == 1 then
			A333_altitude_knob_pos = A333_altitude_knob_pos - 1
		end
	elseif phase == 2 then
		phase1_gate = 0
		stop_timer(A333_phase1_gate)
	end
end

function simCMD_vertical_up_beforeCMDhandler(phase, duration) end
function simCMD_vertical_up_afterCMDhandler(phase, duration)
	if phase == 0 then
		if simDR_vertical_mode ~= 4 and simDR_vertical_mode ~= 19 then
			vvi_fpa_timer_running = 1
		end
		A333_vertical_knob_pos = A333_vertical_knob_pos + 1
		run_after_time(A333_phase1_gate, 0.5)
	elseif phase == 1 then
		if phase1_gate == 0 then
		elseif phase1_gate == 1 then
			A333_vertical_knob_pos = A333_vertical_knob_pos + 1
		end
	elseif phase == 2 then
		phase1_gate = 0
		stop_timer(A333_phase1_gate)
	end
end

function simCMD_vertical_dn_beforeCMDhandler(phase, duration) end
function simCMD_vertical_dn_afterCMDhandler(phase, duration)
	if phase == 0 then
		if simDR_vertical_mode ~= 4 and simDR_vertical_mode ~= 19 then
			vvi_fpa_timer_running = 1
		end
		A333_vertical_knob_pos = A333_vertical_knob_pos - 1
		run_after_time(A333_phase1_gate, 0.5)
	elseif phase == 1 then
		if phase1_gate == 0 then
		elseif phase1_gate == 1 then
			A333_vertical_knob_pos = A333_vertical_knob_pos - 1
		end
	elseif phase == 2 then
		phase1_gate = 0
		stop_timer(A333_phase1_gate)
	end
end

--*************************************************************************************--
--** 				               FIND X-PLANE COMMANDS                   	         **--
--*************************************************************************************--

simCMD_autothrottle_arm				= find_command("sim/autopilot/autothrottle_arm")
-- ENG N1 MODE (A333.engpanel): no A/THR with an engine in N1 mode
A333DR_ap_n1_mode1					= find_dataref("laminar/A333/eng/n1_mode1")
A333DR_ap_n1_mode2					= find_dataref("laminar/A333/eng/n1_mode2")
simCMD_autothrottle_hard_off		= find_command("sim/autopilot/autothrottle_hard_off")

simCMD_selected_speed_on			= find_command("sim/autopilot/autothrottle_on")
simCMD_spd_intervention				= find_command("sim/autopilot/spd_intv")

simCMD_gpss_on						= find_command("sim/autopilot/gpss")
simCMD_heading_sync					= find_command("sim/autopilot/heading_sync")
simCMD_heading						= find_command("sim/autopilot/heading")

simCMD_level_change					= find_command("sim/autopilot/level_change")
simCMD_fms_mode						= find_command("sim/autopilot/FMS")
simCMD_alt_intervention				= find_command("sim/autopilot/alt_intv")

simCMD_alt_vs						= find_command("sim/autopilot/alt_vs")
simCMD_ap_servos_off_any			= find_command("sim/autopilot/servos_off_any")
simCMD_fpa							= find_command("sim/autopilot/fpa")

simCMD_toga							= find_command("sim/autopilot/take_off_go_around")

--*************************************************************************************--
--** 				               REPLACE X-PLANE COMMANDS                   	     **--
--*************************************************************************************--


--*************************************************************************************--
--** 				               WRAP X-PLANE COMMANDS                   	     	 **--
--*************************************************************************************--

simCMD_speed_up						= wrap_command("sim/autopilot/airspeed_up", simCMD_speed_up_beforeCMDhandler, simCMD_speed_up_afterCMDhandler)
simCMD_speed_dn						= wrap_command("sim/autopilot/airspeed_down", simCMD_speed_dn_beforeCMDhandler, simCMD_speed_dn_afterCMDhandler)
simCMD_heading_up					= wrap_command("sim/autopilot/heading_up", simCMD_heading_up_beforeCMDhandler, simCMD_heading_up_afterCMDhandler)
simCMD_heading_dn					= wrap_command("sim/autopilot/heading_down", simCMD_heading_dn_beforeCMDhandler, simCMD_heading_dn_afterCMDhandler)
simCMD_altitude_up					= wrap_command("sim/autopilot/altitude_up", simCMD_altitude_up_beforeCMDhandler, simCMD_altitude_up_afterCMDhandler)
simCMD_altitude_dn					= wrap_command("sim/autopilot/altitude_down", simCMD_altitude_dn_beforeCMDhandler, simCMD_altitude_dn_afterCMDhandler)
simCMD_vvi_up						= wrap_command("sim/autopilot/vertical_speed_up", simCMD_vertical_up_beforeCMDhandler, simCMD_vertical_up_afterCMDhandler)
simCMD_vvi_dn						= wrap_command("sim/autopilot/vertical_speed_down", simCMD_vertical_dn_beforeCMDhandler, simCMD_vertical_dn_afterCMDhandler)

simCMD_trkfpa_toggle				= wrap_command("sim/autopilot/trkfpa", A333_trkfpa_toggle_beforeCMDhandler, A333_trkfpa_toggle_afterCMDhandler)
simCMD_spd_mach_toggle				= replace_command("sim/autopilot/knots_mach_toggle", A333_spd_mach_toggle_handler)
simCMD_ap1_toggle					= wrap_command("sim/autopilot/servos_toggle", A333_ap1_toggle_beforeCMDhandler, A333_ap1_toggle_afterCMDhandler)
simCMD_ap2_toggle					= wrap_command("sim/autopilot/servos2_toggle", A333_ap2_toggle_beforeCMDhandler, A333_ap2_toggle_afterCMDhandler)
simCMD_loc_toggle					= wrap_command("sim/autopilot/NAV", A333_loc_toggle_beforeCMDhandler, A333_loc_toggle_afterCMDhandler)
simCMD_appr_toggle					= wrap_command("sim/autopilot/approach", A333_appr_toggle_beforeCMDhandler, A333_appr_toggle_afterCMDhandler)
simCMD_alt_toggle					= wrap_command("sim/autopilot/altitude_hold", A333_alt_toggle_beforeCMDhandler, A333_alt_toggle_afterCMDhandler)

simCMD_capt_priority_push			= wrap_command("sim/autopilot/priority_pb_left", A333_capt_priority_push_beforeCMDhandler, A333_capt_priority_push_afterCMDhandler)
simCMD_fo_priority_push				= wrap_command("sim/autopilot/priority_pb_right", A333_fo_priority_push_beforeCMDhandler, A333_fo_priority_push_afterCMDhandler)

--*************************************************************************************--
--** 				               FIND CUSTOM COMMANDS              			     **--
--*************************************************************************************--


--*************************************************************************************--
--** 				              CUSTOM COMMAND HANDLERS            			     **--
--*************************************************************************************--

function A333_metric_alt_toggleCMDhandler(phase, duration)
	if phase == 0 then
		A333_metric_alt_pos = 1
		if A333_metric_alt_mode == 0 then
			A333_metric_alt_mode = 1
		elseif A333_metric_alt_mode == 1 then
			A333_metric_alt_mode = 0
		end
	elseif phase == 2 then
		A333_metric_alt_pos = 0
	end
end

function A333_altitude_step_leftCMDhandler(phase, duration)
	if phase == 0 then
		A333_alt_step_knob_pos = 0
		simDR_alt_step_size = 100
	end
end

function A333_altitude_step_rightCMDhandler(phase, duration)
	if phase == 0 then
		A333_alt_step_knob_pos = 1
		simDR_alt_step_size = 1000
	end
end

function A333_auto_throttle_toggleCMDhandler(phase, duration)
	if phase == 0 then
		A333_athrottle_pos = 1
		local n1_mode = A333DR_ap_n1_mode1 == 1 or A333DR_ap_n1_mode2 == 1
		if simDR_autothrottle_mode < 0 then
			if not n1_mode and A320_athr_inop == 0 then simCMD_autothrottle_arm:once() end
		elseif simDR_autothrottle_mode >= 0 then
			A320_thr_lock_start()						-- FCU disconnect: the thrust locks (THR LK)
			simCMD_autothrottle_hard_off:once()
			if A320_thr_lk ~= 1 then A320_athr_off_voluntary() end
		end
	elseif phase == 2 then
		A333_athrottle_pos = 0
	end
end

function A333_a_thr_off_eng1_pushCMDhandler(phase, duration)
	if phase == 0 then
		A320_athr_instinctive()
		A333_a_thr_discon_thr1_pos = 1
	elseif phase == 1 then
		if duration >= 15 then A320_athr_inop = 1 end	-- held 15 s: A/THR lost for the rest of the flight
	elseif phase == 2 then
		A333_a_thr_discon_thr1_pos = 0
	end
end

function A333_a_thr_off_eng2_pushCMDhandler(phase, duration)
	if phase == 0 then
		A320_athr_instinctive()
		A333_a_thr_discon_thr2_pos = 1
	elseif phase == 1 then
		if duration >= 15 then A320_athr_inop = 1 end	-- held 15 s: A/THR lost for the rest of the flight
	elseif phase == 2 then
		A333_a_thr_discon_thr2_pos = 0
	end
end

function A333_speed_knob_pushCMDhandler(phase, duration)
	if phase == 0 then
		A333_speed_push_pos = -1
		if simDR_speed_window_open == 1 then
			simCMD_spd_intervention:once()
		end
	elseif phase == 2 then
		A333_speed_push_pos = 0
	end
end

function A333_speed_knob_pullCMDhandler(phase, duration)
	if phase == 0 then
		A333_speed_push_pos = 1
		if simDR_speed_window_open == 0 then
			simCMD_spd_intervention:once()
		end
		if simDR_autothrottle_mode == 0 then
			simCMD_selected_speed_on:once()
		end
	elseif phase == 2 then
		A333_speed_push_pos = 0
	end
end

function A333_heading_knob_pushCMDhandler(phase, duration)
	if phase == 0 then
		A333_heading_push_pos = -1
		if simDR_gear_on_ground == 1 then
			-- A320: on the ground the push arms NAV (with a flight plan); it engages after lift-off, at 30 ft
			if simDR_nav_route_index >= 0 then A320_nav_armed = 1 end
		elseif simDR_gpss_status == 0 and simDR_nav_route_index >= 0 then
			simCMD_gpss_on:once()				-- A320: NAV only with a flight plan
		end
	elseif phase == 2 then
		A333_heading_push_pos = 0
	end
end

function A333_heading_knob_pullCMDhandler(phase, duration)
	if phase == 0 then
		A333_heading_push_pos = 1
		A320_nav_armed = 0							-- a selected heading instead of the armed NAV
		if simDR_heading_mode ~= 1 and simDR_heading_mode ~= 18 then
			simCMD_heading:once()
		elseif simDR_heading_mode == 1 or simDR_heading_mode == 18 then
			simCMD_heading_sync:once()
		end
	elseif phase == 2 then
		A333_heading_push_pos = 0
		hdg_timer_running = 0
		hdg_timer_count = 0
	end
end

function A333_altitude_knob_pushCMDhandler(phase, duration)
	if phase == 0 then
		A333_altitude_push_pos = -1
		if simDR_fms_vnav == 0 then
			simCMD_fms_mode:once()
			--A333_alt_star_flag = 0 -- SEE NEW LOGIC IN A333.systems
		elseif simDR_fms_vnav == 1 then
			simCMD_alt_intervention:once()
		end
	elseif phase == 2 then
		A333_altitude_push_pos = 0
	end
end

function A333_altitude_knob_pullCMDhandler(phase, duration)
	if phase == 0 then
		A333_altitude_push_pos = 1
		if simDR_gear_on_ground == 0 then				-- A320: no OP CLB / OP DES on the ground
			simCMD_level_change:once()
		end
		--A333_alt_star_flag = 0 -- SEE NEW LOGIC IN A333.systems
	elseif phase == 2 then
		A333_altitude_push_pos = 0
	end
end

function A333_vertical_knob_pushCMDhandler(phase, duration)
	if phase == 0 then
		A333_vertical_push_pos = -1
		--A333_alt_star_flag = 0 -- SEE NEW LOGIC IN A333.systems
		if simDR_gear_on_ground == 1 then
			-- A320: no level-off V/S 0 on the ground either
		elseif simDR_trk_fpa_mode == 0 then
			if simDR_vvi_status == 0 then
				simCMD_alt_vs:once()
				simDR_vvi_setting = 0
				simDR_fpa_setting = 0
			elseif simDR_vvi_status == 2 then
				simDR_vvi_setting = 0
				simDR_fpa_setting = 0
			end
		elseif simDR_trk_fpa_mode == 1 then
			if simDR_fpa_status == 0 then
				simCMD_fpa:once()
				simDR_vvi_setting = 0
				simDR_fpa_setting = 0
			elseif simDR_fpa_status == 1 then
				simDR_vvi_setting = 0
				simDR_fpa_setting = 0
			end
		end
	elseif phase == 2 then
		A333_vertical_push_pos = 0
		vvi_fpa_timer_running = 0
		vvi_fpa_timer_count = 0
	end
end

function A333_vertical_knob_pullCMDhandler(phase, duration)
	if phase == 0 then
		A333_vertical_push_pos = 1
		--A333_alt_star_flag = 0 -- SEE NEW LOGIC IN A333.systems
		if simDR_gear_on_ground == 1 then
			-- A320: no V/S or FPA on the ground (the knob moves, no mode)
		elseif simDR_trk_fpa_mode == 0 then
			if simDR_vvi_status == 0 then
				simCMD_alt_vs:once()
			end
		elseif simDR_trk_fpa_mode == 1 then
			if simDR_fpa_status == 0 then
				simCMD_fpa:once()
			end
		end
	elseif phase == 2 then
		A333_vertical_push_pos = 0
		vvi_fpa_timer_running = 0
		vvi_fpa_timer_count = 0
	end
end

function A333_fpa_increase_CMDhandler(phase, duration)
	if phase == 0 then
		vvi_fpa_timer_running = 1
		A333_vertical_knob_pos = A333_vertical_knob_pos + 1
		if simDR_fpa_setting < 9.9 then
			simDR_fpa_setting = simDR_fpa_setting + 0.1
			run_after_time(A333_phase1_gate, 0.5)
		elseif simDR_fpa_setting >= 9.9 then
			simDR_fpa_setting = 9.9
			run_after_time(A333_phase1_gate, 0.5)
		end
	elseif phase == 1 then
		if phase1_gate == 0 then
		elseif phase1_gate == 1 then
			A333_vertical_knob_pos = A333_vertical_knob_pos + 1
			if simDR_fpa_setting < 9.9 then
				simDR_fpa_setting = simDR_fpa_setting + 0.1
				run_after_time(A333_phase1_gate, 0.5)
			elseif simDR_fpa_setting >= 9.9 then
				simDR_fpa_setting = 9.9
				run_after_time(A333_phase1_gate, 0.5)
			end
		end
	elseif phase == 2 then
		phase1_gate = 0
		stop_timer(A333_phase1_gate)
	end
end

function A333_fpa_decrease_CMDhandler(phase, duration)
	if phase == 0 then
		vvi_fpa_timer_running = 1
		A333_vertical_knob_pos = A333_vertical_knob_pos - 1
		if simDR_fpa_setting > -15 then
			simDR_fpa_setting = simDR_fpa_setting - 0.1
			run_after_time(A333_phase1_gate, 0.5)
		elseif simDR_fpa_setting <= -9.9 then
			simDR_fpa_setting = -9.9
			run_after_time(A333_phase1_gate, 0.5)
		end
	elseif phase == 1 then
		if phase1_gate == 0 then
		elseif phase1_gate == 1 then
			A333_vertical_knob_pos = A333_vertical_knob_pos - 1
			if simDR_fpa_setting > -15 then
				simDR_fpa_setting = simDR_fpa_setting - 0.1
				run_after_time(A333_phase1_gate, 0.5)
			elseif simDR_fpa_setting <= -9.9 then
				simDR_fpa_setting = -9.9
				run_after_time(A333_phase1_gate, 0.5)
			end
		end
	elseif phase == 2 then
		phase1_gate = 0
		stop_timer(A333_phase1_gate)
	end
end

-- AI

function A333_ai_autopilot_quick_start_CMDhandler(phase, duration)
    if phase == 0 then
	  	A333_set_autopilot_all_modes()
	  	A333_set_autopilot_CD()
	  	A333_set_autopilot_ER()
	end
end

-- SIDESTICK TAKEOVER PUSHBUTTONS (red, on each stick): a press disconnects the autopilot
-- (instinctive disconnect); while held, that stick has priority (X-Plane's priority_pb,
-- whose wrap above sets the button position for the animation).
-- The FWS takes a disconnection as voluntary (cavalry charge for 1.5 s, MASTER WARNING for 3 s, a second press
-- cancels them) only when it sees the pushbutton in with the AP still engaged; it saw both in the same frame and
-- took it as an involuntary disconnection (continuous cavalry charge and MASTER WARNING). So the AP goes off two
-- frames after the press (A320_sidestick_disc, after_physics).
local sidestick_disc_frames = 0
function A333_capt_sidestick_pb_CMDhandler(phase, duration)
	if phase == 0 then
		simCMD_capt_priority_push:start()
		sidestick_disc_frames = 2
	elseif phase == 2 then
		simCMD_capt_priority_push:stop()
	end
end

function A333_fo_sidestick_pb_CMDhandler(phase, duration)
	if phase == 0 then
		simCMD_fo_priority_push:start()
		sidestick_disc_frames = 2
	elseif phase == 2 then
		simCMD_fo_priority_push:stop()
	end
end

function A320_sidestick_disc()
	if sidestick_disc_frames > 0 then
		sidestick_disc_frames = sidestick_disc_frames - 1
		if sidestick_disc_frames == 0 then simCMD_ap_servos_off_any:once() end
	end
end

-- FCU knobs for the mouse (HDG, ALT, V/S): a wheel step sets the value. A wheel step is a press of about one
-- frame; a mouse click is held longer and does nothing: the knobs are pulled / pushed only by dragging their
-- centre down / up (cockpit_3d/a320_cockpit.obj, ATTR_manip_command_axis on the PULL / PUSH commands), not with a plain click.
A333_fcu_knob_click_sec = 0.08
A333_fcu_knob_last_sec = create_dataref("laminar/A333/autopilot/knobs/fcu_knob_last_press_sec", "number")
A333_fcu_knob_last_frames = create_dataref("laminar/A333/autopilot/knobs/fcu_knob_last_press_frames", "number")
A333_fcu_knob_frames = 0

function A333_fcu_knob_turn(phase, duration, simCMD_turn, pull_CMDhandler)
	if phase == 0 then
		A333_fcu_knob_frames = 0
	elseif phase == 1 then
		A333_fcu_knob_frames = A333_fcu_knob_frames + 1
	elseif phase == 2 then
		A333_fcu_knob_last_sec = duration
		A333_fcu_knob_last_frames = A333_fcu_knob_frames
		if duration < A333_fcu_knob_click_sec then
			simCMD_turn:once()
		end
	end
end

function A333_vs_knob_up_CMDhandler(phase, duration)
	A333_fcu_knob_turn(phase, duration, simCMD_vvi_up, A333_vertical_knob_pullCMDhandler)
end

function A333_vs_knob_dn_CMDhandler(phase, duration)
	A333_fcu_knob_turn(phase, duration, simCMD_vvi_dn, A333_vertical_knob_pullCMDhandler)
end

function A333_alt_knob_up_CMDhandler(phase, duration)
	if simDR_exped_alt_dial >= 49000 then return end
	A333_fcu_knob_turn(phase, duration, simCMD_altitude_up, A333_altitude_knob_pullCMDhandler)
end

function A333_alt_knob_dn_CMDhandler(phase, duration)
	if simDR_exped_alt_dial <= 100 then return end
	A333_fcu_knob_turn(phase, duration, simCMD_altitude_dn, A333_altitude_knob_pullCMDhandler)
end

function A333_hdg_knob_up_CMDhandler(phase, duration)
	A333_fcu_knob_turn(phase, duration, simCMD_heading_up, A333_heading_knob_pullCMDhandler)
end

function A333_hdg_knob_dn_CMDhandler(phase, duration)
	A333_fcu_knob_turn(phase, duration, simCMD_heading_dn, A333_heading_knob_pullCMDhandler)
end


--*************************************************************************************--
--** 				                 CUSTOM COMMANDS                			     **--
--*************************************************************************************--

A333CMD_metric_alt_toggle			= create_command("laminar/A333/autopilot/metric_alt_push", "Metric Altitude Toggle", A333_metric_alt_toggleCMDhandler)
A333CMD_altitude_step_left			= create_command("laminar/A333/autopilot/alt_step_left", "Altitude Step 100 FT", A333_altitude_step_leftCMDhandler)
A333CMD_altitude_step_right			= create_command("laminar/A333/autopilot/alt_step_right", "Altitude Step 1000 FT", A333_altitude_step_rightCMDhandler)

A333CMD_auto_throttle_toggle		= create_command("laminar/A333/autopilot/a_thr_toggle", "A/THR Toggle", A333_auto_throttle_toggleCMDhandler)

A333CMD_a_thr_off_eng1_lever		= create_command("laminar/A333/autopilot/a_thr_off_eng1", "A/THR OFF Throttle 1", A333_a_thr_off_eng1_pushCMDhandler)
A333CMD_a_thr_off_eng2_lever		= create_command("laminar/A333/autopilot/a_thr_off_eng2", "A/THR OFF Throttle 2", A333_a_thr_off_eng2_pushCMDhandler)

A333CMD_speed_knob_push				= create_command("laminar/A333/autopilot/speed_knob_push", "Managed Speed PUSH", A333_speed_knob_pushCMDhandler)
A333CMD_speed_knob_pull				= create_command("laminar/A333/autopilot/speed_knob_pull", "Selected Speed PULL", A333_speed_knob_pullCMDhandler)

A333CMD_heading_knob_push			= create_command("laminar/A333/autopilot/heading_knob_push", "Managed Heading PUSH", A333_heading_knob_pushCMDhandler)
A333CMD_heading_knob_pull			= create_command("laminar/A333/autopilot/heading_knob_pull", "Selected Heading PULL", A333_heading_knob_pullCMDhandler)

A333CMD_altitude_knob_push			= create_command("laminar/A333/autopilot/altitude_knob_push", "Managed Altitude PUSH", A333_altitude_knob_pushCMDhandler)
A333CMD_altitude_knob_pull			= create_command("laminar/A333/autopilot/altitude_knob_pull", "Selected Altitude PULL", A333_altitude_knob_pullCMDhandler)

A333CMD_vertical_knob_push			= create_command("laminar/A333/autopilot/vertical_knob_push", "Level Off PUSH", A333_vertical_knob_pushCMDhandler)
A333CMD_vertical_knob_pull			= create_command("laminar/A333/autopilot/vertical_knob_pull", "Selected Vertical Profile PULL", A333_vertical_knob_pullCMDhandler)
A333CMD_capt_sidestick_pb			= create_command("laminar/A333/buttons/capt_sidestick_pb", "Captain sidestick takeover pushbutton: AP disconnect, priority while held", A333_capt_sidestick_pb_CMDhandler)
A333CMD_fo_sidestick_pb				= create_command("laminar/A333/buttons/fo_sidestick_pb", "F/O sidestick takeover pushbutton: AP disconnect, priority while held", A333_fo_sidestick_pb_CMDhandler)
A333CMD_vs_knob_up					= create_command("laminar/A333/autopilot/vs_knob_up", "V/S knob, mouse wheel up = V/S increase (only a short press turns it; for a key use sim/autopilot/vertical_speed_up)", A333_vs_knob_up_CMDhandler)
A333CMD_vs_knob_dn					= create_command("laminar/A333/autopilot/vs_knob_dn", "V/S knob, mouse wheel down = V/S decrease (only a short press turns it; for a key use sim/autopilot/vertical_speed_down)", A333_vs_knob_dn_CMDhandler)
A333CMD_alt_knob_up					= create_command("laminar/A333/autopilot/alt_knob_up", "ALT knob, mouse wheel up = altitude increase (only a short press turns it; for a key use sim/autopilot/altitude_up)", A333_alt_knob_up_CMDhandler)
A333CMD_alt_knob_dn					= create_command("laminar/A333/autopilot/alt_knob_dn", "ALT knob, mouse wheel down = altitude decrease (only a short press turns it; for a key use sim/autopilot/altitude_down)", A333_alt_knob_dn_CMDhandler)
A333CMD_hdg_knob_up					= create_command("laminar/A333/autopilot/hdg_knob_up", "HDG knob, mouse wheel up = heading right (only a short press turns it; for a key use sim/autopilot/heading_up)", A333_hdg_knob_up_CMDhandler)
A333CMD_hdg_knob_dn					= create_command("laminar/A333/autopilot/hdg_knob_dn", "HDG knob, mouse wheel down = heading left (only a short press turns it; for a key use sim/autopilot/heading_down)", A333_hdg_knob_dn_CMDhandler)

A333CMD_fpa_increase				= create_command("laminar/A333/autopilot/fpa_increase", "FPA Increase", A333_fpa_increase_CMDhandler)
A333CMD_fpa_decrease				= create_command("laminar/A333/autopilot/fpa_decrease", "FPA Decrease", A333_fpa_decrease_CMDhandler)

-- AI

A333CMD_ai_autopilot_quick_start	= create_command("laminar/A333/ai/autopilot_quick_start", "AI Autopilot", A333_ai_autopilot_quick_start_CMDhandler)

--*************************************************************************************--
--** 					            OBJECT CONSTRUCTORS         		    		 **--
--*************************************************************************************--


--*************************************************************************************--
--** 				               CREATE SYSTEM OBJECTS            				 **--
--*************************************************************************************--


--*************************************************************************************--
--** 				                  SYSTEM FUNCTIONS           	    			 **--
--*************************************************************************************--

----- ANIMATION UTILITY -----------------------------------------------------------------
function A333_set_animation_position(current_value, target, min, max, speed)

    local fps_factor = math.min(1.0, speed * SIM_PERIOD)

    if target >= (max - 0.001) and current_value >= (max - 0.01) then
        return max
    elseif target <= (min + 0.001) and current_value <= (min + 0.01) then
       return min
    else
        return current_value + ((target - current_value) * fps_factor)
    end

end

----- RESCALE ---------------------------------------------------------------------------
function A333_rescale(in1, out1, in2, out2, x)

    if x < in1 then return out1 end
    if x > in2 then return out2 end
    return out1 + (out2 - out1) * (x - in1) / (in2 - in1)

end

---- EXTRA AUTOPILOT FUNCTIONS

function A333_autopilot()

	if simDR_vertical_mode == 4 or simDR_vertical_mode == 19 then
		vvi_fpa_timer_running = 0
		vvi_fpa_timer_count = 0
	end

	if vvi_fpa_timer_running == 0 then
		vvi_fpa_timer_count = 0
	elseif vvi_fpa_timer_running == 1 then
		vvi_fpa_timer_count = vvi_fpa_timer_count + SIM_PERIOD
	end

	if vvi_fpa_timer_count >= 45 then
		vvi_fpa_timer_running = 0
		vvi_fpa_timer_count = 0
		simDR_vvi_setting = 0
		simDR_fpa_setting = 0
	end

	if vvi_fpa_timer_running == 0 then
		if simDR_vertical_mode == 4 or simDR_vertical_mode == 19 then
			A333_VVI_window_open = 1
		elseif simDR_vertical_mode ~= 4 and simDR_vertical_mode ~= 19 then
			A333_VVI_window_open = 0
		end
	elseif vvi_fpa_timer_running == 1 then
		A333_VVI_window_open = 1
	end

	if hdg_timer_running == 0 then
		hdg_timer_count = 0
	elseif hdg_timer_running == 1 then
		hdg_timer_count = hdg_timer_count + SIM_PERIOD
	end

	if hdg_timer_count >= 45 then					-- A320: a HDG turned in NAV shows for 45 s
		hdg_timer_running = 0
		hdg_timer_count = 0
	end

	-- A320: the window shuts (dashes) only with NAV engaged; NAV armed keeps the selected heading / track, which the
	-- AP still flies (it was shut on NAV armed too and the selected value followed the aircraft's heading every frame:
	-- in TRK with a crosswind the aircraft turned on and on)
	if simDR_gpss_status < 2 then
		A333_hdg_window_open = 1
	elseif simDR_gpss_status >= 2 then
		if hdg_timer_running == 0 then
			A333_hdg_window_open = 0
		elseif hdg_timer_running == 1 then
			A333_hdg_window_open = 1
		end
	end

	if A333_hdg_window_open == 0 then
		simDR_hdg_setting = simDR_current_heading
	end


end


-- NAV armed on the ground (A320): with a flight plan (an active FMS waypoint) the FD on arms it, so does a HDG push;
-- a HDG pull disarms it. It engages (X-Plane's GPSS) after lift-off, at 30 ft radio height. The HDG window shows
-- dashes and the managed dot while NAV is armed or on (hdg_nav_dot, the FCU display in the acf panel).
simDR_nav_route_index		= find_dataref("sim/cockpit/gps/destination_index")
simDR_nav_radio_alt			= find_dataref("sim/cockpit2/gauges/indicators/radio_altimeter_height_ft_pilot")
simDR_nav_fd1				= find_dataref("sim/cockpit2/autopilot/flight_director_mode")
A320_nav_armed				= create_dataref("laminar/A333/autopilot/nav_armed", "number")
A320_hdg_nav_dot			= create_dataref("laminar/A333/autopilot/hdg_nav_dot", "number")
local nav_prev_ready = false

function A320_nav_arm()
	local ready = simDR_nav_route_index >= 0 and simDR_nav_fd1 > 0
	if simDR_gear_on_ground == 1 then
		if ready and not nav_prev_ready and simDR_gpss_status == 0 then A320_nav_armed = 1 end
		if simDR_nav_route_index < 0 then A320_nav_armed = 0 end
	elseif A320_nav_armed == 1 and simDR_nav_radio_alt > 30 then
		if simDR_gpss_status == 0 then simCMD_gpss_on:once() end
		A320_nav_armed = 0
	end
	nav_prev_ready = ready
	if A320_nav_armed == 1 and hdg_timer_running == 0 then A333_hdg_window_open = 0 end
	A320_hdg_nav_dot = (A320_nav_armed == 1 or simDR_gpss_status >= 1) and 1 or 0
end

-- managed speed on the ground (A320): the SPD window shows dashes and the dot from the start; the V2 from the MCDU
-- (X-Plane's airspeed bug 2) is the target
simDR_spd_bugs				= find_dataref("sim/cockpit2/gauges/actuators/airspeed_bugs")
simDR_spd_dial				= find_dataref("sim/cockpit2/autopilot/airspeed_dial_kts_mach")
simDR_ias_kts				= find_dataref("sim/cockpit2/gauges/indicators/airspeed_kts_pilot")
simDR_mach_no				= find_dataref("sim/flightmodel/misc/machno")
local spd_prev_v2 = -1

function A320_ground_managed_speed()
	if simDR_gear_on_ground ~= 1 then spd_prev_v2 = -1 return end
	local v2 = simDR_spd_bugs[2]
	if v2 > 0 and v2 ~= spd_prev_v2 then
		if simDR_speed_window_open == 1 then simCMD_spd_intervention:once() end
		simDR_spd_dial = v2
	end
	spd_prev_v2 = v2
end

-- EXPED (A320): from the FCU altitude against the aircraft's, EXP CLB = open climb at green dot speed (followed as the
-- aircraft climbs) or EXP DES = open descent at 340 kt / M .80; only airborne with an FD or AP on. Off by a second
-- push, by any other vertical mode (ALT knob, V/S knob, altitude capture), on the ground. The EXPED light shows it.
-- On exit the speed target goes back to the one before EXPED (selected value, kt / Mach, managed or selected): without
-- it the EXP DES 340 kt stayed set and the aircraft kept accelerating level below FL100 after the capture.
simDR_exped_spd_dial		= find_dataref("sim/cockpit2/autopilot/airspeed_dial_kts_mach")
simDR_exped_is_mach			= find_dataref("sim/cockpit2/autopilot/airspeed_is_mach")
simDR_exped_is_mach_legacy	= find_dataref("sim/cockpit/autopilot/airspeed_is_mach")
simDR_exped_alt_dial		= find_dataref("sim/cockpit2/autopilot/altitude_dial_ft")
simDR_exped_press_alt		= find_dataref("sim/flightmodel2/position/pressure_altitude")
simDR_exped_mass			= find_dataref("sim/flightmodel/weight/m_total")
simDR_exped_fd1				= find_dataref("sim/cockpit2/autopilot/flight_director_mode")
simDR_exped_fd2				= find_dataref("sim/cockpit2/autopilot/flight_director2_mode")
simDR_exped_servos			= find_dataref("sim/cockpit2/autopilot/servos_on")
simDR_exped_alts_captured	= find_dataref("sim/cockpit2/autopilot/alts_captured")
A333_exped_on				= create_dataref("laminar/A333/autopilot/exped_on", "number")

local exped_dir = 0			-- 1 climb, -1 descent
local exped_prev_spd, exped_prev_mach, exped_prev_window = 0, 0, 1	-- the speed target before EXPED

local function A333_exped_speed()
	if exped_dir == 1 then
		local gd = 2 * simDR_exped_mass / 1000 + 85 + math.max(0, (simDR_exped_press_alt - 20000) / 1000)
		simDR_exped_is_mach = 0
		simDR_exped_spd_dial = math.floor(gd + 0.5)
	elseif exped_dir == -1 then
		if simDR_exped_press_alt > 29300 then			-- above the 340 kt / M .80 crossover
			simDR_exped_is_mach = 1
			simDR_exped_spd_dial = 0.80
		else
			simDR_exped_is_mach = 0
			simDR_exped_spd_dial = 340
		end
	end
end

local function A333_exped_off()
	if A333_exped_on == 1 then
		simDR_exped_is_mach = exped_prev_mach
		simDR_exped_spd_dial = exped_prev_spd
		if exped_prev_window == 0 and simDR_speed_window_open == 1 then
			simCMD_spd_intervention:once()				-- managed speed again
		end
	end
	A333_exped_on = 0
	exped_dir = 0
end

function A333_exped_CMDhandler(phase, duration)
	if phase == 0 then
		A333_alt_pos = 1
		if A333_exped_on == 1 then
			A333_exped_off()
			return
		end
		local guided = simDR_exped_fd1 > 0 or simDR_exped_fd2 > 0 or simDR_exped_servos > 0
		local dalt = simDR_exped_alt_dial - simDR_exped_press_alt
		if simDR_gear_on_ground == 1 or not guided or math.abs(dalt) < 250 then
			return
		end
		exped_dir = dalt > 0 and 1 or -1
		exped_prev_spd, exped_prev_mach, exped_prev_window = simDR_exped_spd_dial, simDR_exped_is_mach, simDR_speed_window_open
		if simDR_vertical_mode ~= 5 then
			simCMD_level_change:once()					-- OP CLB / OP DES
		end
		if simDR_speed_window_open == 0 then
			simCMD_spd_intervention:once()				-- the EXPED speed is a selected one
		end
		A333_exped_on = 1
		A333_exped_speed()
	elseif phase == 2 then
		A333_alt_pos = 0
	end
end

function A333_exped()
	if A333_exped_on == 0 then return end
	if simDR_gear_on_ground == 1 or simDR_exped_alts_captured == 1 or simDR_vertical_mode ~= 5 then
		A333_exped_off()
		return
	end
	if exped_dir == 1 then A333_exped_speed() end	-- green dot rises with altitude
end

A333CMD_exped_push			= create_command("laminar/A333/autopilot/exped_push", "EXPED: expedite climb / descent", A333_exped_CMDhandler)


-- AP 1 / AP 2 engagement (A320): X-Plane's AP n is its flight director n in mode 2 (servos).
--  - Not on the ground with an engine running, nor in the first 5 s after lift-off: the AP pushbutton does nothing.
--  - Both APs together only with APPR armed or engaged (LOC + G/S, or FINAL), in LAND / FLARE / ROLL OUT, or in a
--    go-around flown with both. Otherwise engaging one disengages the other; when the dual condition ends (e.g. the
--    APPR key pressed again), the AP engaged last disengages.
-- The pushbuttons are X-Plane's servos_toggle / servos2_toggle (wrapped above), so the logic works from hardware too.
-- Both APs fly through X-Plane's AP 1 (its flight director 1 in mode 2). X-Plane's AP 2 flies its flight director 2,
-- whose pitch cannot be overridden and which X-Plane stops computing while the FD pitch is overridden, so the SRS / OP
-- laws (A333.fmgc320) could not fly it: OP CLB with AP 2, 250 kt selected, the pitch froze at 2 deg and the speed went
-- to 303 kt; with the laws left to X-Plane it flew X-Plane's own level change (8 deg, 3 200 ft/min, then settled).
-- The APs engaged are kept here (laminar/A333/autopilot/ap1_on, ap2_on) and shown on the pushbuttons, the FMA, the
-- landing category and the ECAM; X-Plane's AP 2 is never left on (taken over if something engages it).
simDR_ap_fd1				= find_dataref("sim/cockpit2/autopilot/flight_director_mode")
simDR_ap_fd2				= find_dataref("sim/cockpit2/autopilot/flight_director2_mode")
simDR_ap_appr				= find_dataref("sim/cockpit2/autopilot/approach_status")
simDR_ap_gs					= find_dataref("sim/cockpit2/autopilot/glideslope_status")
simDR_ap_flare				= find_dataref("sim/cockpit2/autopilot/flare_status")
simDR_ap_rollout			= find_dataref("sim/cockpit2/autopilot/rollout_status")
simDR_ap_eng_running		= find_dataref("sim/flightmodel/engine/ENGN_running")
A320_ap_inhibit				= create_dataref("laminar/A333/autopilot/ap_engage_inhibit", "number")
-- X-Plane's AP 2 pushbutton also switches its AP source to the F/O's side (autopilot_source 1), and then even X-Plane's
-- AP 1 flies flight director 2: the source is kept on the captain's side while an AP is engaged.
simDR_ap_source				= find_dataref("sim/cockpit2/autopilot/autopilot_source")
A320_ap1_on					= create_dataref("laminar/A333/autopilot/ap1_on", "number")	-- the APs engaged (1 on)
A320_ap2_on					= create_dataref("laminar/A333/autopilot/ap2_on", "number")
local lap = {false, false}		-- AP 1 / AP 2 engaged
local lap_before = {false, false}
local fd_before = {0, 0}
local fd1_pref = 1				-- the captain's FD (X-Plane FD 1 mode 0 / 1) while X-Plane's AP 1 flies for the APs
local ap_airborne_sec = 0
local ap_order = {0, 0}		-- when each AP engaged (a counter), 0 = off
local ap_count = 0
local ap_dual_seen = false

local function A320_ap_dual_ok()
	return simDR_ap_appr >= 1 or simDR_ap_gs >= 1 or simDR_ap_flare >= 1 or simDR_ap_rollout >= 1
		or (simDR_vertical_mode == 10 and simDR_gear_on_ground == 0 and ap_dual_seen)
end

local function A320_ap_inhibited()
	if simDR_gear_on_ground == 1 then
		return simDR_ap_eng_running[0] == 1 or simDR_ap_eng_running[1] == 1
	end
	return ap_airborne_sec < 5
end

-- X-Plane's flight directors / AP 1 from the APs engaged (XLua writes a dataref only through its global)
local function ap_apply(fd2_value)
	if simDR_ap_fd2 == 2 or fd2_value then simDR_ap_fd2 = fd2_value or 1 end
	if lap[1] or lap[2] then
		if simDR_ap_fd1 ~= 2 then simDR_ap_fd1 = 2 end
		if simDR_ap_source ~= 0 then simDR_ap_source = 0 end
	elseif simDR_ap_fd1 == 2 then
		simDR_ap_fd1 = fd1_pref
	end
end

local function ap_engage(n)
	if not lap[1] and not lap[2] then
		local fd1 = (n == 1 and fd_before[1] == 2) and 1 or fd_before[1]
		fd1_pref = math.min(1, fd1)
		if n == 1 then fd1_pref = 1 end				-- AP 1 engaged with the captain's FD off: it comes on (as before)
	end
	lap[n] = true
	ap_count = ap_count + 1
	ap_order[n] = ap_count
	local o = 3 - n
	if lap[o] and not A320_ap_dual_ok() then			-- the other AP disengages
		lap[o] = false
		ap_order[o] = 0
	end
end

function A320_ap_before(n)
	lap_before[1], lap_before[2] = lap[1], lap[2]
	fd_before[1], fd_before[2] = simDR_ap_fd1, simDR_ap_fd2
end

function A320_ap_after(n)
	local fd2_restore = math.min(1, fd_before[2])
	if not lap_before[n] then
		if A320_ap_inhibited() then
			ap_apply(fd2_restore)							-- refused: nothing engages, the FDs as they were
			if not lap[1] and not lap[2] then simDR_ap_fd1 = fd_before[1] == 2 and fd1_pref or fd_before[1] end
			return
		end
		ap_engage(n)
		if n == 2 and fd_before[2] == 0 then fd2_restore = 1 end	-- AP 2 engaged with the F/O's FD off: it comes on
	else
		lap[n] = false
		ap_order[n] = 0
	end
	ap_apply(fd2_restore)
end

function A320_ap_monitor()
	if simDR_gear_on_ground == 1 then ap_airborne_sec = 0 else ap_airborne_sec = ap_airborne_sec + SIM_PERIOD end
	A320_ap_inhibit = A320_ap_inhibited() and 1 or 0
	-- X-Plane's AP 1 off (instinctive disconnect, X-Plane's own disconnects, A333.fctl): both APs are off
	if (lap[1] or lap[2]) and simDR_ap_fd1 ~= 2 then
		lap[1], lap[2] = false, false
		ap_order[1], ap_order[2] = 0, 0
	end
	-- engaged some other way: X-Plane's AP 2 is taken over, X-Plane's AP 1 is AP 1
	if simDR_ap_fd2 == 2 then
		fd_before[1] = simDR_ap_fd1
		if not lap[2] then ap_engage(2) end
		ap_apply(1)
	elseif simDR_ap_fd1 == 2 and not lap[1] and not lap[2] then
		fd_before[1] = 1
		ap_engage(1)
	end
	local both = lap[1] and lap[2]
	if both and not A320_ap_dual_ok() then
		local last = ap_order[2] > ap_order[1] and 2 or 1
		lap[last] = false
		ap_order[last] = 0
		both = false
	end
	if both and simDR_vertical_mode ~= 10 then ap_dual_seen = true end
	if not both then ap_dual_seen = false end
	if (lap[1] or lap[2]) and simDR_ap_source ~= 0 then simDR_ap_source = 0 end
	A320_ap1_on = lap[1] and 1 or 0
	A320_ap2_on = lap[2] and 1 or 0
end

-- THR LK (A320): the A/THR disconnected with its FCU pushbutton while active (in flight) with both thrust levers in
-- the CL or MCT detent: the thrust stays where it was (X-Plane's throttle override holds each engine's throttle) until
-- a lever is moved out of its detent, the A/THR is armed again or alpha floor comes on; THR LK flashes amber on the
-- FMA (laminar/A333/autopilot/thr_lk_flash) and the ECAM shows ENG THRUST LOCKED (laminar/A333/autopilot/thr_lk).
-- The instinctive disconnect buttons on the levers do not lock: the thrust goes to the levers' position.
simDR_lk_lever				= find_dataref("sim/cockpit2/engine/actuators/throttle_ratio")
simDR_lk_used				= find_dataref("sim/flightmodel2/engines/throttle_used_ratio")
simDR_lk_thro_use			= find_dataref("sim/flightmodel/engine/ENGN_thro_use")
simDR_lk_override			= find_dataref("sim/operation/override/override_throttles")
simDR_lk_athr_on			= find_dataref("sim/cockpit2/autopilot/autothrottle_on")
simDR_lk_floor				= find_dataref("sim/flightmodel2/controls/airbus_speed_warn_thro_1")
A320_thr_lk					= create_dataref("laminar/A333/autopilot/thr_lk", "number")
A320_thr_lk_flash			= create_dataref("laminar/A333/autopilot/thr_lk_flash", "number")
local lk_lever = {0, 0}
local lk_thr = {0, 0}
local lk_time = 0
local lk_init = false

local function lk_in_detent(v)
	return math.abs(v - 0.53) < 0.01 or math.abs(v - 0.76) < 0.01		-- CL, FLX/MCT (A333.levers320)
end

function A320_thr_lock_start()
	if simDR_gear_on_ground == 1 or simDR_autothrottle_mode < 1 or simDR_lk_athr_on ~= 1 then return end
	if not (lk_in_detent(simDR_lk_lever[0]) and lk_in_detent(simDR_lk_lever[1])) then return end
	lk_lever[1], lk_lever[2] = simDR_lk_lever[0], simDR_lk_lever[1]
	lk_thr[1], lk_thr[2] = simDR_lk_used[0], simDR_lk_used[1]
	simDR_lk_thro_use[0], simDR_lk_thro_use[1] = lk_thr[1], lk_thr[2]
	simDR_lk_override = 1
	A320_thr_lk = 1
	lk_time = 0
end

local function A320_thr_lock_end()
	simDR_lk_override = 0
	A320_thr_lk = 0
end

function A320_thr_lock()
	if not lk_init then						-- a script reload must not leave the throttles overridden
		lk_init = true
		if A320_thr_lk ~= 1 then simDR_lk_override = 0 end
	end
	if A320_thr_lk ~= 1 then
		A320_thr_lk_flash = 0
		A320_thr_lk_chime = 0
		return
	end
	if math.abs(simDR_lk_lever[0] - lk_lever[1]) > 0.02 or math.abs(simDR_lk_lever[1] - lk_lever[2]) > 0.02
		or simDR_autothrottle_mode >= 0 or simDR_lk_floor >= 1 or simDR_gear_on_ground == 1 then
		A320_thr_lock_end()
		A320_thr_lk_flash = 0
		A320_thr_lk_chime = 0
		return
	end
	simDR_lk_override = 1
	simDR_lk_thro_use[0], simDR_lk_thro_use[1] = lk_thr[1], lk_thr[2]
	lk_time = lk_time + SIM_PERIOD
	A320_thr_lk_flash = (lk_time % 1.0) < 0.6 and 1 or 0
	A320_thr_lk_chime = (lk_time % 5.0) < 4.8 and 1 or 0	-- low 0.2 s each 5 s: the ECAM chimes again
end

-- A/THR OFF (A320): a voluntary disconnection (the instinctive buttons on the levers, or the FCU pushbutton without
-- THR LK) shows the amber caution AUTO FLT A/THR OFF with a single chime for 9 s; a second instinctive push clears it.
-- An instinctive button held 15 s disconnects the A/THR for the rest of the flight (laminar/A333/autopilot/athr_inop:
-- the FCU pushbutton and FLX / TOGA no longer arm it), until the engines are shut down on the ground.
A320_athr_off_msg			= create_dataref("laminar/A333/autopilot/athr_off_msg", "number")
A320_athr_inop				= create_dataref("laminar/A333/autopilot/athr_inop", "number")
A320_thr_lk_chime			= create_dataref("laminar/A333/autopilot/thr_lk_chime", "number")
local athr_off_time = 0

function A320_athr_off_voluntary()
	A320_athr_off_msg = 1
	athr_off_time = 0
end

function A320_athr_instinctive()
	if simDR_autothrottle_mode >= 0 then
		simCMD_autothrottle_hard_off:once()
		A320_athr_off_voluntary()
	elseif A320_athr_off_msg == 1 then
		A320_athr_off_msg = 0						-- the second push clears the caution
	end
end

local function A320_athr_monitor()
	if A320_athr_off_msg == 1 then
		athr_off_time = athr_off_time + SIM_PERIOD
		if athr_off_time >= 9 or simDR_autothrottle_mode >= 0 then A320_athr_off_msg = 0 end
	end
	if A320_athr_inop == 1 then
		if simDR_autothrottle_mode >= 0 then simCMD_autothrottle_hard_off:once() end
		if simDR_gear_on_ground == 1 and simDR_ap_eng_running[0] == 0 and simDR_ap_eng_running[1] == 0 then
			A320_athr_inop = 0
		end
	end
end

-- Mode reversion (A320): in a climb mode (OP CLB, CLB, EXP CLB) with the FCU altitude set below the aircraft, or in a
-- descent mode (OP DES, DES, EXP DES) with it set above, the AP / FD reverts to V/S at the current vertical speed
-- (the FCU altitude armed) with a triple click (laminar/A333/autopilot/mode_reversion, a320.snd). X-Plane's level
-- change / VNAV would turn round towards the new altitude instead. The climb or descent is the one the mode
-- started with (the FCU altitude against the aircraft's when it engaged).
simDR_rev_vvi				= find_dataref("sim/cockpit2/gauges/indicators/vvi_fpm_pilot")
A320_mode_reversion			= create_dataref("laminar/A333/autopilot/mode_reversion", "number")
local rev_mode_last = -1
local rev_dir = 0
local rev_click = 0

local function rev_vertical_mode(m)
	return m == 5 or m == 20 or m == 9			-- level change (OP CLB / OP DES, EXPED), VNAV speed / path (CLB / DES)
end

local function A320_mode_reversion_monitor()
	local m = simDR_vertical_mode
	local dalt = simDR_exped_alt_dial - simDR_exped_press_alt
	if rev_vertical_mode(m) then
		if not rev_vertical_mode(rev_mode_last) or rev_dir == 0 then
			rev_dir = dalt > 0 and 1 or -1
		end
		local guided = simDR_exped_fd1 > 0 or simDR_exped_fd2 > 0 or simDR_exped_servos > 0
		if guided and simDR_gear_on_ground == 0 and ((rev_dir == 1 and dalt < -50) or (rev_dir == -1 and dalt > 50)) then
			local vs = math.floor(simDR_rev_vvi / 100 + 0.5) * 100
			simCMD_alt_vs:once()						-- V/S, the FCU altitude armed
			simDR_vvi_setting = vs
			rev_click = 1.2
			rev_dir = 0
		end
	else
		rev_dir = 0
	end
	rev_mode_last = m
	if rev_click > 0 then rev_click = rev_click - SIM_PERIOD end
	A320_mode_reversion = rev_click > 0 and 1 or 0
end

-- Speed protection (A320): in V/S or FPA with the speed down to VLS (2 kt below) or up to VMAX (4 kt above), the
-- V/S target can no longer be held: the AP / FD reverts to OP CLB / OP DES towards the FCU altitude (ALT if it is
-- within 250 ft), which holds the speed, with a triple click; a selected speed is kept between VLS + 5 and VMAX - 5.
-- (X-Plane's own protection engaged TO/GA and pitched up.) VLS: A333.speeds320; VMAX: the PFD's red band (A333.systems).
simDR_sp_spd				= find_dataref("laminar/A333/PFD/a320/spd")
simDR_sp_vmax				= find_dataref("laminar/A333/PFD/airspeed_ind/vmo_mmo")
simDR_sp_ias				= find_dataref("sim/cockpit2/gauges/indicators/airspeed_kts_pilot")
simCMD_sp_alt_hold			= find_command("sim/autopilot/altitude_hold")
A320_speed_prot				= create_dataref("laminar/A333/autopilot/speed_protection", "number")	-- counts the reversions
local sp_last = -100
local sp_time = 0

local function A320_speed_protection()
	sp_time = sp_time + SIM_PERIOD
	local m = simDR_vertical_mode
	if m ~= 4 and m ~= 19 then return end
	local guided = simDR_exped_fd1 > 0 or simDR_exped_fd2 > 0 or simDR_exped_servos > 0
	if not guided or simDR_gear_on_ground == 1 or sp_time - sp_last < 5 then return end
	local vls, vmax, ias = simDR_sp_spd[7], simDR_sp_vmax, simDR_sp_ias
	if vls <= 0 or vmax <= 0 then return end
	if ias < vls - 2 or ias > vmax + 4 then
		sp_last = sp_time
		A320_speed_prot = A320_speed_prot + 1
		if simDR_speed_window_open == 1 and simDR_exped_is_mach == 0 then
			simDR_exped_spd_dial = math.max(vls + 5, math.min(vmax - 5, simDR_exped_spd_dial))
		end
		if math.abs(simDR_exped_alt_dial - simDR_exped_press_alt) < 250 then
			simCMD_sp_alt_hold:once()
		else
			simCMD_level_change:once()					-- OP CLB / OP DES
		end
		rev_click = 1.2									-- triple click (mode reversion, below)
	end
end


function A333_autothrust()

	if simDR_eng1_N2 >= 5 then
		if simDR_eng2_N2 >= 5 then
			single_engine_status = 0
		elseif simDR_eng2_N2 < 5 then
			single_engine_status = 1
		end
	elseif simDR_eng1_N2 < 5 then
		if simDR_eng2_N2 >= 5 then
			single_engine_status = 1
		elseif simDR_eng2_N2 < 5 then
			single_engine_status = 0
		end
	end


	if simDR_gear_on_ground == 1 then
		if single_engine_status == 0 then
			if simDR_fadec_mode_eng1 >= 2 and simDR_fadec_mode_eng2 >= 2 then
				if simDR_autothrottle_mode ~= 0 and A333DR_ap_n1_mode1 ~= 1 and A333DR_ap_n1_mode2 ~= 1 then	-- not with an engine in N1 mode
					simDR_autothrottle_mode	= 0
				end
			end
		elseif single_engine_status == 1 then
		end
	elseif simDR_gear_on_ground == 0 then
		if single_engine_status == 0 then
			if simDR_fadec_mode_eng1 >= 2 and simDR_fadec_mode_eng2 >= 2 then
				if simDR_autothrottle_mode ~= 0 and A333DR_ap_n1_mode1 ~= 1 and A333DR_ap_n1_mode2 ~= 1 then	-- not with an engine in N1 mode
					simDR_autothrottle_mode	= 0
				end
			end
		elseif single_engine_status == 1 then
			if simDR_fadec_mode_eng1 == 3 or simDR_fadec_mode_eng2 == 3 then
				if simDR_autothrottle_mode ~= 0 and A333DR_ap_n1_mode1 ~= 1 and A333DR_ap_n1_mode2 ~= 1 then	-- not with an engine in N1 mode
					simDR_autothrottle_mode	= 0
				end
			end
		end
	end


end


----- MONITOR AI FOR AUTO-BOARD CALL ----------------------------------------------------
function A333_autopilot_monitor_AI()

    if A333DR_init_autopilot_CD == 1 then
        A333_set_autopilot_all_modes()
        A333_set_autopilot_CD()
        A333DR_init_autopilot_CD = 2
    end

end


----- SET STATE FOR ALL MODES -----------------------------------------------------------
function A333_set_autopilot_all_modes()

	simDR_capt_hsi = 0
	simDR_fo_hsi = 1
end

----- SET STATE TO COLD & DARK ----------------------------------------------------------
function A333_set_autopilot_CD() end


----- SET STATE TO ENGINES RUNNING ------------------------------------------------------
function A333_set_autopilot_ER() end


----- FLIGHT START ---------------------------------------------------------------------
function A333_flight_start_autopilot()

    -- ALL MODES ------------------------------------------------------------------------
    A333_set_autopilot_all_modes()


    -- COLD & DARK ----------------------------------------------------------------------
    if simDR_startup_running == 0 then

        A333_set_autopilot_CD()


    -- ENGINES RUNNING ------------------------------------------------------------------
    elseif simDR_startup_running == 1 then

		A333_set_autopilot_ER()

    end

end


--*************************************************************************************--
--** 				                  EVENT CALLBACKS           	    			 **--
--*************************************************************************************--

--function aircraft_load() end

--function aircraft_unload() end

function flight_start()

	A333_flight_start_autopilot()
	if simDR_gear_on_ground == 1 and simDR_speed_window_open == 1 then
		simCMD_spd_intervention:once()					-- A320: managed speed (dashes, dot) on the ground
	end

end

--function flight_crash() end

--function before_physics()

-- FCU altitude window (A320): 100 .. 49 000 ft; the ALT knob stops there (X-Plane let it go far higher)
local function A320_fcu_alt_limits()
	if simDR_exped_alt_dial > 49000 then simDR_exped_alt_dial = 49000
	elseif simDR_exped_alt_dial < 100 then simDR_exped_alt_dial = 100 end
end

function after_physics()

	A320_sidestick_disc()
	A320_fcu_alt_limits()
	-- Auto-convert speed dial between IAS and Mach when mode toggle doesn't
	if simDR_ias_kts > 0 and simDR_mach_no > 0 then
		if simDR_exped_is_mach == 1 and simDR_spd_dial > 1.0 then
			simDR_spd_dial = simDR_spd_dial * simDR_mach_no / simDR_ias_kts
		elseif simDR_exped_is_mach == 0 and simDR_spd_dial > 0 and simDR_spd_dial < 1.0 then
			simDR_spd_dial = simDR_spd_dial * simDR_ias_kts / simDR_mach_no
		end
	end
	A333_autopilot_monitor_AI()
	A333_autopilot()
	A320_nav_arm()
	A320_ground_managed_speed()
	A333_exped()
	A320_mode_reversion_monitor()
	A320_speed_protection()
	A320_ap_monitor()
	A333_autothrust()
	A320_thr_lock()
	A320_athr_monitor()

end

function after_replay()

	A333_autopilot_monitor_AI()
	A333_autopilot()
	A333_autothrust()

end
