--[[
*****************************************************************************************
* Program Script Name	:	A333.switches
* Author Name			:	Alex Unruh
*
*   Revisions:
*   -- DATE --	--- REV NO ---		--- DESCRIPTION ---
*   2021-03-18	0.01a				Start of Dev
*
*
*
*
*****************************************************************************************
*        COPYRIGHT © 2021 Alex Unruh / LAMINAR RESEARCH - ALL RIGHTS RESERVED	        *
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

NUM_BTN_SW_COVERS = 40
NUM_GUARD_COVERS = 11

--*************************************************************************************--
--** 					            GLOBAL VARIABLES                				 **--
--*************************************************************************************--



--*************************************************************************************--
--** 					            LOCAL VARIABLES                 				 **--
--*************************************************************************************--

local int, frac = math.modf(os.clock())
local seed = math.random(1, frac*1000.0)
math.randomseed(seed)

----- BUTTON SWITCH COVER(S) ------------------------------------------------------------
local A333_button_switch_cover_position_target = {}
for i = 0, NUM_BTN_SW_COVERS-1 do
	A333_button_switch_cover_position_target[i] = 0
end

local A333_close_button_cover = {}
local A333_button_switch_cover_CMDhandler = {}


local A333_guard_cover_pos_target = {}
for i = 0, NUM_GUARD_COVERS-1 do
	A333_guard_cover_pos_target[i] = 0
end

local A333_guard_cover_CMDhandler = {}

local seatbelt_smoking_auto_status = 0

local engine1_starter_cutoff_sentinel = 0
local engine2_starter_cutoff_sentinel = 0
local parking_brake_sentinel = 0
local engine1_starter_lift_flag = 0
local engine2_starter_lift_flag = 0

local A333_rudder_trim_sel_dial_position_target = 0

local window_heat1_target = 0
local window_heat2_target = 0
local window_heat3_target = 0
local window_heat4_target = 0

local apu_master_pos_when_bat_off = 0
local AC_ESS_feed_pos = 0
local bus_tie_pos = 0
local Comm_PWR_pos = 0
local Galley_PWR_pos = 0

local hot_air1_pos = 0
local hot_air2_pos = 0

local left_pump1_pos = 0
local left_pump2_pos = 0
local left_standby_pump_pos = 0

local right_pump1_pos = 0
local right_pump2_pos = 0
local right_standby_pump_pos = 0

local center_left_pump_pos = 0
local center_right_pump_pos = 0

local fuel_wing_crossfeed_pos = 0

local fuel_center_xfr_pos = 0
local fuel_trim_xfr_pos = 0
local fuel_outer_tank_xfr_pos = 0

local RAT_pos = 0
local green_hyd_pump_tog_pos = 0
local blue_hyd_pump_tog_pos = 0
local yellow_hyd_pump_tog_pos = 0

local emergency_call_switch_pos = 0

local pax_oxy_reset_pos = 0

local adirs_ir1_pos = 0
local adirs_ir3_pos = 0
local adirs_ir2_pos = 0

local adirs_adr1_pos = 0
local adirs_adr3_pos = 0
local adirs_adr2_pos = 0

local fcc_prim1 = 0
local fcc_prim2 = 0
local fcc_prim3 = 0
local fcc_sec1 = 0
local fcc_sec2 = 0

local pax_sys_pos = 0
local pax_satcom_pos = 0
local pax_IFEC_pos = 0

local cargo_fwd_isol_valve_pos = 0
local cargo_bulk_isol_valve_pos = 0
local cargo_hot_air_pos = 0

local evac_command_pos = 0

local phase1_gate = 0

local terr_on_capt_pos = 0
local terr_on_fo_pos = 0
local true_north_pos = 0

local flight_rcdr_mode_store = 0
local flight_rcdr_mode_timer = 0

local apu_bleed_pos = 0
local apu_bleed_sentinel = 0

local audio_panel_capt_volume_0_init = 1.0 -- math.random()
local audio_panel_capt_volume_1_init = math.random()
local audio_panel_capt_volume_7_init = math.random()
local audio_panel_capt_volume_8_init = math.random()
local audio_panel_capt_volume_9_init = math.random()
local audio_panel_capt_volume_10_init = math.random()
local audio_panel_capt_volume_11_init = math.random()
local audio_panel_capt_volume_12_init = math.random()

local audio_panel_fo_volume_0_init = math.random()
local audio_panel_fo_volume_1_init = math.random()
local audio_panel_fo_volume_7_init = math.random()
local audio_panel_fo_volume_8_init = math.random()
local audio_panel_fo_volume_9_init = math.random()
local audio_panel_fo_volume_10_init = math.random()
local audio_panel_fo_volume_11_init = math.random()
local audio_panel_fo_volume_12_init = math.random()

local brake_fan_request = 0

local annun_flag = 0

--*************************************************************************************--
--** 				                X-PLANE DATAREFS            			    	 **--
--*************************************************************************************--

simDR_startup_running               = find_dataref("sim/operation/prefs/startup_running")

simDR_gear_on_ground				= find_dataref("sim/flightmodel2/gear/on_ground[1]")
simDR_aircraft_groundspeed			= find_dataref("sim/flightmodel/position/groundspeed")
simDR_main_gear_L_on_ground			= find_dataref("sim/flightmodel2/gear/on_ground[1]")
simDR_main_gear_R_on_ground			= find_dataref("sim/flightmodel2/gear/on_ground[2]")
simDR_main_gear_L_deploy			= find_dataref("sim/flightmodel2/gear/deploy_ratio[1]")
simDR_main_gear_R_deploy			= find_dataref("sim/flightmodel2/gear/deploy_ratio[2]")
simDR_gear_handle_down				= find_dataref("sim/cockpit2/controls/gear_handle_down")
simDR_aileron_trim					= find_dataref("sim/cockpit2/controls/aileron_trim")
simDR_EFIS_map_range_capt			= find_dataref("sim/cockpit2/EFIS/map_range")
simDR_EFIS_map_range_fo				= find_dataref("sim/cockpit2/EFIS/map_range_copilot")
simDR_nosewheel_steer_on			= find_dataref("sim/cockpit2/controls/nosewheel_steer_on")
simDR_has_antiskid					= find_dataref("sim/aircraft/gear/acf_has_abs")
simDR_yellow_hyd_press				= find_dataref("sim/cockpit2/hydraulics/indicators/hydraulic_pressure_2")
simDR_ap_servos_on					= find_dataref("sim/cockpit2/autopilot/servos_on")
simDR_running_time					= find_dataref("sim/time/total_running_time_sec")
simDR_rudder_trim_ratio				= find_dataref("sim/cockpit2/controls/rudder_trim")
simDR_rudder_trim_time				= find_dataref("sim/aircraft/controls/acf_rudd_trim_time")
simDR_sb_speedbrake_ratio			= find_dataref("sim/cockpit2/controls/speedbrake_ratio")
simDR_sb_flap_handle				= find_dataref("sim/cockpit2/controls/flap_handle_request_ratio")
simDR_sb_fadec_mode					= find_dataref("sim/flightmodel/engine/ENGN_fadec_pow_req")
simDR_sb_alpha_warn_1				= find_dataref("sim/flightmodel2/controls/airbus_speed_warn_thro_0")
simDR_sb_alpha_warn_2				= find_dataref("sim/flightmodel2/controls/airbus_speed_warn_thro_1")
simDR_sb_elev_fail_up				= find_dataref("sim/operation/failures/rel_elv_U")
simDR_sb_elev_fail_dn				= find_dataref("sim/operation/failures/rel_elv_D")
simDR_override_wheel_steer			= find_dataref("sim/operation/override/override_wheel_steer")
simDR_nose_tire_steer				= find_dataref("sim/flightmodel/parts/tire_steer_act[0]")
simDR_rudder_pedals					= find_dataref("sim/cockpit2/controls/yoke_heading_ratio")
simDR_yoke_roll						= find_dataref("sim/cockpit2/controls/yoke_roll_ratio")
simDR_joy_axis_value				= find_dataref("sim/joystick/joy_mapped_axis_value")	-- [37] nosewheel tiller axis

simDR_EFIS_map_mode					= find_dataref("sim/cockpit2/EFIS/map_mode")
simDR_EFIS_map_HSI_mode				= find_dataref("sim/cockpit2/EFIS/map_mode_is_HSI")
simDR_EFIS_map_mode_fo				= find_dataref("sim/cockpit2/EFIS/map_mode_copilot")
simDR_EFIS_map_HSI_mode_fo			= find_dataref("sim/cockpit2/EFIS/map_mode_is_HSI_copilot")

simDR_EFIS_airport_on_capt			= find_dataref("sim/cockpit2/EFIS/EFIS_airport_on")
simDR_EFIS_fix_on_capt				= find_dataref("sim/cockpit2/EFIS/EFIS_fix_on")
simDR_EFIS_vor_on_capt				= find_dataref("sim/cockpit2/EFIS/EFIS_vor_on")
simDR_EFIS_ndb_on_capt				= find_dataref("sim/cockpit2/EFIS/EFIS_ndb_on")
simDR_EFIS_cstr_on_capt				= find_dataref("sim/cockpit2/EFIS/EFIS_data_on")

simDR_EFIS_airport_on_fo			= find_dataref("sim/cockpit2/EFIS/EFIS_airport_on_copilot")
simDR_EFIS_fix_on_fo				= find_dataref("sim/cockpit2/EFIS/EFIS_fix_on_copilot")
simDR_EFIS_vor_on_fo				= find_dataref("sim/cockpit2/EFIS/EFIS_vor_on_copilot")
simDR_EFIS_ndb_on_fo				= find_dataref("sim/cockpit2/EFIS/EFIS_ndb_on_copilot")
simDR_EFIS_cstr_on_fo				= find_dataref("sim/cockpit2/EFIS/EFIS_data_on_copilot")

simDR_terr_on_nd_capt				= find_dataref("sim/cockpit2/EFIS/EFIS_terrain_on")
simDR_terr_on_nd_fo					= find_dataref("sim/cockpit2/EFIS/EFIS_terrain_on_copilot")

simDR_tru_north_capt				= find_dataref("sim/cockpit2/EFIS/true_north")
simDR_tru_north_fo					= find_dataref("sim/cockpit2/EFIS/true_north_copilot")

simDR_weather_on_capt				= find_dataref("sim/cockpit2/EFIS/EFIS_weather_on")
simDR_weather_on_fo					= find_dataref("sim/cockpit2/EFIS/EFIS_weather_on_copilot")

simDR_seatbelt_signs				= find_dataref("sim/cockpit2/switches/fasten_seat_belts")
simDR_smoking_signs					= find_dataref("sim/cockpit2/switches/no_smoking")

simDR_flaps_status					= find_dataref("sim/cockpit2/controls/flap_system_deploy_ratio")

simDR_gear_status1					= find_dataref("sim/flightmodel2/gear/deploy_ratio[0]")
simDR_gear_status2					= find_dataref("sim/flightmodel2/gear/deploy_ratio[1]")
simDR_gear_status3					= find_dataref("sim/flightmodel2/gear/deploy_ratio[2]")

simDR_apu_switch					= find_dataref("sim/cockpit2/electrical/APU_starter_switch")

simDR_engine1_running				= find_dataref("sim/flightmodel2/engines/engine_is_burning_fuel[0]")
simDR_engine2_running				= find_dataref("sim/flightmodel2/engines/engine_is_burning_fuel[1]")

simDR_eng1_fuel_pump_tog			= find_dataref("sim/cockpit2/engine/actuators/fuel_pump_on[0]")
simDR_eng2_fuel_pump_tog			= find_dataref("sim/cockpit2/engine/actuators/fuel_pump_on[1]")

simDR_window_heat1					= find_dataref("sim/cockpit2/ice/ice_window_heat_on_window[0]")
simDR_window_heat2					= find_dataref("sim/cockpit2/ice/ice_window_heat_on_window[1]")
simDR_window_heat3					= find_dataref("sim/cockpit2/ice/ice_window_heat_on_window[2]")
simDR_window_heat4					= find_dataref("sim/cockpit2/ice/ice_window_heat_on_window[3]")

simDR_window_heat1_fail				= find_dataref("sim/operation/failures/rel_ice_window_heat")
simDR_window_heat2_fail				= find_dataref("sim/operation/failures/rel_ice_window_heat_cop")
simDR_window_heat3_fail				= find_dataref("sim/operation/failures/rel_ice_window_heat_l_side")
simDR_window_heat4_fail				= find_dataref("sim/operation/failures/rel_ice_window_heat_r_side")

simDR_pitot_heat_pilot				= find_dataref("sim/cockpit2/ice/ice_pitot_heat_on_pilot")
simDR_pitot_heat_copilot			= find_dataref("sim/cockpit2/ice/ice_pitot_heat_on_copilot")
simDR_pitot_heat_stby				= find_dataref("sim/cockpit2/ice/ice_pitot_heat_on_standby")
simDR_AOA_heat_pilot				= find_dataref("sim/cockpit2/ice/ice_AOA_heat_on")
simDR_AOA_heat_copilot				= find_dataref("sim/cockpit2/ice/ice_AOA_heat_on_copilot")
simDR_static_heat_pilot				= find_dataref("sim/cockpit2/ice/ice_static_heat_on_pilot")
simDR_static_heat_copilot			= find_dataref("sim/cockpit2/ice/ice_static_heat_on_copilot")
simDR_static_heat_standby			= find_dataref("sim/cockpit2/ice/ice_static_heat_on_standby")
simDR_ice_detect					= find_dataref("sim/cockpit2/ice/ice_detect_on")

simDR_wing_heat_left				= find_dataref("sim/cockpit2/ice/ice_surface_hot_bleed_air_left_on")
simDR_wing_heat_right				= find_dataref("sim/cockpit2/ice/ice_surface_hot_bleed_air_right_on")
simDR_engine1_heat					= find_dataref("sim/cockpit2/ice/cowling_thermal_anti_ice_per_engine[0]")
simDR_engine2_heat					= find_dataref("sim/cockpit2/ice/cowling_thermal_anti_ice_per_engine[1]")

simDR_battery1						= find_dataref("sim/cockpit2/electrical/battery_on[0]")
simDR_battery2						= find_dataref("sim/cockpit2/electrical/battery_on[1]")
simDR_battery_apu					= find_dataref("sim/cockpit2/electrical/battery_on[2]")
simDR_apu_batt_volts				= find_dataref("sim/cockpit2/electrical/battery_voltage_actual_volts[2]")

simDR_gen1_amps						= find_dataref("sim/cockpit2/electrical/generator_amps[0]")
simDR_gen2_amps						= find_dataref("sim/cockpit2/electrical/generator_amps[1]")
simDR_apu_gen_amps					= find_dataref("sim/cockpit2/electrical/APU_generator_amps")

simDR_generator1					= find_dataref("sim/cockpit2/electrical/generator_on[0]")
simDR_generator2					= find_dataref("sim/cockpit2/electrical/generator_on[1]")
simDR_APU_generator					= find_dataref("sim/cockpit2/electrical/APU_generator_on")
simDR_APU_running					= find_dataref("sim/cockpit2/electrical/APU_running")
simDR_IDG1_disconnect				= find_dataref("sim/operation/failures/rel_genera0")
simDR_IDG2_disconnect				= find_dataref("sim/operation/failures/rel_genera1")
simDR_bus_tie						= find_dataref("sim/cockpit2/electrical/cross_tie")
simDR_ESS_bus_assign				= find_dataref("sim/aircraft/electrical/essential_ties")

simDR_bus1_volts					= find_dataref("sim/cockpit2/electrical/bus_volts[0]")
simDR_bus2_volts					= find_dataref("sim/cockpit2/electrical/bus_volts[1]")

simDR_ext_a_status					= find_dataref("sim/cockpit/electrical/gpu_on")
simDR_gpu_volts						= find_dataref("sim/cockpit2/electrical/GPU_generator_volts")	-- X-Plane's ground power unit, 115 V once it is there

simDR_eng1_bleed					= find_dataref("sim/cockpit2/bleedair/actuators/engine_bleed_sov[0]")
simDR_eng2_bleed					= find_dataref("sim/cockpit2/bleedair/actuators/engine_bleed_sov[1]")
simDR_apu_bleed						= find_dataref("sim/cockpit2/bleedair/actuators/apu_bleed")
simDR_apu_N1						= find_dataref("sim/cockpit2/electrical/APU_N1_percent")
simDR_pack1							= find_dataref("sim/cockpit2/bleedair/actuators/pack_left")
simDR_pack2							= find_dataref("sim/cockpit2/bleedair/actuators/pack_right")
simDR_isol_valve_right				= find_dataref("sim/cockpit2/bleedair/actuators/isol_valve_right")

simDR_engine1_starter_running		= find_dataref("sim/flightmodel2/engines/starter_is_running[0]")
simDR_engine2_starter_running		= find_dataref("sim/flightmodel2/engines/starter_is_running[1]")

simDR_parking_brake					= find_dataref("sim/cockpit2/controls/parking_brake_ratio")

simDR_auto_brake					= find_dataref("laminar/A333/autobrake/level")		-- A333.autobrk320 (X-Plane's autobrake is kept off)
simDR_brake_fan						= find_dataref("sim/cockpit2/controls/brake_fan_on")

simDR_engine1_hyd_green				= find_dataref("sim/cockpit2/hydraulics/actuators/engine_pumpA[0]")
simDR_engine1_hyd_yellow			= find_dataref("sim/cockpit2/hydraulics/actuators/engine_pumpB[0]") -- doesn't exist, but needs to be set to 0
simDR_engine1_hyd_blue				= find_dataref("sim/cockpit2/hydraulics/actuators/engine_pumpC[0]")

simDR_engine2_hyd_green				= find_dataref("sim/cockpit2/hydraulics/actuators/engine_pumpA[1]")
simDR_engine2_hyd_yellow			= find_dataref("sim/cockpit2/hydraulics/actuators/engine_pumpB[1]")
simDR_engine2_hyd_blue				= find_dataref("sim/cockpit2/hydraulics/actuators/engine_pumpC[1]") -- doesn't exist, but needs to be set to 0

simDR_elec_hyd_green				= find_dataref("sim/cockpit2/hydraulics/actuators/electric_hydraulic_pump_on")
simDR_elec_hyd_yellow				= find_dataref("sim/cockpit2/hydraulics/actuators/electric_hydraulic_pump3_on")
simDR_elec_hyd_blue					= find_dataref("sim/cockpit2/hydraulics/actuators/electric_hydraulic_pump2_on")
A333DR_maint_blue_ovrd				= find_dataref("laminar/A333/maint/blue_pump_ovrd")	-- A333.maint320

simDR_ram_air_turbine				= find_dataref("sim/cockpit2/hydraulics/actuators/ram_air_turbine_on")
simDR_hyd_PTU						= find_dataref("sim/cockpit2/hydraulics/actuators/PTU")
simDR_eng1_burning_fuel				= find_dataref("sim/flightmodel2/engines/engine_is_burning_fuel[0]")
simDR_eng2_burning_fuel				= find_dataref("sim/flightmodel2/engines/engine_is_burning_fuel[1]")
simDR_crew_oxy						= find_dataref("sim/cockpit2/oxygen/actuators/o2_valve_on")
simDR_pax_oxy_fail					= find_dataref("sim/operation/failures/rel_pass_o2_on")
simDR_oxy_cabin_alt					= find_dataref("sim/cockpit2/pressurization/indicators/cabin_altitude_ft")
A333DR_oxy_mask_guard				= create_dataref("laminar/A333/buttons/oxy/mask_guard", "number")
A333DR_oxy_mask_guard_pos			= create_dataref("laminar/A333/buttons/oxy/mask_guard_pos", "number")

simDR_ahars1_fail_state				= find_dataref("sim/operation/failures/rel_g_arthorz")
simDR_ahars2_fail_state				= find_dataref("sim/operation/failures/rel_g_arthorz_2")
simDR_adc1_fail_state				= find_dataref("sim/operation/failures/rel_adc_comp")
simDR_adc2_fail_state				= find_dataref("sim/operation/failures/rel_adc_comp_2")

simDR_cabin_fan_mode				= find_dataref("sim/cockpit2/pressurization/actuators/fan_setting")

simDR_yaw_damper					= find_dataref("sim/cockpit2/switches/yaw_damper_on")

simDR_cockpit_door					= find_dataref("sim/flightmodel2/misc/door_open_ratio[11]")
A320DR_ckd_leaf_sw					= find_dataref("laminar/A333/cockpit_door/leaf")		-- the door leaf (A333.ckptdoor320)

simDR_capt_wiper					= find_dataref("sim/cockpit2/switches/wiper_speed_switch[0]")
simDR_fo_wiper						= find_dataref("sim/cockpit2/switches/wiper_speed_switch[1]")

-- BAROMETER

simDR_captain_barometer				= find_dataref("sim/cockpit2/gauges/actuators/barometer_setting_in_hg_pilot")
simDR_first_officer_barometer		= find_dataref("sim/cockpit2/gauges/actuators/barometer_setting_in_hg_copilot")

-- AUDIO VOLUME

simDR_capt_com1_volume				= find_dataref("sim/cockpit2/radios/actuators/audio_volume_com1")
simDR_capt_com2_volume				= find_dataref("sim/cockpit2/radios/actuators/audio_volume_com2")
simDR_capt_LS_volume				= find_dataref("sim/cockpit2/radios/actuators/audio_volume_nav1")
simDR_capt_nav1_volume				= find_dataref("sim/cockpit2/radios/actuators/audio_volume_nav3")
simDR_capt_nav2_volume				= find_dataref("sim/cockpit2/radios/actuators/audio_volume_nav4")
simDR_capt_adf1_volume				= find_dataref("sim/cockpit2/radios/actuators/audio_volume_adf1")
simDR_capt_adf2_volume				= find_dataref("sim/cockpit2/radios/actuators/audio_volume_adf2")
simDR_capt_marker_volume			= find_dataref("sim/cockpit2/radios/actuators/audio_volume_mark")

simDR_fo_com1_volume				= find_dataref("sim/cockpit2/radios/actuators/audio_volume_com1_copilot")
simDR_fo_com2_volume				= find_dataref("sim/cockpit2/radios/actuators/audio_volume_com2_copilot")
simDR_fo_LS_volume					= find_dataref("sim/cockpit2/radios/actuators/audio_volume_nav2_copilot")
simDR_fo_nav1_volume				= find_dataref("sim/cockpit2/radios/actuators/audio_volume_nav3_copilot")
simDR_fo_nav2_volume				= find_dataref("sim/cockpit2/radios/actuators/audio_volume_nav4_copilot")
simDR_fo_adf1_volume				= find_dataref("sim/cockpit2/radios/actuators/audio_volume_adf1_copilot")
simDR_fo_adf2_volume				= find_dataref("sim/cockpit2/radios/actuators/audio_volume_adf2_copilot")
simDR_fo_marker_volume				= find_dataref("sim/cockpit2/radios/actuators/audio_volume_mark_copilot")
A320DR_ilcp_capt_loud				= find_dataref("laminar/A333/ilcp/capt_loud")	-- LOUD SPEAKER knobs (A333.ilcp320)
A320DR_ilcp_fo_loud					= find_dataref("laminar/A333/ilcp/fo_loud")

-- LIGHTING LEVELS

simDR_instrument_brightness			= find_dataref("sim/cockpit2/switches/instrument_brightness_ratio")
simDR_generic_brightness			= find_dataref("sim/cockpit2/switches/generic_lights_switch")
simDR_landing_light_brightness		= find_dataref("sim/cockpit2/switches/landing_lights_switch")

simDR_fail_bus0						= find_dataref("sim/operation/failures/rel_bus0_other_bus")
simDR_fail_bus1						= find_dataref("sim/operation/failures/rel_bus1_other_bus")
simDR_fail_elec1					= find_dataref("sim/operation/failures/rel_esys")
simDR_fail_elec2					= find_dataref("sim/operation/failures/rel_esys2")
simDR_fail_apu						= find_dataref("sim/operation/failures/rel_apu")

simDR_sun_pitch						= find_dataref("sim/graphics/scenery/sun_pitch_degrees")

--*************************************************************************************--
--** 				              FIND CUSTOM DATAREFS             			    	 **--
--*************************************************************************************--

A333_ahars1_starting				= find_dataref("laminar/A333/adirs/ir1_starting")
A333_ahars2_starting				= find_dataref("laminar/A333/adirs/ir2_starting")

A333DR_audio_panel_capt_volume_0	= find_dataref("laminar/A333/audio/capt/volume_pos_0")
A333DR_audio_panel_capt_volume_1	= find_dataref("laminar/A333/audio/capt/volume_pos_1")
A333DR_audio_panel_capt_volume_7	= find_dataref("laminar/A333/audio/capt/volume_pos_7")
A333DR_audio_panel_capt_volume_8	= find_dataref("laminar/A333/audio/capt/volume_pos_8")
A333DR_audio_panel_capt_volume_9	= find_dataref("laminar/A333/audio/capt/volume_pos_9")
A333DR_audio_panel_capt_volume_10	= find_dataref("laminar/A333/audio/capt/volume_pos_10")
A333DR_audio_panel_capt_volume_11	= find_dataref("laminar/A333/audio/capt/volume_pos_11")
A333DR_audio_panel_capt_volume_12	= find_dataref("laminar/A333/audio/capt/volume_pos_12")

A333DR_audio_panel_fo_volume_0		= find_dataref("laminar/A333/audio/fo/volume_pos_0")
A333DR_audio_panel_fo_volume_1		= find_dataref("laminar/A333/audio/fo/volume_pos_1")
A333DR_audio_panel_fo_volume_7		= find_dataref("laminar/A333/audio/fo/volume_pos_7")
A333DR_audio_panel_fo_volume_8		= find_dataref("laminar/A333/audio/fo/volume_pos_8")
A333DR_audio_panel_fo_volume_9		= find_dataref("laminar/A333/audio/fo/volume_pos_9")
A333DR_audio_panel_fo_volume_10		= find_dataref("laminar/A333/audio/fo/volume_pos_10")
A333DR_audio_panel_fo_volume_11		= find_dataref("laminar/A333/audio/fo/volume_pos_11")
A333DR_audio_panel_fo_volume_12		= find_dataref("laminar/A333/audio/fo/volume_pos_12")

A333DR_audio_panel_capt_voice_status	= find_dataref("laminar/A333/audio/capt_voice_status")
A333DR_audio_panel_fo_voice_status		= find_dataref("laminar/A333/audio/fo_voice_status")

A333DR_forward_flood_rheo			= find_dataref("laminar/a333/rheostats/flood_brightness")

A333DR_emer_exit_lt_switch_pos		= find_dataref("laminar/a333/switches/emer_exit_lt_pos")
A333DR_strobe_switch_pos			= find_dataref("laminar/a333/switches/strobe_pos")
A333DR_nav_light_switch_pos			= find_dataref("laminar/a333/switches/nav_pos")

A333DR_eng_mode_selector_pos		= find_dataref("sim/cockpit2/engine/actuators/eng_mode_selector")

A333_ann_light_switch_pos			= find_dataref("laminar/a333/switches/ann_light_pos")

--*************************************************************************************--
--** 				        CREATE READ-ONLY CUSTOM DATAREFS               	         **--
--*************************************************************************************--

----- BUTTON SWITCH COVER(S) ------------------------------------------------------------
A333_button_switch_cover_position	= create_dataref("laminar/A333/button_switch/cover_position", "array[" .. tostring(NUM_BTN_SW_COVERS) .. "]")
A333_guard_cover_pos				= create_dataref("laminar/A333/button_switch/guard_cover_pos", "array[" .. tostring(NUM_GUARD_COVERS) .. "]")

----- EFIS CONTROLS ---------------------------------------------------------------------

A333_EFIS_mode_knob_captain			= create_dataref("laminar/A333/knobs/EFIS_mode_pos_capt", "number")
A333_EFIS_mode_knob_fo				= create_dataref("laminar/A333/knobs/EFIS_mode_pos_fo", "number")
A333_ECAM_on_EFIS_captain			= create_dataref("laminar/A333/ECAM_on_EFIS_capt", "number")
A333_ECAM_on_EFIS_fo				= create_dataref("laminar/A333/ECAM_on_EFIS_fo", "number")

A333_EFIS_CSTR_capt					= create_dataref("laminar/A333/buttons/EFIS_CSTR_captain_pos", "number")
A333_EFIS_WPT_capt					= create_dataref("laminar/A333/buttons/EFIS_WPT_captain_pos", "number")
A333_EFIS_VOR_capt					= create_dataref("laminar/A333/buttons/EFIS_VOR_captain_pos", "number")
A333_EFIS_NDB_capt					= create_dataref("laminar/A333/buttons/EFIS_NDB_captain_pos", "number")
A333_EFIS_ARPT_capt					= create_dataref("laminar/A333/buttons/EFIS_ARPT_captain_pos", "number")

A333_EFIS_CSTR_fo					= create_dataref("laminar/A333/buttons/EFIS_CSTR_fo_pos", "number")
A333_EFIS_WPT_fo					= create_dataref("laminar/A333/buttons/EFIS_WPT_fo_pos", "number")
A333_EFIS_VOR_fo					= create_dataref("laminar/A333/buttons/EFIS_VOR_fo_pos", "number")
A333_EFIS_NDB_fo					= create_dataref("laminar/A333/buttons/EFIS_NDB_fo_pos", "number")
A333_EFIS_ARPT_fo					= create_dataref("laminar/A333/buttons/EFIS_ARPT_fo_pos", "number")

A333_terr_on_nd_capt				= create_dataref("laminar/A333/buttons/EFIS_terr_on_nd_capt", "number")
A333_terr_on_nd_fo					= create_dataref("laminar/A333/buttons/EFIS_terr_on_nd_fo", "number")

A333_tru_north_pos					= create_dataref("laminar/A333/buttons/EFIS_true_north_ref_pos", "number")

A333_weather_radar_switch_pos		= create_dataref("laminar/A333/switches/weather_radar_pos", "number")

A333_pfd_nd_swap_capt_pos			= create_dataref("laminar/A333/buttons/pfd_nd_swap_capt_pos", "number")
A333_pfd_nd_swap_fo_pos				= create_dataref("laminar/A333/buttons/pfd_nd_swap_fo_pos", "number")

A333_pfd_nd_capt_swap_status		= create_dataref("laminar/A333/buttons/pfd_nd_swap_capt_status", "number")
A333_pfd_nd_fo_swap_status			= create_dataref("laminar/A333/buttons/pfd_nd_swap_fo_status", "number")

A333_capt_flight_director_pos		= create_dataref("laminar/A333/buttons/capt_fd_pos", "number")
A333_fo_flight_director_pos			= create_dataref("laminar/A333/buttons/fo_fd_pos", "number")
A333_capt_ils_bars_pos				= create_dataref("laminar/A333/buttons/capt_ls_pos", "number")
A333_fo_ils_bars_pos				= create_dataref("laminar/A333/buttons/fo_ls_pos", "number")
A333_chrono_capt_pos				= create_dataref("laminar/A333/buttons/chrono_capt_pos", "number")	-- glareshield CHRONO pushbuttons, 1 while held
A333_chrono_fo_pos					= create_dataref("laminar/A333/buttons/chrono_fo_pos", "number")

A333_capt_ls_bars_status			= create_dataref("laminar/A333/status/capt_ls_bars", "number")
A333_fo_ls_bars_status				= create_dataref("laminar/A333/status/fo_ls_bars", "number")

----- SMOKING / SEATBELTS ---------------------------------------------------------------

A333_switches_seatbelts				= create_dataref("laminar/A333/switches/fasten_seatbelts", "number")
A333_switches_no_smoking			= create_dataref("laminar/A333/switches/no_smoking", "number")
simDR_signs_cabin_alt				= find_dataref("sim/cockpit2/pressurization/indicators/cabin_altitude_ft")
A333DR_signs_ac1					= find_dataref("laminar/A333/ecam/elec320/ac1")
A333DR_signs_dc_ess				= find_dataref("laminar/A333/ecam/elec320/dc_ess")
A333DR_signs_dc_ess_shed			= find_dataref("laminar/A333/ecam/elec320/dc_ess_shed")
A333_signs_emer_lights				= create_dataref("laminar/A333/lights/emer_lights_on", "number")
A333_signs_exit_signs				= create_dataref("laminar/A333/lights/exit_signs_on", "number")

----- APU -------------------------------------------------------------------------------

A333_buttons_APU_master				= create_dataref("laminar/A333/buttons/APU_master", "number")
A333_buttons_APU_start				= create_dataref("laminar/A333/buttons/APU_start", "number")
function A333_apu_start_request_DRhandler() end
A333_apu_start_request				= create_dataref("laminar/A333/apu/start_request", "number", A333_apu_start_request_DRhandler)

----- ANTI ICE --------------------------------------------------------------------------

A333_buttons_probe_window_ice		= create_dataref("laminar/A333/buttons/window_probe_ice", "number")
A333_probe_window_heat_monitor		= create_dataref("laminar/A333/monitors/probe_window_heat", "number")
A333_engine_anti_ice1				= create_dataref("laminar/A333/buttons/engine_anti_ice1", "number")
A333_engine_anti_ice2				= create_dataref("laminar/A333/buttons/engine_anti_ice2", "number")
A333_wing_anti_ice					= create_dataref("laminar/A333/buttons/wing_anti_ice", "number")
function A333_ai_sel_DRhandler() end
A333_ai_eng1_sel					= create_dataref("laminar/A333/anti_ice/eng1_sel", "number", A333_ai_sel_DRhandler)
A333_ai_eng2_sel					= create_dataref("laminar/A333/anti_ice/eng2_sel", "number", A333_ai_sel_DRhandler)
A333_ai_wing_sel					= create_dataref("laminar/A333/anti_ice/wing_sel", "number", A333_ai_sel_DRhandler)

A333_window1_temp					= create_dataref("laminar/A333/anti_ice/window_temp1", "number")
A333_window2_temp					= create_dataref("laminar/A333/anti_ice/window_temp2", "number")
A333_window3_temp					= create_dataref("laminar/A333/anti_ice/window_temp3", "number")
A333_window4_temp					= create_dataref("laminar/A333/anti_ice/window_temp4", "number")

---- RUDDER TRIM ------------------------------------------------------------------------

A333DR_rudder_trim_sel_dial_pos		= create_dataref("laminar/A333/flt_ctrls/rudder_trim/sel_dial_pos", "number")
-- RUD TRIM knob turned with the mouse (drag / wheel), -1 (left) .. 1 (right); the notifier makes it writable
function A333_rudder_trim_knob_written() end
A333DR_rudder_trim_knob_input		= create_dataref("laminar/A333/flt_ctrls/rudder_trim/knob_input", "number", A333_rudder_trim_knob_written)
A333DR_rudder_trim_reset_pos		= create_dataref("laminar/A333/buttons/rudder_trim_reset", "number")

---- DOOR -------------------------------------------------------------------------------

A333_cockpit_door_lock_pos			= create_dataref("laminar/A333/switches/cockpit_door_lock_pos", "number")

---- ELECTRICAL -------------------------------------------------------------------------

A333_switches_battery_sel			= create_dataref("laminar/A333/switches/battery_display_pos", "number")
A333_buttons_battery1_pos			= create_dataref("laminar/A333/buttons/battery1_pos", "number")
A333_buttons_battery2_pos			= create_dataref("laminar/A333/buttons/battery2_pos", "number")
A333_buttons_batteryAPU_pos			= create_dataref("laminar/A333/buttons/APU_batt_pos", "number")

A333_buttons_gen1_pos				= create_dataref("laminar/A333/buttons/gen1_pos", "number")
A333_buttons_gen2_pos				= create_dataref("laminar/A333/buttons/gen2_pos", "number")
A333_buttons_gen_apu_pos			= create_dataref("laminar/A333/buttons/gen_apu_pos", "number")

A333_buttons_idg1_discon_pos		= create_dataref("laminar/A333/buttons/IDG1_discon_pos", "number")
A333_buttons_idg2_discon_pos		= create_dataref("laminar/A333/buttons/IDG2_discon_pos", "number")

A333_IDG1_status					= create_dataref("laminar/A333/status/elec/IDG1", "number")
A333_IDG2_status					= create_dataref("laminar/A333/status/elec/IDG2", "number")

A333_buttons_bus_tie_pos			= create_dataref("laminar/A333/buttons/bus_tie_pos", "number")

A333_buttons_galley_pos				= create_dataref("laminar/A333/buttons/galley_pos", "number")
A333_buttons_commercial_pos			= create_dataref("laminar/A333/buttons/commercial_pos", "number")
A333_buttons_ACESS_FEED_pos			= create_dataref("laminar/A333/buttons/AC_ESS_FEED_pos", "number")
A333_buttons_extA_pos				= create_dataref("laminar/A333/buttons/ext_power_A_pos", "number")
-- Seat armrests, 0 = down, 1 = folded up (animated towards the target set by the toggles)
A333_armrest_capt_in_pos				= create_dataref("laminar/A333/seats/armrest_capt_in_pos", "number")
A333_armrest_capt_out_pos				= create_dataref("laminar/A333/seats/armrest_capt_out_pos", "number")
A333_armrest_fo_in_pos					= create_dataref("laminar/A333/seats/armrest_fo_in_pos", "number")
A333_armrest_fo_out_pos					= create_dataref("laminar/A333/seats/armrest_fo_out_pos", "number")
A333_pedals_disc_capt_pos				= create_dataref("laminar/A333/buttons/pedals_disc_capt_pos", "number")	-- PEDALS DISC pushbuttons on the tillers, 1 while held
A333_pedals_disc_fo_pos					= create_dataref("laminar/A333/buttons/pedals_disc_fo_pos", "number")
-- Tillers (steering hand wheels), one per side, turned with the mouse. A333_tiller_spring() sees a turn as a value
-- it did not write itself, and the notifiers also count as a turn: X-Plane writes the dataref while the tiller is
-- dragged even when the value stays the same, as at the 75 deg stop, where it went back to centre 0.3 s later
-- although the drag went on.
function A333_tiller_capt_written() if A333_tiller_capt then A333_tiller_capt.touched = simDR_running_time end end
function A333_tiller_fo_written() if A333_tiller_fo then A333_tiller_fo.touched = simDR_running_time end end
A333_tiller_capt_deg					= create_dataref("laminar/A333/controls/tiller_capt_deg", "number", A333_tiller_capt_written)	-- -75 (left) .. 75 (right)
A333_tiller_fo_deg					= create_dataref("laminar/A333/controls/tiller_fo_deg", "number", A333_tiller_fo_written)
A333_tiller_deg						= create_dataref("laminar/A333/controls/tiller_deg", "number")	-- sum of both tillers, -75 .. 75 (read only)
A333_buttons_extB_pos				= create_dataref("laminar/A333/buttons/ext_power_B_pos", "number")

A333_status_GPU_avail				= create_dataref("laminar/A333/status/GPU_avail", "number")
A333_status_GPU_connected			= create_dataref("laminar/A333/status/GPU_connected", "number")

---- BLEED AIR --------------------------------------------------------------------------

A333_switches_pack1_pos				= create_dataref("laminar/A333/buttons/pack_1_pos", "number")
A333_switches_pack2_pos				= create_dataref("laminar/A333/buttons/pack_2_pos", "number")
A333_switches_eng1_bleed_pos		= create_dataref("laminar/A333/buttons/eng_bleed_1_pos", "number")
A333_switches_eng2_bleed_pos		= create_dataref("laminar/A333/buttons/eng_bleed_2_pos", "number")
A333_switches_apu_bleed_pos			= create_dataref("laminar/A333/buttons/apu_bleed_pos", "number")
A333_knobs_pack_flow_pos			= create_dataref("laminar/A333/pressurization/knobs/pack_flow_pos", "number")
A333_knobs_bleed_isol_valve_pos		= create_dataref("laminar/A333/pressurization/knobs/pack_isol_valve_pos", "number")
A333_switches_ram_air_pos			= create_dataref("laminar/A333/buttons/ram_air_pos", "number")
A333_status_ram_air_valve			= create_dataref("laminar/A333/ecam/BLEED/ram_air_status", "number")
A333_switches_hot_air1_pos			= create_dataref("laminar/A333/buttons/hot_air1_pos", "number")
A333_switches_hot_air2_pos			= create_dataref("laminar/A333/buttons/hot_air2_pos", "number")

A333_switch_mem_pack1_on_off		= create_dataref("laminar/A333/switch_memory/pack1_on_off", "number")
A333_switch_mem_pack2_on_off		= create_dataref("laminar/A333/switch_memory/pack2_on_off", "number")
A333_eng1_bleed_memory				= create_dataref("laminar/A333/switch_memory/eng1_bleed_on_off", "number")
A333_eng2_bleed_memory				= create_dataref("laminar/A333/switch_memory/eng2_bleed_on_off", "number")

---- FUEL -------------------------------------------------------------------------------

A333_left_pump1_pos					= create_dataref("laminar/A333/fuel/buttons/left1_pump_pos", "number")
A333_left_pump2_pos					= create_dataref("laminar/A333/fuel/buttons/left2_pump_pos", "number")
A333_left_standby_pump_pos			= create_dataref("laminar/A333/fuel/buttons/left_stby_pump_pos", "number")

A333_right_pump1_pos				= create_dataref("laminar/A333/fuel/buttons/right1_pump_pos", "number")
A333_right_pump2_pos				= create_dataref("laminar/A333/fuel/buttons/right2_pump_pos", "number")
A333_right_standby_pump_pos			= create_dataref("laminar/A333/fuel/buttons/right_stby_pump_pos", "number")

A333_center_left_pump_pos			= create_dataref("laminar/A333/fuel/buttons/center_left_pump_pos", "number")
A333_center_right_pump_pos			= create_dataref("laminar/A333/fuel/buttons/center_right_pump_pos", "number")

A333_fuel_wing_crossfeed_pos		= create_dataref("laminar/A333/fuel/buttons/wing_x_feed_pos", "number")

A333_fuel_center_xfr_pos			= create_dataref("laminar/A333/fuel/buttons/center_xfr_pos", "number")
A333_fuel_trim_xfr_pos				= create_dataref("laminar/A333/fuel/buttons/trim_xfr_pos", "number")
A333_fuel_outer_tank_xfr_pos		= create_dataref("laminar/A333/fuel/buttons/outer_tank_xfr_pos", "number")

A333_trim_tank_feed_mode_pos		= create_dataref("laminar/A333/fuel/switches/trim_tank_feed_pos", "number")

---- HYDRAULICS -------------------------------------------------------------------------

A333_engine1_pump_green_pos			= create_dataref("laminar/A330/buttons/hyd/eng1_pump_green_pos", "number")
A333_engine1_pump_blue_pos			= create_dataref("laminar/A330/buttons/hyd/eng1_pump_blue_pos", "number")
A333_engine2_pump_yellow_pos		= create_dataref("laminar/A330/buttons/hyd/eng2_pump_yellow_pos", "number")
A333_engine2_pump_green_pos			= create_dataref("laminar/A330/buttons/hyd/eng2_pump_green_pos", "number")

A333_elec_pump_green_on_pos			= create_dataref("laminar/A330/buttons/hyd/elec_green_on_pos", "number")
A333_elec_pump_blue_on_pos			= create_dataref("laminar/A330/buttons/hyd/elec_blue_on_pos", "number")
A333_elec_pump_yellow_on_pos		= create_dataref("laminar/A330/buttons/hyd/elec_yellow_on_pos", "number")

A333_elec_pump_green_tog_pos		= create_dataref("laminar/A330/buttons/hyd/elec_green_tog_pos", "number")
A333_elec_pump_blue_tog_pos			= create_dataref("laminar/A330/buttons/hyd/elec_blue_tog_pos", "number")
A333_elec_pump_yellow_tog_pos		= create_dataref("laminar/A330/buttons/hyd/elec_yellow_tog_pos", "number")

A333_ram_air_turbine_pos			= create_dataref("laminar/A330/buttons/hyd/rat_deploy_pos", "number")
-- A320 RAT MAN ON: guarded pushbutton (guard 0 closed / 1 open, guard_pos animates it)
A333DR_rat_guard					= create_dataref("laminar/A333/buttons/hyd/rat_guard", "number")
A333DR_rat_guard_pos				= create_dataref("laminar/A333/buttons/hyd/rat_guard_pos", "number")
A333DR_rat_man_pos					= create_dataref("laminar/A333/buttons/hyd/rat_man_pos", "number")
-- BLUE ELEC PUMP guard (the pushbutton works with it open)
A333DR_blue_pump_guard				= create_dataref("laminar/A333/buttons/hyd/blue_pump_guard", "number")
-- IDG 1 / 2 guards (the disconnect pushbuttons work with them open)
A333DR_idg1_guard					= create_dataref("laminar/A333/buttons/elec/idg1_guard", "number")
A333DR_idg1_guard_pos				= create_dataref("laminar/A333/buttons/elec/idg1_guard_pos", "number")
A333DR_idg2_guard					= create_dataref("laminar/A333/buttons/elec/idg2_guard", "number")
A333DR_idg2_guard_pos				= create_dataref("laminar/A333/buttons/elec/idg2_guard_pos", "number")
simDR_idg_N2						= find_dataref("sim/cockpit2/engine/indicators/N2_percent")
-- EMER ELEC PWR panel: GEN 1 LINE (1 normal, 0 OFF), EMER GEN TEST and RAT & EMER GEN MAN ON (guarded)
function A333_gen1_line_written() end		-- writable: ready-to-fly / cold and dark
A333DR_gen1_line					= create_dataref("laminar/A333/buttons/elec/gen1_line", "number", A333_gen1_line_written)
A333DR_gen1_line_pos				= create_dataref("laminar/A333/buttons/elec/gen1_line_pos", "number")
A333DR_emer_gen_test_guard			= create_dataref("laminar/A333/buttons/elec/emer_gen_test_guard", "number")
A333DR_emer_gen_test_guard_pos		= create_dataref("laminar/A333/buttons/elec/emer_gen_test_guard_pos", "number")
A333DR_emer_gen_test_pos			= create_dataref("laminar/A333/buttons/elec/emer_gen_test_pos", "number")
A333DR_emer_man_on_guard			= create_dataref("laminar/A333/buttons/elec/emer_man_on_guard", "number")
A333DR_emer_man_on_guard_pos		= create_dataref("laminar/A333/buttons/elec/emer_man_on_guard_pos", "number")
A333DR_emer_man_on_pos				= create_dataref("laminar/A333/buttons/elec/emer_man_on_pos", "number")
A333_gen_pb_target = {true, true}
A333_emer_test_paged = false
function A333_blue_pump_guard_pos_written() end		-- writable: the autostart opens the guard
A333DR_blue_pump_guard_pos			= create_dataref("laminar/A333/buttons/hyd/blue_pump_guard_pos", "number", A333_blue_pump_guard_pos_written)
simDR_hyd_ias						= find_dataref("sim/flightmodel/position/indicated_airspeed")
simDR_rat_switch					= find_dataref("sim/cockpit2/switches/ram_air_turbine_on")
simDR_rat_fail_on					= find_dataref("sim/operation/failures/ram_air_turbine_on")
-- the RAT deploys only when commanded here (RAT MAN ON, AC BUS 1+2 lost); X-Plane's own
-- deployment on a hydraulic loss (e.g. the blue pump off on the ground) is undone
A333_rat_commanded = false
simDR_hyd_on_ground					= find_dataref("sim/flightmodel/failures/onground_any")

---- GPWS -------------------------------------------------------------------------------

A333_gpws_terr_tog_pos				= create_dataref("laminar/A333/buttons/gpws/terrain_toggle_pos", "number")
A333_gpws_sys_tog_pos				= create_dataref("laminar/A333/buttons/gpws/system_toggle_pos", "number")
A333_gpws_GS_tog_pos				= create_dataref("laminar/A333/buttons/gpws/glideslope_toggle_pos", "number")
A333_gpws_flap_tog_pos				= create_dataref("laminar/A333/buttons/gpws/flap_toggle_pos", "number")

A333_gpws_terr_status				= create_dataref("laminar/A333/buttons/gpws/terrain_status", "number")
A333_gpws_sys_status				= create_dataref("laminar/A333/buttons/gpws/system_status", "number")
A333_gpws_GS_status					= create_dataref("laminar/A333/buttons/gpws/glideslope_status", "number")
A333_gpws_flap_status				= create_dataref("laminar/A333/buttons/gpws/flap_status", "number")
A333_gpws_ldg3_tog_pos				= create_dataref("laminar/A333/buttons/gpws/ldg_flap3_pos", "number")
A333_gpws_ldg3_status				= create_dataref("laminar/A333/buttons/gpws/ldg_flap3_status", "number")	-- 1 ON: CONF 3 is the landing configuration

---- CALL BUTTONS -----------------------------------------------------------------------

A333_call_mech_pos					= create_dataref("laminar/A333/buttons/call/mech_pos", "number")
A333_call_flt_rest_pos				= create_dataref("laminar/A333/buttons/call/flt_rest_pos", "number")
A333_call_cab_rest_pos				= create_dataref("laminar/A333/buttons/call/cab_rest_pos", "number")
A333_call_all_pos					= create_dataref("laminar/A333/buttons/call/all_pos", "number")
A333_call_purs_pos					= create_dataref("laminar/A333/buttons/call/purs_pos", "number")
A333_call_fwd_pos					= create_dataref("laminar/A333/buttons/call/fwd_pos", "number")
A333_call_mid_pos					= create_dataref("laminar/A333/buttons/call/mid_pos", "number")
A333_call_exit_pos					= create_dataref("laminar/A333/buttons/call/exit_pos", "number")
A333_call_aft_pos					= create_dataref("laminar/A333/buttons/call/aft_pos", "number")
A333_call_emergency_tog_pos			= create_dataref("laminar/A333/buttons/call/emergency_pos", "number")
-- EMER CALL guard (the pushbutton works with it open)
A333DR_call_emer_guard				= create_dataref("laminar/A333/buttons/call/emer_guard", "number")
A333DR_call_emer_guard_pos			= create_dataref("laminar/A333/buttons/call/emer_guard_pos", "number")
A333_call_emer_press_ok = false

---- MISC -------------------------------------------------------------------------------

A333_rain_repellent_capt_pos		= create_dataref("laminar/A333/buttons/misc/rain_repellent_capt_pos", "number")
A333_rain_repellent_fo_pos			= create_dataref("laminar/A333/buttons/misc/rain_repellent_fo_pos", "number")
-- RAIN RPLNT: one push sprays repellent on that windshield, which then works for a while
-- (X-Plane rain_repellent_switch); inhibited on the ground with the engines stopped
simDR_rain_repellent				= find_dataref("sim/cockpit2/switches/rain_repellent_switch")
A333_RAIN_RPLNT_TIME = 120
A333_rain_rplnt_left = {0, 0}

A333_foot_warmer_capt_pos			= create_dataref("laminar/A333/switches/misc/capt_foot_warmer_pos", "number")
A333_foot_warmer_fo_pos				= create_dataref("laminar/A333/switches/misc/fo_foot_warmer_pos", "number")

A333_crew_oxy_pos					= create_dataref("laminar/A333/buttons/oxy/crew_valve_pos", "number")
A333_pax_oxy_pos					= create_dataref("laminar/A333/buttons/oxy/pax_masks_pos", "number")
A333_pax_oxy_reset_pos				= create_dataref("laminar/A333/buttons/oxy/pax_oxy_maint_reset_pos", "number")

A333_flight_recorder_ground_pos		= create_dataref("laminar/A333/buttons/rcdr/ground_control_pos", "number")
A333_flight_recorder_mode_on		= create_dataref("laminar/A333/buttons/rcdr/active_mode", "number") -- 0 - off, 1 - on, 2 - auto
A333_cvr_erase_pos					= create_dataref("laminar/A333/buttons/cvr_erase_pos", "number")
A333_cvr_test_pos					= create_dataref("laminar/A333/buttons/cvr_test_pos", "number")
-- RCDR: recorders (CVR, DFDR) energized; CVR erased; CVR test tone (no tone in the sound banks)
A333DR_rcdr_energized				= create_dataref("laminar/A333/rcdr/energized", "number")
A333DR_rcdr_cvr_erased				= create_dataref("laminar/A333/rcdr/cvr_erased", "number")
A333DR_rcdr_cvr_test_tone			= create_dataref("laminar/A333/rcdr/cvr_test_tone", "number")
simDR_rcdr_bus_volts				= find_dataref("sim/cockpit2/electrical/bus_volts")
A333_rcdr = {gnd_ctl = false, power_time = 0, shutdown_time = 1e9, erase_held = 0, test_held = false}

A333_pax_sys_pos					= create_dataref("laminar/A333/buttons/pax_sys_pos", "number")
A333_pax_satcom_pos					= create_dataref("laminar/A333/buttons/pax_satcom_pos", "number")
A333_pax_IFEC_pos					= create_dataref("laminar/A333/buttons/pax_IFEC_pos", "number")

A333_cargo_cond_fwd_isol_valve_pos	= create_dataref("laminar/A333/buttons/cargo_cond/fwd_isol_valve_pos", "number")
A333_cargo_cond_bulk_isol_valve_pos	= create_dataref("laminar/A333/buttons/cargo_cond/bulk_isol_valve_pos", "number")
A333_cargo_cond_hot_air_pos			= create_dataref("laminar/A333/buttons/cargo_cond/hot_air_pos", "number")
A333_cargo_cond_cooling_knob_pos	= create_dataref("laminar/A333/buttons/cargo_cond/cooling_knob_pos", "number")

A333_cabin_fan_pos					= create_dataref("laminar/A333/buttons/cabin_fan_pos", "number")

A333_ditching_pos					= create_dataref("laminar/A333/buttons/ditching_pos", "number")
A333_ditching_status				= create_dataref("laminar/A333/ditching_status", "number")
A333DR_ditching_guard				= create_dataref("laminar/A333/buttons/ditching_guard", "number")
-- aft overhead: PA IN USE (PA transmission key selected on an ACP) and COCKPIT DOOR VIDEO (OFF de-energises
-- the cockpit door surveillance system; white OFF light)
A320_door_video_off				= create_dataref("laminar/A333/buttons/door_video_off", "number")
-- pedestal VIDEO pushbutton: the door cameras on the lower ECAM (laminar/A333/cockpit_door/video_sd:
-- 0 off, 1 picture, 2 NO VIDEO with the CDSS off or unpowered)
A320_door_video_pb_pos			= create_dataref("laminar/A333/buttons/cockpit_door_video_pos", "number")
A320_door_video_sd				= create_dataref("laminar/A333/cockpit_door/video_sd", "number")
A320_door_video_sel = false
A320_door_video_on				= create_dataref("laminar/A333/cockpit_door/video_on", "number")
A320_annun_door_video_off		= create_dataref("laminar/A333/annun/door_video_off", "number")
A320_annun_pa_in_use				= create_dataref("laminar/A333/annun/pa_in_use", "number")
A320DR_pa_capt					= find_dataref("laminar/A333/audio/capt/mic_status10")
A320DR_pa_fo					= find_dataref("laminar/A333/audio/fo/mic_status10")
A320DR_pa_obs					= find_dataref("laminar/A333/audio/obs/mic_status10")
A320DR_cdss_dc					= find_dataref("laminar/A333/ecam/elec320/dc1")
A320DR_aft_ovhd_brt				= find_dataref("sim/cockpit2/electrical/instrument_brightness_ratio_manual[15]")
A320DR_aft_ovhd_ann_lt			= find_dataref("laminar/a333/switches/ann_light_pos")
A333DR_ditching_guard_pos			= create_dataref("laminar/A333/buttons/ditching_guard_pos", "number")
A333_ventilation_extract_ovrd_pos	= create_dataref("laminar/A333/buttons/ventilation_extract_ovrd_pos", "number")
A333_ventilation_extract_status		= create_dataref("laminar/A333/status/ventilation_extract", "number")
-- BLOWER: like EXTRACT, 1 AUTO, 0 OVRD (OVRD light)
A333_ventilation_blower_ovrd_pos	= create_dataref("laminar/A333/buttons/ventilation_blower_ovrd_pos", "number")

A333_door_locked_status				= create_dataref("laminar/A333/status/cockpit_door_locked", "number")
A333_manipulator_show_hide_sts		= create_dataref("laminar/A333/status/cockpit_door_manip_hide", "number")
A333_keypad_number					= create_dataref("laminar/A333/status/cockpit_door_keypad_value", "number")
A320_cdls_open						= create_dataref("laminar/A333/cockpit_door/open", "number")
A320_cdls_fault					= create_dataref("laminar/A333/cockpit_door/fault", "number")
A320_cdls_chime					= create_dataref("laminar/A333/cockpit_door/chime", "number")		-- 1 for one frame per chime

---- EVAC -------------------------------------------------------------------------------

A333_evac_command_pos				= create_dataref("laminar/A333/buttons/evac_command_pos", "number")
A333_evac_horn_off_pos				= create_dataref("laminar/A333/buttons/evac_horn_off_pos", "number")
A333_evac_capt_purs_pos				= create_dataref("laminar/A333/switches/evac_capt_purs_pos", "number")
A333_evac_capt_purs_anim			= create_dataref("laminar/A333/switches/evac_capt_purs_anim", "number")
-- COMMAND guard (the pushbutton works with it open)
A333DR_evac_guard					= create_dataref("laminar/A333/buttons/evac_guard", "number")
A333DR_evac_guard_pos				= create_dataref("laminar/A333/buttons/evac_guard_pos", "number")
A333_evac_press_ok = false

A333_evac_horn_on					= create_dataref("laminar/A333/sounds/evac_horn_on", "number")

---- GEAR -------------------------------------------------------------------------------

A333_gear_gravity_extension_pos		= create_dataref("laminar/A333/switches/gear/grav_extension_pos", "number")
-- A320 GRAVITY GEAR EXTN hand crank: handle folded up 0..1, turns 0..3, extended, a click every quarter turn
A320_grav_handle_up					= create_dataref("laminar/A333/gear/grav_handle_up", "number")
function A320_grav_crank_turns_DRhandler() end
A320_grav_crank_turns				= create_dataref("laminar/A333/gear/grav_crank_turns", "number", A320_grav_crank_turns_DRhandler)
A320_grav_extended					= create_dataref("laminar/A333/gear/grav_extended", "number")
A320_grav_click						= create_dataref("laminar/A333/gear/grav_crank_click", "number")

A333_auto_brake_low_pos				= create_dataref("laminar/A333/buttons/gear/auto_brake_low_pos", "number")
A333_auto_brake_med_pos				= create_dataref("laminar/A333/buttons/gear/auto_brake_med_pos", "number")
A333_auto_brake_max_pos				= create_dataref("laminar/A333/buttons/gear/auto_brake_max_pos", "number")

A333_brake_fan_pos					= create_dataref("laminar/A333/buttons/gear/brake_fans_pos", "number")

---- ADIRS ------------------------------------------------------------------------------

A333_adirs_ir1_pos					= create_dataref("laminar/A333/buttons/adirs/ir1_pos", "number")
A333_adirs_ir3_pos					= create_dataref("laminar/A333/buttons/adirs/ir3_pos", "number")
A333_adirs_ir2_pos					= create_dataref("laminar/A333/buttons/adirs/ir2_pos", "number")

A333_adirs_adr1_pos					= create_dataref("laminar/A333/buttons/adirs/adr1_pos", "number")
A333_adirs_adr3_pos					= create_dataref("laminar/A333/buttons/adirs/adr3_pos", "number")
A333_adirs_adr2_pos					= create_dataref("laminar/A333/buttons/adirs/adr2_pos", "number")

A333_adirs_ir1_knob					= create_dataref("laminar/A333/buttons/adirs/ir1_knob_pos", "number")
A333_adirs_ir3_knob					= create_dataref("laminar/A333/buttons/adirs/ir3_knob_pos", "number")
A333_adirs_ir2_knob					= create_dataref("laminar/A333/buttons/adirs/ir2_knob_pos", "number")

A333_adirs_ir1_mode					= create_dataref("laminar/A333/adirs/ir1_status", "number")
A333_adirs_adr1_mode				= create_dataref("laminar/A333/adirs/adr1_status", "number")

A333_adirs_ir3_mode					= create_dataref("laminar/A333/adirs/ir3_status", "number")
A333_adirs_adr3_mode				= create_dataref("laminar/A333/adirs/adr3_status", "number")

A333_adirs_ir2_mode					= create_dataref("laminar/A333/adirs/ir2_status", "number")
A333_adirs_adr2_mode				= create_dataref("laminar/A333/adirs/adr2_status", "number")

A333_ir1_trigger					= create_dataref("laminar/A333/adirs/ir1_trigger", "number")
A333_ir2_trigger					= create_dataref("laminar/A333/adirs/ir2_trigger", "number")

---- FLIGHT CONTROL COMPUTERS -----------------------------------------------------------

A333_turb_damp_pos					= create_dataref("laminar/A333/buttons/fcc_turb_damp_pos", "number")
A333_prim1_pos						= create_dataref("laminar/A333/buttons/fcc_prim1_pos", "number")
A333_prim2_pos						= create_dataref("laminar/A333/buttons/fcc_prim2_pos", "number")
A333_prim3_pos						= create_dataref("laminar/A333/buttons/fcc_prim3_pos", "number")
A333_sec1_pos						= create_dataref("laminar/A333/buttons/fcc_sec1_pos", "number")
A333_sec2_pos						= create_dataref("laminar/A333/buttons/fcc_sec2_pos", "number")
A333_sec3_pos						= create_dataref("laminar/A333/buttons/fcc_sec3_pos", "number")	-- A320 SEC 3 (the A330 has two SECs)
A333_elac1_pos						= create_dataref("laminar/A333/buttons/fcc_elac1_pos", "number")	-- A320 ELAC 1 (PRIM 2 is ELAC 2, PRIM 1/3 are FAC 1/2)

---- ECAM BUTTONS -----------------------------------------------------------------------

A333_ecam_button_eng_pos			= create_dataref("laminar/A333/buttons/ecam/eng_pos", "number")
A333_ecam_button_bleed_pos			= create_dataref("laminar/A333/buttons/ecam/bleed_pos", "number")
A333_ecam_button_press_pos			= create_dataref("laminar/A333/buttons/ecam/press_pos", "number")
A333_ecam_button_el_ac_pos			= create_dataref("laminar/A333/buttons/ecam/el_ac_pos", "number")
A333_ecam_button_el_dc_pos			= create_dataref("laminar/A333/buttons/ecam/el_dc_pos", "number")
A333_ecam_button_hyd_pos			= create_dataref("laminar/A333/buttons/ecam/hyd_pos", "number")
A333_ecam_button_cbs_pos			= create_dataref("laminar/A333/buttons/ecam/cbs_pos", "number")
A333_ecam_button_apu_pos			= create_dataref("laminar/A333/buttons/ecam/apu_pos", "number")
A333_ecam_button_cond_pos			= create_dataref("laminar/A333/buttons/ecam/cond_pos", "number")
A333_ecam_button_door_pos			= create_dataref("laminar/A333/buttons/ecam/door_pos", "number")
A333_ecam_button_wheel_pos			= create_dataref("laminar/A333/buttons/ecam/wheel_pos", "number")
A333_ecam_button_f_ctl_pos			= create_dataref("laminar/A333/buttons/ecam/f_ctl_pos", "number")
A333_ecam_button_fuel_pos			= create_dataref("laminar/A333/buttons/ecam/fuel_pos", "number")
A333_ecam_button_all_pos			= create_dataref("laminar/A333/buttons/ecam/all_pos", "number")

A333_ecam_button_to_config_pos		= create_dataref("laminar/A333/buttons/ecam/to_config_pos", "number")
A333_ecam_button_clr_capt_pos		= create_dataref("laminar/A333/buttons/ecam/clr_capt_pos", "number")
A333_ecam_button_clr_fo_pos			= create_dataref("laminar/A333/buttons/ecam/clr_fo_pos", "number")
A333_ecam_button_sts_pos			= create_dataref("laminar/A333/buttons/ecam/sts_pos", "number")
A333_ecam_button_rcl_pos			= create_dataref("laminar/A333/buttons/ecam/rcl_pos", "number")
A333_ecam_button_emer_cancel_pos	= create_dataref("laminar/A333/buttons/ecam/emer_cancel_pos", "number")

A333DR_ecp_pushbutton_process_step = create_dataref("laminar/A333/ecp/pb_process_step", "array[21]")
A333DR_ecp_sys_page_pushbutton_annun = find_dataref("laminar/A333/ecp/annun/sys_page_pushbutton")

A333_switches_park_brake_pos		= create_dataref("laminar/A333/switches/park_brake_pos", "number")
A333_switches_park_brake_lift		= create_dataref("laminar/A333/switches/park_brake_lift", "number")

A333_switches_park_brake_pos_tar	= create_dataref("laminar/A333/switches/park_brake_pos_target", "number")

---- BAROMETER --------------------------------------------------------------------------

A333_capt_baro_knob_pos				= create_dataref("laminar/A333/barometer/capt_knob_pos", "number")
A333_fo_baro_knob_pos				= create_dataref("laminar/A333/barometer/fo_knob_pos", "number")
A333_capt_baro_inHg_hPa_pos			= create_dataref("laminar/A333/barometer/capt_inHg_hPa_pos", "number")
A333_fo_baro_inHg_hPa_pos			= create_dataref("laminar/A333/barometer/fo_inHg_hPa_pos", "number")
A333_capt_pull_std_pos				= create_dataref("laminar/A333/barometer/capt_pull_std_pos", "number")
A333_fo_pull_std_pos				= create_dataref("laminar/A333/barometer/fo_pull_std_pos", "number")
A333_capt_baro_mode					= create_dataref("laminar/A333/barometer/capt_mode", "number")
A333_fo_baro_mode					= create_dataref("laminar/A333/barometer/fo_mode", "number")


---- AI ---------------------------------------------------------------------------------

A333DR_init_switches_CD           	= create_dataref("laminar/A333/init_CD/switches", "number")

A333_test							= create_dataref("laminar/A333/test/sentinel", "number")

--*************************************************************************************--
--** 				       READ-WRITE CUSTOM DATAREF HANDLERS     	        	     **--
--*************************************************************************************--

function A333_captain_visor_pos_DRhandler() end
function A333_center_visor_pos_DRhandler() end
function A333_fo_visor_pos_DRhandler() end

function A333_cockpit_temp_knob_pos_DRhandler() end
function A333_cabin_temp_knob_pos_DRhandler() end
function A333_fwd_cargo_temp_knob_pos_DRhandler() end
function A333_bulk_cargo_temp_knob_pos_DRhandler() end

function A333_switches_engine1_start_pos_DRhandler()
	engine1_starter_lift_flag = 1
end
function A333_switches_engine2_start_pos_DRhandler()
	engine2_starter_lift_flag = 1
end
function A333_switches_engine1_start_lift_DRhandler() end
function A333_switches_engine2_start_lift_DRhandler() end

function A333_handles_flap_lift_pos_DRhandler() end


--*************************************************************************************--
--** 				       CREATE READ-WRITE CUSTOM DATAREFS                         **--
--*************************************************************************************--

A333_captain_visor_position		= create_dataref("laminar/a333/misc/capt_visor", "number", A333_captain_visor_pos_DRhandler)
A333_center_visor_position		= create_dataref("laminar/a333/misc/center_visor", "number", A333_center_visor_pos_DRhandler)
A333_fo_visor_position			= create_dataref("laminar/a333/misc/fo_visor", "number", A333_fo_visor_pos_DRhandler)

A333_cockpit_temp_knob_pos		= create_dataref("laminar/A333/knob/cockpit_temp", "number", A333_cockpit_temp_knob_pos_DRhandler)
A333_cabin_temp_knob_pos		= create_dataref("laminar/A333/knob/cabin_temp", "number", A333_cabin_temp_knob_pos_DRhandler)
-- A320: CKPT, FWD CABIN (the A330 cabin knob) and AFT CABIN selectors, -1 COLD (18 C) .. 1 HOT (30 C)
function A333_aft_cabin_temp_knob_pos_DRhandler() end
A333_aft_cabin_temp_knob_pos	= create_dataref("laminar/A333/knob/aft_cabin_temp", "number", A333_aft_cabin_temp_knob_pos_DRhandler)
-- RAM AIR guard (the pushbutton works with it open)
A333DR_ram_air_guard			= create_dataref("laminar/A333/buttons/ram_air_guard", "number")
A333DR_ram_air_guard_pos		= create_dataref("laminar/A333/buttons/ram_air_guard_pos", "number")
A333_ram_air_press_ok = false
A333_fwd_cargo_temp_knob_pos	= create_dataref("laminar/A333/knob/fwd_cargo_temp", "number", A333_fwd_cargo_temp_knob_pos_DRhandler)
A333_bulk_cargo_temp_knob_pos	= create_dataref("laminar/A333/knob/aft_cargo_temp", "number", A333_bulk_cargo_temp_knob_pos_DRhandler)

---- ENGINE START -----------------------------------------------------------------------

A333_switches_engine1_start_pos		= create_dataref("laminar/A333/switches/engine1_start_pos", "number", A333_switches_engine1_start_pos_DRhandler)
A333_switches_engine2_start_pos		= create_dataref("laminar/A333/switches/engine2_start_pos", "number", A333_switches_engine2_start_pos_DRhandler)
A333_switches_engine1_start_lift	= create_dataref("laminar/A333/switches/engine1_start_lift", "number", A333_switches_engine1_start_lift_DRhandler)
A333_switches_engine2_start_lift	= create_dataref("laminar/A333/switches/engine2_start_lift", "number", A333_switches_engine2_start_lift_DRhandler)
-- ENG MASTER levers (pedestal): pulled out, moved and let back into the detent; engineN_master_anim
-- 0 OFF / 1 ON, engineN_master_lift in m. The switching (engineN_start_pos) when the lever is in the detent.
A320_eng1_master_anim				= create_dataref("laminar/A333/switches/engine1_master_anim", "number")
A320_eng2_master_anim				= create_dataref("laminar/A333/switches/engine2_master_anim", "number")
A320_eng1_master_lift				= create_dataref("laminar/A333/switches/engine1_master_lift", "number")
A320_eng2_master_lift				= create_dataref("laminar/A333/switches/engine2_master_lift", "number")
simDR_eng_master_sw					= find_dataref("sim/cockpit2/engine/actuators/eng_master")

--- FLAP / SPEEDBRAKE -------------------------------------------------------------------

A333_handles_flap_lift				= create_dataref("laminar/A333/controls/flap_lift_pos", "number", A333_handles_flap_lift_pos_DRhandler)

--*************************************************************************************--
--** 				              FIND CUSTOM COMMANDS                   	    	 **--
--*************************************************************************************--



--*************************************************************************************--
--** 				             X-PLANE COMMAND HANDLERS               	    	 **--
--*************************************************************************************--

function A333_EFIS_capt_WPT_beforeCMDhandler(phase, duration) end
function A333_EFIS_capt_WPT_afterCMDhandler(phase, duration)
	if phase == 0 then
		A333_EFIS_WPT_capt = 1
		simDR_EFIS_cstr_on_capt = 0
		simDR_EFIS_airport_on_capt = 0
		simDR_EFIS_vor_on_capt = 0
		simDR_EFIS_ndb_on_capt = 0
	elseif phase == 2 then
		A333_EFIS_WPT_capt = 0
	end
end

function A333_EFIS_fo_WPT_beforeCMDhandler(phase, duration) end
function A333_EFIS_fo_WPT_afterCMDhandler(phase, duration)
	if phase == 0 then
		A333_EFIS_WPT_fo = 1
		simDR_EFIS_cstr_on_fo = 0
		simDR_EFIS_airport_on_fo = 0
		simDR_EFIS_vor_on_fo = 0
		simDR_EFIS_ndb_on_fo = 0
	elseif phase == 2 then
		A333_EFIS_WPT_fo = 0
	end
end

function A333_EFIS_capt_VOR_beforeCMDhandler(phase, duration) end
function A333_EFIS_capt_VOR_afterCMDhandler(phase, duration)
	if phase == 0 then
		A333_EFIS_VOR_capt = 1
		simDR_EFIS_cstr_on_capt = 0
		simDR_EFIS_airport_on_capt = 0
		simDR_EFIS_fix_on_capt = 0
		simDR_EFIS_ndb_on_capt = 0
	elseif phase == 2 then
		A333_EFIS_VOR_capt = 0
	end
end

function A333_EFIS_fo_VOR_beforeCMDhandler(phase, duration) end
function A333_EFIS_fo_VOR_afterCMDhandler(phase, duration)
	if phase == 0 then
		A333_EFIS_VOR_fo = 1
		simDR_EFIS_cstr_on_fo = 0
		simDR_EFIS_airport_on_fo = 0
		simDR_EFIS_fix_on_fo = 0
		simDR_EFIS_ndb_on_fo = 0
	elseif phase == 2 then
		A333_EFIS_VOR_fo = 0
	end
end

function A333_EFIS_capt_NDB_beforeCMDhandler(phase, duration) end
function A333_EFIS_capt_NDB_afterCMDhandler(phase, duration)
	if phase == 0 then
		A333_EFIS_NDB_capt = 1
		simDR_EFIS_cstr_on_capt = 0
		simDR_EFIS_airport_on_capt = 0
		simDR_EFIS_vor_on_capt = 0
		simDR_EFIS_fix_on_capt = 0
	elseif phase == 2 then
		A333_EFIS_NDB_capt = 0
	end
end

function A333_EFIS_fo_NDB_beforeCMDhandler(phase, duration) end
function A333_EFIS_fo_NDB_afterCMDhandler(phase, duration)
	if phase == 0 then
		A333_EFIS_NDB_fo = 1
		simDR_EFIS_cstr_on_fo = 0
		simDR_EFIS_airport_on_fo = 0
		simDR_EFIS_vor_on_fo = 0
		simDR_EFIS_fix_on_fo = 0
	elseif phase == 2 then
		A333_EFIS_NDB_fo = 0
	end
end

function A333_EFIS_capt_ARPT_beforeCMDhandler(phase, duration) end
function A333_EFIS_capt_ARPT_afterCMDhandler(phase, duration)
	if phase == 0 then
		A333_EFIS_ARPT_capt = 1
		simDR_EFIS_cstr_on_capt = 0
		simDR_EFIS_fix_on_capt = 0
		simDR_EFIS_vor_on_capt = 0
		simDR_EFIS_ndb_on_capt = 0
	elseif phase == 2 then
		A333_EFIS_ARPT_capt = 0
	end
end

function A333_EFIS_fo_ARPT_beforeCMDhandler(phase, duration) end
function A333_EFIS_fo_ARPT_afterCMDhandler(phase, duration)
	if phase == 0 then
		A333_EFIS_ARPT_fo = 1
		simDR_EFIS_cstr_on_fo = 0
		simDR_EFIS_fix_on_fo = 0
		simDR_EFIS_vor_on_fo = 0
		simDR_EFIS_ndb_on_fo = 0
	elseif phase == 2 then
		A333_EFIS_ARPT_fo = 0
	end
end


function A333_EFIS_capt_TERR_CMDhandler(phase, duration)
	if phase == 0 then
		if A333_terr_on_nd_capt == 0 then
			A333_terr_on_nd_capt = 1.2
			terr_on_capt_pos = 1
		elseif A333_terr_on_nd_capt == 1 then
			A333_terr_on_nd_capt = 1.2
			terr_on_capt_pos = 0
		end
	elseif phase == 2 then
		if terr_on_capt_pos == 1 then
			A333_terr_on_nd_capt = 1
		elseif terr_on_capt_pos == 0 then
			A333_terr_on_nd_capt = 0
		end
	end
end

function A333_EFIS_fo_TERR_CMDhandler(phase, duration)
	if phase == 0 then
		if A333_terr_on_nd_fo == 0 then
			A333_terr_on_nd_fo = 1.2
			terr_on_fo_pos = 1
		elseif A333_terr_on_nd_fo == 1 then
			A333_terr_on_nd_fo = 1.2
			terr_on_fo_pos = 0
		end
	elseif phase == 2 then
		if terr_on_fo_pos == 1 then
			A333_terr_on_nd_fo = 1
		elseif terr_on_fo_pos == 0 then
			A333_terr_on_nd_fo = 0
		end
	end
end

-- A320 APU MASTER SW (alternate action) and START (momentary, latches the start request);
-- the APU itself is A333.apu. X-Plane's APU on / off / start commands work the pushbuttons.
function A333_apu_on_CMDhandler(phase, duration)
	if phase == 0 then A333_buttons_APU_master = 1 end
end

function A333_apu_off_CMDhandler(phase, duration)
	if phase == 0 then A333_buttons_APU_master = 0 end
end

function A333_apu_start_CMDhandler(phase, duration)
	if phase == 0 then
		A333_buttons_APU_start = 1
		A333_apu_start_request = 1
	elseif phase == 2 then
		A333_buttons_APU_start = 0
	end
end

-- A320 ANTI ICE ENG 1 / ENG 2 / WING: alternate action pushbuttons; the selection is
-- laminar/A333/anti_ice/*_sel, the valves are A333.antiice. X-Plane's electric (inlet / wing heat)
-- and bleed (EAI / TAI) toggles all work the pushbuttons.
function A333_inlet_heat_tog1_beforeCMDhandler(phase, duration) end
function A333_inlet_heat_tog1_afterCMDhandler(phase, duration)
	if phase == 0 then
		A333_ai_eng1_sel = 1 - A333_ai_eng1_sel
		A333_engine_anti_ice1 = 1.2
	elseif phase == 2 then
		A333_engine_anti_ice1 = A333_ai_eng1_sel
	end
end
function A333_inlet_heat_tog2_beforeCMDhandler(phase, duration) end
function A333_inlet_heat_tog2_afterCMDhandler(phase, duration)
	if phase == 0 then
		A333_ai_eng2_sel = 1 - A333_ai_eng2_sel
		A333_engine_anti_ice2 = 1.2
	elseif phase == 2 then
		A333_engine_anti_ice2 = A333_ai_eng2_sel
	end
end
function A333_wing_heat_tog_beforeCMDhandler(phase, duration) end
function A333_wing_heat_tog_afterCMDhandler(phase, duration)
	if phase == 0 then
		A333_ai_wing_sel = 1 - A333_ai_wing_sel
		A333_wing_anti_ice = 1.2
	elseif phase == 2 then
		A333_wing_anti_ice = A333_ai_wing_sel
	end
end

-- ENGINE START CUTOFF

function A333_engine1_start_wrap_beforeCMDhandler(phase, duration) end
function A333_engine2_start_wrap_beforeCMDhandler(phase, duration) end
function A333_engine1_cutoff_wrap_beforeCMDhandler(phase, duration) end
function A333_engine2_cutoff_wrap_beforeCMDhandler(phase, duration) end

function A333_engine1_start_wrap_afterCMDhandler(phase, duration)
	if phase == 0 then
		A333_switches_engine1_start_pos = 1
		A333_switches_engine1_start_lift = 0
	elseif phase == 2 then
	end
end

function A333_engine2_start_wrap_afterCMDhandler(phase, duration)
	if phase == 0 then
		A333_switches_engine2_start_pos = 1
		A333_switches_engine2_start_lift = 0
	elseif phase == 2 then
	end
end

function A333_engine1_cutoff_wrap_afterCMDhandler(phase, duration)
	if phase == 0 then
		A333_switches_engine1_start_pos = 0
		A333_switches_engine1_start_lift = 0
	elseif phase == 2 then
	end
end

function A333_engine2_cutoff_wrap_afterCMDhandler(phase, duration)
	if phase == 0 then
		A333_switches_engine2_start_pos = 0
		A333_switches_engine2_start_lift = 0
	elseif phase == 2 then
	end
end

-- ENG MASTER levers

function A320_eng_master1_on_CMDhandler(phase, duration) if phase == 0 then A320_eng_master.tar[1] = 1 end end
function A320_eng_master1_off_CMDhandler(phase, duration) if phase == 0 then A320_eng_master.tar[1] = 0 end end
function A320_eng_master2_on_CMDhandler(phase, duration) if phase == 0 then A320_eng_master.tar[2] = 1 end end
function A320_eng_master2_off_CMDhandler(phase, duration) if phase == 0 then A320_eng_master.tar[2] = 0 end end
-- one key for each master: ON when off, OFF when on (the lever moves as with the mouse)
function A320_eng_master1_toggle_CMDhandler(phase, duration) if phase == 0 then A320_eng_master.tar[1] = (A320_eng_master.tar[1] == 1) and 0 or 1 end end
function A320_eng_master2_toggle_CMDhandler(phase, duration) if phase == 0 then A320_eng_master.tar[2] = (A320_eng_master.tar[2] == 1) and 0 or 1 end end

-- PARKING BRAKE

function A333_parking_brake_beforeCMDhandler(phase, duration) end
function A333_parking_brake_afterCMDhandler(phase, duration)
	-- the handle is pulled up, turned and let down in A333_knobs_switches
	if phase == 0 then
		A333_switches_park_brake_pos_tar = 1 - A333_switches_park_brake_pos_tar
	end
end

function A333_brakes_beforeCMDhandler(phase, duration) end
-- A330 logic released the parking brake on the regular brakes toggle; the A320
-- parking brake is released only with its handle.
function A333_brakes_afterCMDhandler(phase, duration) end

-- RUDDER TRIM

function sim_rudder_trim_left_beforeCMDhandler(phase, duration) end
function sim_rudder_trim_left_afterCMDhandler(phase, duration)
    if phase == 0 then
        A333_rudder_trim_sel_dial_position_target = -1
    elseif phase == 2 then
        A333_rudder_trim_sel_dial_position_target = 0
    end
end

function sim_rudder_trim_right_beforeCMDhandler(phase, duration) end
function sim_rudder_trim_right_afterCMDhandler(phase, duration)
    if phase == 0 then
        A333_rudder_trim_sel_dial_position_target = 1
    elseif phase == 2 then
        A333_rudder_trim_sel_dial_position_target = 0
    end
end

function sim_rudder_trim_reset_beforeCMDhandler(phase, duration) end
-- RUD TRIM RESET (and X-Plane's rudder trim center command): the trim runs back to zero at
-- the normal trim rate, as on the aircraft, instead of jumping (A333_rudder_trim_knob_input)
A333_rudder_trim_resetting = 0

function sim_rudder_trim_reset_afterCMDhandler(phase, duration)
	if phase == 0 then
		A333DR_rudder_trim_reset_pos = 1
		A333_rudder_trim_resetting = 1
	elseif phase == 2 then
		A333DR_rudder_trim_reset_pos = 0
	end
end

-- BATTERIES

function sim_battery1_toggle_beforeCMDhandler(phase, duration) end
function sim_battery1_toggle_afterCMDhandler(phase, duration)
	if phase == 0 then
		if A333_buttons_battery1_pos == 0 then
			A333_buttons_battery1_pos = 1.2
			simDR_battery1 = 1
		elseif A333_buttons_battery1_pos == 1 then
			A333_buttons_battery1_pos = 1.2
			simDR_battery1 = 0
		end
	elseif phase == 2 then
		if simDR_battery1 == 1 then
			A333_buttons_battery1_pos = 1
		elseif simDR_battery1 == 0 then
			A333_buttons_battery1_pos = 0
		end
	end
end

function sim_battery2_toggle_beforeCMDhandler(phase, duration) end
function sim_battery2_toggle_afterCMDhandler(phase, duration)
	if phase == 0 then
		if A333_buttons_battery2_pos == 0 then
			A333_buttons_battery2_pos = 1.2
			simDR_battery2 = 1
		elseif A333_buttons_battery2_pos == 1 then
			A333_buttons_battery2_pos = 1.2
			simDR_battery2 = 0
		end
	elseif phase == 2 then
		if simDR_battery2 == 1 then
			A333_buttons_battery2_pos = 1
		elseif simDR_battery2 == 0 then
			A333_buttons_battery2_pos = 0
		end
	end
end

-- GENERATORS

function sim_generator1_toggle_beforeCMDhandler(phase, duration) end
function sim_generator1_toggle_afterCMDhandler(phase, duration)
	if phase == 0 then
		if A333_buttons_gen1_pos == 0 then
			A333_buttons_gen1_pos = 1.2
			A333_gen_pb_target[1] = true
		elseif A333_buttons_gen1_pos == 1 then
			A333_buttons_gen1_pos = 1.2
			A333_gen_pb_target[1] = false
		end
		simDR_generator1 = (A333_gen_pb_target[1] and A333DR_gen1_line == 1) and 1 or 0
	elseif phase == 2 then
		A333_buttons_gen1_pos = A333_gen_pb_target[1] and 1 or 0
	end
end

function sim_generator2_toggle_beforeCMDhandler(phase, duration) end
function sim_generator2_toggle_afterCMDhandler(phase, duration)
	if phase == 0 then
		if A333_buttons_gen2_pos == 0 then
			A333_buttons_gen2_pos = 1.2
			A333_gen_pb_target[2] = true
		elseif A333_buttons_gen2_pos == 1 then
			A333_buttons_gen2_pos = 1.2
			A333_gen_pb_target[2] = false
		end
		simDR_generator2 = A333_gen_pb_target[2] and 1 or 0
	elseif phase == 2 then
		A333_buttons_gen2_pos = A333_gen_pb_target[2] and 1 or 0
	end
end

function sim_bus_tie_beforeCMDhandler(phase, duration) end
function sim_bus_tie_afterCMDhandler(phase, duration)
	--[[
	if phase == 0 then
		if A333_buttons_bus_tie_pos == 0 then
			A333_buttons_bus_tie_pos = 1.2
			simDR_bus_tie = 1
		elseif A333_buttons_bus_tie_pos == 1 then
			A333_buttons_bus_tie_pos = 1.2
			simDR_bus_tie = 0
		end
	elseif phase == 2 then
		if simDR_bus_tie == 1 then
			A333_buttons_bus_tie_pos = 1
		elseif simDR_bus_tie == 0 then
			A333_buttons_bus_tie_pos = 0
		end
	end
	--]]

	if phase == 0 then
		A333_buttons_bus_tie_pos = 1.2
		bus_tie_pos = 1.0 - bus_tie_pos
	elseif phase == 2 then
		A333_buttons_bus_tie_pos = bus_tie_pos
	end

	-- SEE A333_bus_tie_manager() FOR OPERATIONS

end

function sim_pack1_toggle_beforeCMDhandler(phase, duration) end
function sim_pack1_toggle_afterCMDhandler(phase, duration)
	if phase == 0 then
		if A333_switches_pack1_pos == 0 then
			A333_switches_pack1_pos = 1.2
			simDR_pack1 = 1
			A333_switch_mem_pack1_on_off = 1
		elseif A333_switches_pack1_pos == 1 then
			A333_switches_pack1_pos = 1.2
			simDR_pack1 = 0
			A333_switch_mem_pack1_on_off = 0
		end
	elseif phase == 2 then
		if A333_switch_mem_pack1_on_off == 1 then
			A333_switches_pack1_pos = 1
		elseif A333_switch_mem_pack1_on_off == 0 then
			A333_switches_pack1_pos = 0
		end
	end
end

function sim_pack2_toggle_beforeCMDhandler(phase, duration) end
function sim_pack2_toggle_afterCMDhandler(phase, duration)
	if phase == 0 then
		if A333_switches_pack2_pos == 0 then
			A333_switches_pack2_pos = 1.2
			simDR_pack2 = 1
			A333_switch_mem_pack2_on_off = 1
		elseif A333_switches_pack2_pos == 1 then
			A333_switches_pack2_pos = 1.2
			simDR_pack2 = 0
			A333_switch_mem_pack2_on_off = 0
		end
	elseif phase == 2 then
		if A333_switch_mem_pack2_on_off == 1 then
			A333_switches_pack2_pos = 1
		elseif A333_switch_mem_pack2_on_off == 0 then
			A333_switches_pack2_pos = 0
		end
	end
end

function sim_eng1_bleed_toggle_CMDhandler(phase, duration)
	if phase == 0 then
		if A333_switches_eng1_bleed_pos == 0 then
			A333_switches_eng1_bleed_pos = 1.2
			A333_eng1_bleed_memory = 1
		elseif A333_switches_eng1_bleed_pos == 1 then
			A333_switches_eng1_bleed_pos = 1.2
			A333_eng1_bleed_memory = 0
		end
	elseif phase == 2 then
		if A333_eng1_bleed_memory == 1 then
			A333_switches_eng1_bleed_pos = 1
		elseif A333_eng1_bleed_memory == 0 then
			A333_switches_eng1_bleed_pos = 0
		end
	end
end

function sim_eng2_bleed_toggle_CMDhandler(phase, duration)
	if phase == 0 then
		if A333_switches_eng2_bleed_pos == 0 then
			A333_switches_eng2_bleed_pos = 1.2
			A333_eng2_bleed_memory = 1
		elseif A333_switches_eng2_bleed_pos == 1 then
			A333_switches_eng2_bleed_pos = 1.2
			A333_eng2_bleed_memory = 0
		end
	elseif phase == 2 then
		if A333_eng2_bleed_memory == 1 then
			A333_switches_eng2_bleed_pos = 1
		elseif A333_eng2_bleed_memory == 0 then
			A333_switches_eng2_bleed_pos = 0
		end
	end
end

																	-- TODO, check and make sure that during APU shutdown, we can still control the APU gen 'actuator'
-- APU BLEED: the pushbutton selection; A333.apu opens the valve with APU AVAIL
function sim_apu_bleed_toggle_CMDhandler(phase, duration)
	if phase == 0 then
		apu_bleed_pos = A333_switches_apu_bleed_pos < 0.5 and 1 or 0
		A333_switches_apu_bleed_pos = 1.2
	elseif phase == 2 then
		A333_switches_apu_bleed_pos = apu_bleed_pos
	end
end

-- HYDRAULICS

function sim_hyd_eng1_green_tog_beforeCMDhandler(phase, duration) end
function sim_hyd_eng1_green_tog_afterCMDhandler(phase, duration)
	if phase == 0 then
		if A333_engine1_pump_green_pos == 0 then
			A333_engine1_pump_green_pos = 1.2
			simDR_engine1_hyd_green = 1
		elseif A333_engine1_pump_green_pos == 1 then
			A333_engine1_pump_green_pos = 1.2
			simDR_engine1_hyd_green = 0
		end
	elseif phase == 2 then
		if simDR_engine1_hyd_green == 1 then
			A333_engine1_pump_green_pos = 1
		elseif simDR_engine1_hyd_green == 0 then
			A333_engine1_pump_green_pos = 0
		end
	end
end

function sim_hyd_eng1_blue_tog_beforeCMDhandler(phase, duration) end
function sim_hyd_eng1_blue_tog_afterCMDhandler(phase, duration)
	if phase == 0 then
		if A333_engine1_pump_blue_pos == 0 then
			A333_engine1_pump_blue_pos = 1.2
			simDR_engine1_hyd_blue = 1
		elseif A333_engine1_pump_blue_pos == 1 then
			A333_engine1_pump_blue_pos = 1.2
			simDR_engine1_hyd_blue = 0
		end
	elseif phase == 2 then
		if simDR_engine1_hyd_blue == 1 then
			A333_engine1_pump_blue_pos = 1
		elseif simDR_engine1_hyd_blue == 0 then
			A333_engine1_pump_blue_pos = 0
		end
	end
end

function sim_hyd_eng2_yellow_tog_beforeCMDhandler(phase, duration) end
function sim_hyd_eng2_yellow_tog_afterCMDhandler(phase, duration)
	if phase == 0 then
		if A333_engine2_pump_yellow_pos == 0 then
			A333_engine2_pump_yellow_pos = 1.2
			simDR_engine2_hyd_yellow = 1
		elseif A333_engine2_pump_yellow_pos == 1 then
			A333_engine2_pump_yellow_pos = 1.2
			simDR_engine2_hyd_yellow = 0
		end
	elseif phase == 2 then
		if simDR_engine2_hyd_yellow == 1 then
			A333_engine2_pump_yellow_pos = 1
		elseif simDR_engine2_hyd_yellow == 0 then
			A333_engine2_pump_yellow_pos = 0
		end
	end
end

function sim_hyd_eng2_green_tog_beforeCMDhandler(phase, duration) end
function sim_hyd_eng2_green_tog_afterCMDhandler(phase, duration)
	if phase == 0 then
		if A333_engine2_pump_green_pos == 0 then
			A333_engine2_pump_green_pos = 1.2
			simDR_engine2_hyd_green = 1
		elseif A333_engine2_pump_green_pos == 1 then
			A333_engine2_pump_green_pos = 1.2
			simDR_engine2_hyd_green = 0
		end
	elseif phase == 2 then
		if simDR_engine2_hyd_green == 1 then
			A333_engine2_pump_green_pos = 1
		elseif simDR_engine2_hyd_green == 0 then
			A333_engine2_pump_green_pos = 0
		end
	end
end

-- AUTO BRAKES

function sim_auto_brake_low_CMDhandler(phase, duration)
	if phase == 0 then
		if simDR_nosewheel_steer_on == 0 then			-- A/SKID & N/W STRG off: no autobrake, the button only moves
			A333_auto_brake_low_pos = 1
			return
		end
		if simDR_auto_brake ~= 4 then						-- not the perfect choice, but the best choice - manual calls for 5.9ft/s2 - XP provides 6.75ft/s2
			simDR_auto_brake = 4
			A333_auto_brake_low_pos = 1
		elseif simDR_auto_brake == 4 then
			simDR_auto_brake = 1
			A333_auto_brake_low_pos = 1
		end
	elseif phase == 2 then
		A333_auto_brake_low_pos = 0
	end
end

function sim_auto_brake_med_CMDhandler(phase, duration)
	if phase == 0 then
		if simDR_nosewheel_steer_on == 0 then			-- A/SKID & N/W STRG off: no autobrake, the button only moves
			A333_auto_brake_med_pos = 1
			return
		end
		if simDR_auto_brake ~= 5 then						--  not the perfect choice, but the best choice - manual calls for 9.8ft/s2 - XP provides 12.48ft/s2
			simDR_auto_brake = 5
			A333_auto_brake_med_pos = 1
		elseif simDR_auto_brake == 5 then
			simDR_auto_brake = 1
			A333_auto_brake_med_pos = 1
		end
	elseif phase == 2 then
		A333_auto_brake_med_pos = 0
	end
end

function sim_auto_brake_max_CMDhandler(phase, duration)
	if phase == 0 then
		if simDR_nosewheel_steer_on == 0 then			-- A/SKID & N/W STRG off: no autobrake, the button only moves
			A333_auto_brake_max_pos = 1
			return
		end
		if simDR_hyd_on_ground == 0 and simDR_auto_brake ~= 0 then	-- MAX cannot be armed in flight: the button only moves
			A333_auto_brake_max_pos = 1
			return
		end
		if simDR_auto_brake ~= 0 then
			simDR_auto_brake = 0
			A333_auto_brake_max_pos = 1
		elseif simDR_auto_brake == 0 then
			simDR_auto_brake = 1
			A333_auto_brake_max_pos = 1
		end
	elseif phase == 2 then
		A333_auto_brake_max_pos = 0
	end
end

-- OXYGEN

function sim_crew_oxy_togbeforeCMDhandler(phase, duration) end
function sim_crew_oxy_togafterCMDhandler(phase, duration)
	if phase == 0 then
		if A333_crew_oxy_pos == 0 then
			A333_crew_oxy_pos = 1.2
			simDR_crew_oxy = 1
		elseif A333_crew_oxy_pos == 1 then
			A333_crew_oxy_pos = 1.2
			simDR_crew_oxy = 0
		end
	elseif phase == 2 then
		if simDR_crew_oxy == 1 then
			A333_crew_oxy_pos = 1
		elseif simDR_crew_oxy == 0 then
			A333_crew_oxy_pos = 0
		end
	end
end

function sim_pax_oxy_dropbeforeCMDhandler(phase, duration) end
function sim_pax_oxy_dropafterCMDhandler(phase, duration)
	if phase == 0 then
		A333_pax_oxy_pos = 1
	elseif phase == 2 then
		A333_pax_oxy_pos = 0
	end
end

function simCMD_yaw_damper_beforeCMDhandler(phase, duration) end
function simCMD_yaw_damper_afterCMDhandler(phase, duration)
	if phase == 0 then
		if A333_turb_damp_pos == 0 then
			A333_turb_damp_pos = 1.2
			simDR_yaw_damper = 1
		elseif A333_turb_damp_pos == 1 then
			A333_turb_damp_pos = 1.2
			simDR_yaw_damper = 0
		end
	elseif phase == 2 then
		if simDR_yaw_damper == 1 then
			A333_turb_damp_pos = 1
		elseif simDR_yaw_damper == 0 then
			A333_turb_damp_pos = 0
		end
	end
end

-- BAROMETER

	A333_phase1_gate = function()
		phase1_gate = 1
		end

function simCMD_capt_baro_up_CMDhandler(phase, duration)
	if phase == 0 then
		A333_capt_baro_knob_pos = A333_capt_baro_knob_pos + 0.01
		run_after_time(A333_phase1_gate, 0.5)
	elseif phase == 1 then
		if phase1_gate == 0 then
		elseif phase1_gate == 1 then
			A333_capt_baro_knob_pos = A333_capt_baro_knob_pos + 0.01
		end
	elseif phase == 2 then
		phase1_gate = 0
		stop_timer(A333_phase1_gate)
	end
end

function simCMD_capt_baro_dn_CMDhandler(phase, duration)
	if phase == 0 then
		A333_capt_baro_knob_pos = A333_capt_baro_knob_pos - 0.01
		run_after_time(A333_phase1_gate, 0.5)
	elseif phase == 1 then
		if phase1_gate == 0 then
		elseif phase1_gate == 1 then
			A333_capt_baro_knob_pos = A333_capt_baro_knob_pos - 0.01
		end
	elseif phase == 2 then
		phase1_gate = 0
		stop_timer(A333_phase1_gate)
	end
end

function simCMD_fo_baro_up_CMDhandler(phase, duration)
	if phase == 0 then
		A333_fo_baro_knob_pos = A333_fo_baro_knob_pos + 0.01
		run_after_time(A333_phase1_gate, 0.5)
	elseif phase == 1 then
		if phase1_gate == 0 then
		elseif phase1_gate == 1 then
			A333_fo_baro_knob_pos = A333_fo_baro_knob_pos + 0.01
		end
	elseif phase == 2 then
		phase1_gate = 0
		stop_timer(A333_phase1_gate)
	end
end

function simCMD_fo_baro_dn_CMDhandler(phase, duration)
	if phase == 0 then
		A333_fo_baro_knob_pos = A333_fo_baro_knob_pos - 0.01
		run_after_time(A333_phase1_gate, 0.5)
	elseif phase == 1 then
		if phase1_gate == 0 then
		elseif phase1_gate == 1 then
			A333_fo_baro_knob_pos = A333_fo_baro_knob_pos - 0.01
		end
	elseif phase == 2 then
		phase1_gate = 0
		stop_timer(A333_phase1_gate)
	end
end

function simCMD_capt_flight_directorbeforeCMDhandler(phase, duration) end
function simCMD_capt_flight_directorafterCMDhandler(phase, duration)
	if phase == 0 then
		A333_capt_flight_director_pos = 1
	elseif phase == 2 then
		A333_capt_flight_director_pos = 0
	end
end

function simCMD_fo_flight_directorbeforeCMDhandler(phase, duration) end
function simCMD_fo_flight_directorafterCMDhandler(phase, duration)
	if phase == 0 then
		A333_fo_flight_director_pos = 1
	elseif phase == 2 then
		A333_fo_flight_director_pos = 0
	end
end

-- Range knobs stop at 320 NM in the same command callback, so the 640 NM step
-- never reaches the knob animation or the click sound.
function simCMD_map_zoom_out_beforeCMDhandler(phase, duration) end
function simCMD_map_zoom_out_afterCMDhandler(phase, duration)
	A333_map_range_limit()
end

function simCMD_capt_wiper_up_CMDhandler(phase, duration)
	if phase == 0 then
		if simDR_capt_wiper == 0 then
			simDR_capt_wiper = 2
		elseif simDR_capt_wiper == 2 then
			simDR_capt_wiper = 3
		end
	end
end

function simCMD_capt_wiper_dn_CMDhandler(phase, duration)
	if phase == 0 then
		if simDR_capt_wiper == 3 then
			simDR_capt_wiper = 2
		elseif simDR_capt_wiper == 2 then
			simDR_capt_wiper = 0
		end
	end
end

function simCMD_fo_wiper_up_CMDhandler(phase, duration)
	if phase == 0 then
		if simDR_fo_wiper == 0 then
			simDR_fo_wiper = 2
		elseif simDR_fo_wiper == 2 then
			simDR_fo_wiper = 3
		end
	end
end

function simCMD_fo_wiper_dn_CMDhandler(phase, duration)
	if phase == 0 then
		if simDR_fo_wiper == 3 then
			simDR_fo_wiper = 2
		elseif simDR_fo_wiper == 2 then
			simDR_fo_wiper = 0
		end
	end
end

-- X-Plane ground services (Flight > Ground services, or A333_GPU_connect_toggle) requesting / releasing ground power:
-- X-Plane brings its ground power unit (or takes it away); the GPU is connected once it supplies (A333_GPU_avail)
A333_gpu_requested = nil			-- the GPU asked for from X-Plane (nil: not known yet, taken from X-Plane at the start)
A333_gpu_seen = false				-- X-Plane's unit has supplied since it was asked for
A333_gpu_on_pending = false			-- EXT PWR pressed while the GPU was on its way: on once it is there
function sim_gpu_request_beforeCMDhandler(phase, duration) end
function sim_gpu_request_afterCMDhandler(phase, duration)
	if phase == 0 then
		A333_gpu_requested = not A333_gpu_requested
		if not A333_gpu_requested then A333_gpu_on_pending = false end
	end
end

-- ROLL TRIM: not on the A320 (fly-by-wire); see A333_no_roll_trim()
function sim_no_roll_trim_CMDhandler(phase, duration) end

-- LANDING GEAR LEVER: locked down while a main gear is on the ground
-- Weight on wheels needs an extended gear: X-Plane also reports a retracted gear
-- as on the ground after a gear-up landing, which must not move the lever.
function A333_gear_lever_locked_down()
	return (simDR_main_gear_L_on_ground == 1 and simDR_main_gear_L_deploy > 0.99)
		or (simDR_main_gear_R_on_ground == 1 and simDR_main_gear_R_deploy > 0.99)
end

function sim_landing_gear_up_CMDhandler(phase, duration)
	if phase == 0 and not A333_gear_lever_locked_down() then
		simDR_gear_handle_down = 0
	end
end

function sim_landing_gear_toggle_CMDhandler(phase, duration)
	if phase == 0 then
		if simDR_gear_handle_down == 0 then
			simDR_gear_handle_down = 1
		elseif not A333_gear_lever_locked_down() then
			simDR_gear_handle_down = 0
		end
	end
end

--*************************************************************************************--
--** 				               FIND X-PLANE COMMANDS                   	         **--
--*************************************************************************************--

simCMD_apu_off				= find_command("sim/electrical/APU_off")
simCMD_apu_on				= find_command("sim/electrical/APU_on")
simCMD_apu_start			= find_command("sim/electrical/APU_start")

simCMD_engine1_start		= find_command("sim/starters/engage_starter_1")
simCMD_engine2_start		= find_command("sim/starters/engage_starter_2")
simCMD_engine1_cutoff		= find_command("sim/starters/shut_down_1")
simCMD_engine2_cutoff		= find_command("sim/starters/shut_down_2")

simCMD_elec_hyd_green		= find_command("sim/flight_controls/hydraulic_acmp_on")
simCMD_elec_hyd_blue		= find_command("sim/flight_controls/hydraulic_acmp2_on")
simCMD_elec_hyd_yellow		= find_command("sim/flight_controls/hydraulic_acmp3_on")

simCMD_elec_hyd_green_off	= find_command("sim/flight_controls/hydraulic_acmp_off")
simCMD_elec_hyd_blue_off	= find_command("sim/flight_controls/hydraulic_acmp2_off")
simCMD_elec_hyd_yellow_off	= find_command("sim/flight_controls/hydraulic_acmp3_off")

simCMD_ldg_gear_emer_on		= find_command("sim/flight_controls/landing_gear_emer_on")
simCMD_ldg_gear_emer_off	= find_command("sim/flight_controls/landing_gear_emer_off")

simCMD_auto_brake_off		= find_command("sim/flight_controls/brakes_off_auto")

simCMD_gpu_on				= find_command("sim/electrical/GPU_on")

-- LAND L / LAND R are X-Plane landing lights 0 and 2 (light 1 is the nose taxi light)
simCMD_landing_L_tog		= find_command("sim/lights/landing_01_light_tog")
simCMD_landing_R_tog		= find_command("sim/lights/landing_03_light_tog")
simCMD_gpu_off				= find_command("sim/electrical/GPU_off")

--*************************************************************************************--
--** 				               REPLACE X-PLANE COMMANDS                   	     **--
--*************************************************************************************--

-- AUTO BRAKES

simCMD_auto_brakes_low		= replace_command("sim/flight_controls/brakes_1_auto", sim_auto_brake_low_CMDhandler)
simCMD_auto_brakes_med		= replace_command("sim/flight_controls/brakes_2_auto", sim_auto_brake_med_CMDhandler)
simCMD_auto_brakes_max		= replace_command("sim/flight_controls/brakes_rto_auto", sim_auto_brake_max_CMDhandler)

-- BAROMETER

simCMD_capt_baro_up			= replace_command("sim/instruments/barometer_up", simCMD_capt_baro_up_CMDhandler)
simCMD_capt_baro_dn			= replace_command("sim/instruments/barometer_down", simCMD_capt_baro_dn_CMDhandler)
simCMD_fo_baro_up			= replace_command("sim/instruments/barometer_copilot_up", simCMD_fo_baro_up_CMDhandler)
simCMD_fo_baro_dn			= replace_command("sim/instruments/barometer_copilot_down", simCMD_fo_baro_dn_CMDhandler)

-- TERR ON MFD

simCMD_EFIS_capt_TERR		= replace_command("sim/instruments/EFIS_terr", A333_EFIS_capt_TERR_CMDhandler)
simCMD_EFIS_fo_TERR			= replace_command("sim/instruments/EFIS_copilot_terr", A333_EFIS_fo_TERR_CMDhandler)

-- WIPERS

simCMD_capt_wiper_up		= replace_command("sim/systems/wipers_up", simCMD_capt_wiper_up_CMDhandler)
simCMD_capt_wiper_dn		= replace_command("sim/systems/wipers_dn", simCMD_capt_wiper_dn_CMDhandler)

simCMD_fo_wiper_up			= replace_command("sim/systems/wipers2_up", simCMD_fo_wiper_up_CMDhandler)
simCMD_fo_wiper_dn			= replace_command("sim/systems/wipers2_dn", simCMD_fo_wiper_dn_CMDhandler)

-- BLEED

simCMD_apu_bleed_toggle		= replace_command("sim/bleed_air/apu_toggle", sim_apu_bleed_toggle_CMDhandler)
simCMD_eng1_bleed_toggle	= replace_command("sim/bleed_air/engine_1_toggle", sim_eng1_bleed_toggle_CMDhandler)
simCMD_eng2_bleed_toggle	= replace_command("sim/bleed_air/engine_2_toggle", sim_eng2_bleed_toggle_CMDhandler)

-- The A320 has no roll trim: X-Plane's roll trim commands do nothing
simCMD_aileron_trim_left	= replace_command("sim/flight_controls/aileron_trim_left", sim_no_roll_trim_CMDhandler)
simCMD_aileron_trim_right	= replace_command("sim/flight_controls/aileron_trim_right", sim_no_roll_trim_CMDhandler)
simCMD_aileron_trimA_left	= replace_command("sim/flight_controls/aileron_trimA_left", sim_no_roll_trim_CMDhandler)
simCMD_aileron_trimA_right	= replace_command("sim/flight_controls/aileron_trimA_right", sim_no_roll_trim_CMDhandler)
simCMD_aileron_trimB_left	= replace_command("sim/flight_controls/aileron_trimB_left", sim_no_roll_trim_CMDhandler)
simCMD_aileron_trimB_right	= replace_command("sim/flight_controls/aileron_trimB_right", sim_no_roll_trim_CMDhandler)

simCMD_landing_gear_up		= replace_command("sim/flight_controls/landing_gear_up", sim_landing_gear_up_CMDhandler)
simCMD_landing_gear_toggle	= replace_command("sim/flight_controls/landing_gear_toggle", sim_landing_gear_toggle_CMDhandler)

--*************************************************************************************--
--** 				               WRAP X-PLANE COMMANDS                   	     	 **--
--*************************************************************************************--

simCMD_EFIS_capt_WPT        = wrap_command("sim/instruments/EFIS_fix", A333_EFIS_capt_WPT_beforeCMDhandler, A333_EFIS_capt_WPT_afterCMDhandler)
simCMD_EFIS_fo_WPT      	= wrap_command("sim/instruments/EFIS_copilot_fix", A333_EFIS_fo_WPT_beforeCMDhandler, A333_EFIS_fo_WPT_afterCMDhandler)

simCMD_EFIS_capt_VOR        = wrap_command("sim/instruments/EFIS_vor", A333_EFIS_capt_VOR_beforeCMDhandler, A333_EFIS_capt_VOR_afterCMDhandler)
simCMD_EFIS_fo_VOR	    	= wrap_command("sim/instruments/EFIS_copilot_vor", A333_EFIS_fo_VOR_beforeCMDhandler, A333_EFIS_fo_VOR_afterCMDhandler)

simCMD_EFIS_capt_NDB        = wrap_command("sim/instruments/EFIS_ndb", A333_EFIS_capt_NDB_beforeCMDhandler, A333_EFIS_capt_NDB_afterCMDhandler)
simCMD_EFIS_fo_NDB	     	= wrap_command("sim/instruments/EFIS_copilot_ndb", A333_EFIS_fo_NDB_beforeCMDhandler, A333_EFIS_fo_NDB_afterCMDhandler)

simCMD_EFIS_capt_ARPT       = wrap_command("sim/instruments/EFIS_apt", A333_EFIS_capt_ARPT_beforeCMDhandler, A333_EFIS_capt_ARPT_afterCMDhandler)
simCMD_EFIS_fo_ARPT	    	= wrap_command("sim/instruments/EFIS_copilot_apt", A333_EFIS_fo_ARPT_beforeCMDhandler, A333_EFIS_fo_ARPT_afterCMDhandler)

simCMD_apu_off_wrap			= replace_command("sim/electrical/APU_off", A333_apu_off_CMDhandler)
simCMD_apu_on_wrap			= replace_command("sim/electrical/APU_on", A333_apu_on_CMDhandler)
simCMD_apu_start_wrap		= replace_command("sim/electrical/APU_start", A333_apu_start_CMDhandler)

simCMD_inlet_heat1_tog		= wrap_command("sim/ice/inlet_heat0_tog", A333_inlet_heat_tog1_beforeCMDhandler, A333_inlet_heat_tog1_afterCMDhandler)
simCMD_inlet_heat2_tog		= wrap_command("sim/ice/inlet_heat1_tog", A333_inlet_heat_tog2_beforeCMDhandler, A333_inlet_heat_tog2_afterCMDhandler)
simCMD_wing_heat_tog		= wrap_command("sim/ice/wing_heat_tog", A333_wing_heat_tog_beforeCMDhandler, A333_wing_heat_tog_afterCMDhandler)
simCMD_inlet_eai1_tog		= wrap_command("sim/ice/inlet_eai0_tog", A333_inlet_heat_tog1_beforeCMDhandler, A333_inlet_heat_tog1_afterCMDhandler)
simCMD_inlet_eai2_tog		= wrap_command("sim/ice/inlet_eai1_tog", A333_inlet_heat_tog2_beforeCMDhandler, A333_inlet_heat_tog2_afterCMDhandler)
simCMD_wing_tai_tog			= wrap_command("sim/ice/wing_tai_tog", A333_wing_heat_tog_beforeCMDhandler, A333_wing_heat_tog_afterCMDhandler)

simCMD_engine1_start_wrap	= wrap_command("sim/starters/engage_starter_1", A333_engine1_start_wrap_beforeCMDhandler, A333_engine1_start_wrap_afterCMDhandler)
simCMD_engine2_start_wrap	= wrap_command("sim/starters/engage_starter_2", A333_engine2_start_wrap_beforeCMDhandler, A333_engine2_start_wrap_afterCMDhandler)
simCMD_engine1_cutoff_wrap	= wrap_command("sim/starters/shut_down_1", A333_engine1_cutoff_wrap_beforeCMDhandler, A333_engine1_cutoff_wrap_afterCMDhandler)
simCMD_engine2_cutoff_wrap	= wrap_command("sim/starters/shut_down_2", A333_engine2_cutoff_wrap_beforeCMDhandler, A333_engine2_cutoff_wrap_afterCMDhandler)

simCMD_parking_brake		= wrap_command("sim/flight_controls/brakes_toggle_max", A333_parking_brake_beforeCMDhandler, A333_parking_brake_afterCMDhandler)
-- X-Plane 12's own parking brake commands ("Toggle / Set / Release parking brake") move the handle too; replaced, so that
-- X-Plane does not set the brake behind the handle's back (the handle logic sets it once the handle is in its detent)
simCMD_park_brake_toggle	= replace_command("sim/flight_controls/park_brake_toggle", function(phase)
	if phase == 0 then A333_switches_park_brake_pos_tar = 1 - A333_switches_park_brake_pos_tar end end)
simCMD_park_brake_set		= replace_command("sim/flight_controls/park_brake_set", function(phase)
	if phase == 0 then A333_switches_park_brake_pos_tar = 1 end end)
simCMD_park_brake_release	= replace_command("sim/flight_controls/park_brake_release", function(phase)
	if phase == 0 then A333_switches_park_brake_pos_tar = 0 end end)
simCMD_brakes				= wrap_command("sim/flight_controls/brakes_toggle_regular", A333_brakes_beforeCMDhandler, A333_brakes_afterCMDhandler)

-- RUDDER TRIM

simCMD_rudder_trim_left     = wrap_command("sim/flight_controls/rudder_trim_left", sim_rudder_trim_left_beforeCMDhandler, sim_rudder_trim_left_afterCMDhandler)
simCMD_rudder_trim_right    = wrap_command("sim/flight_controls/rudder_trim_right", sim_rudder_trim_right_beforeCMDhandler, sim_rudder_trim_right_afterCMDhandler)
simCMD_rudder_trim_reset	= replace_command("sim/flight_controls/rudder_trim_center", sim_rudder_trim_reset_afterCMDhandler)

-- ELECTRIAL / BATTERY / BUS

simCMD_battery1_toggle		= wrap_command("sim/electrical/battery_1_toggle", sim_battery1_toggle_beforeCMDhandler, sim_battery1_toggle_afterCMDhandler)
simCMD_battery2_toggle		= wrap_command("sim/electrical/battery_2_toggle", sim_battery2_toggle_beforeCMDhandler, sim_battery2_toggle_afterCMDhandler)

simCMD_generator1_toggle	= wrap_command("sim/electrical/generator_1_toggle", sim_generator1_toggle_beforeCMDhandler, sim_generator1_toggle_afterCMDhandler)
simCMD_generator2_toggle	= wrap_command("sim/electrical/generator_2_toggle", sim_generator2_toggle_beforeCMDhandler, sim_generator2_toggle_afterCMDhandler)

simCMD_bus_tie				= wrap_command("sim/electrical/cross_tie_toggle", sim_bus_tie_beforeCMDhandler, sim_bus_tie_afterCMDhandler)

simCMD_gpu_request			= wrap_command("sim/ground_ops/toggle_gpu_request", sim_gpu_request_beforeCMDhandler, sim_gpu_request_afterCMDhandler)

-- BLEED AIR

simCMD_pack1_toggle			= wrap_command("sim/bleed_air/pack_left_toggle", sim_pack1_toggle_beforeCMDhandler, sim_pack1_toggle_afterCMDhandler)
simCMD_pack2_toggle			= wrap_command("sim/bleed_air/pack_right_toggle", sim_pack2_toggle_beforeCMDhandler, sim_pack2_toggle_afterCMDhandler)

-- HYDRAULICS

simCMD_hyd_eng1_green_tog	= wrap_command("sim/flight_controls/hydraulic_eng1A_tog", sim_hyd_eng1_green_tog_beforeCMDhandler, sim_hyd_eng1_green_tog_afterCMDhandler)
simCMD_hyd_eng1_blue_tog	= wrap_command("sim/flight_controls/hydraulic_eng1C_tog", sim_hyd_eng1_blue_tog_beforeCMDhandler, sim_hyd_eng1_blue_tog_afterCMDhandler)
simCMD_hyd_eng2_yellow_tog	= wrap_command("sim/flight_controls/hydraulic_eng2B_tog", sim_hyd_eng2_yellow_tog_beforeCMDhandler, sim_hyd_eng2_yellow_tog_afterCMDhandler)
simCMD_hyd_eng2_green_tog	= wrap_command("sim/flight_controls/hydraulic_eng2A_tog", sim_hyd_eng2_green_tog_beforeCMDhandler, sim_hyd_eng2_green_tog_afterCMDhandler)

-- OXYGEN

simCMD_crew_oxy_tog			= wrap_command("sim/oxy/crew_valve_toggle", sim_crew_oxy_togbeforeCMDhandler, sim_crew_oxy_togafterCMDhandler)
simCMD_pax_oxy_drop			= wrap_command("sim/oxy/passenger_o2_on", sim_pax_oxy_dropbeforeCMDhandler, sim_pax_oxy_dropafterCMDhandler)

-- FLIGHT CONTROL COMPUTERS

simCMD_yaw_damper_tog		= wrap_command("sim/systems/yaw_damper_toggle", simCMD_yaw_damper_beforeCMDhandler, simCMD_yaw_damper_afterCMDhandler)

-- FDS

function A333_chrono_capt_beforeCMDhandler(phase, duration) end
function A333_chrono_capt_afterCMDhandler(phase, duration)
	if phase == 0 then A333_chrono_capt_pos = 1 elseif phase == 2 then A333_chrono_capt_pos = 0 end
end
function A333_chrono_fo_beforeCMDhandler(phase, duration) end
function A333_chrono_fo_afterCMDhandler(phase, duration)
	if phase == 0 then A333_chrono_fo_pos = 1 elseif phase == 2 then A333_chrono_fo_pos = 0 end
end
simCMD_chrono_capt			= wrap_command("sim/instruments/chrono2_cycle", A333_chrono_capt_beforeCMDhandler, A333_chrono_capt_afterCMDhandler)
simCMD_chrono_fo			= wrap_command("sim/instruments/chrono3_cycle", A333_chrono_fo_beforeCMDhandler, A333_chrono_fo_afterCMDhandler)
simCMD_capt_flight_director	= wrap_command("sim/autopilot/fdir_command_bars_toggle", simCMD_capt_flight_directorbeforeCMDhandler, simCMD_capt_flight_directorafterCMDhandler)
simCMD_fo_flight_director	= wrap_command("sim/autopilot/fdir2_command_bars_toggle", simCMD_fo_flight_directorbeforeCMDhandler, simCMD_fo_flight_directorafterCMDhandler)

-- EFIS RANGE

simCMD_capt_map_zoom_out	= wrap_command("sim/instruments/map_zoom_out", simCMD_map_zoom_out_beforeCMDhandler, simCMD_map_zoom_out_afterCMDhandler)
simCMD_fo_map_zoom_out		= wrap_command("sim/instruments/map_copilot_zoom_out", simCMD_map_zoom_out_beforeCMDhandler, simCMD_map_zoom_out_afterCMDhandler)

--*************************************************************************************--
--** 				               FIND CUSTOM COMMANDS              			     **--
--*************************************************************************************--


--*************************************************************************************--
--** 				              CUSTOM COMMAND HANDLERS            			     **--
--*************************************************************************************--

----- BUTTON SWITCH COVER(S) ------------------------------------------------------------
for i = 0, NUM_BTN_SW_COVERS-1 do

    -- CREATE THE CLOSE COVER FUNCTIONS
    A333_close_button_cover[i] = function()
        A333_button_switch_cover_position_target[i] = 0.0
    end


    -- CREATE THE COVER HANDLER FUNCTIONS
    A333_button_switch_cover_CMDhandler[i] = function(phase, duration)

        if phase == 0 then
            if A333_button_switch_cover_position_target[i] == 0.0 then
                A333_button_switch_cover_position_target[i] = 1.0
                if is_timer_scheduled(A333_close_button_cover[i]) then
                    stop_timer(A333_close_button_cover[i])
                end
                run_after_time(A333_close_button_cover[i], 5.0)
            elseif A333_button_switch_cover_position_target[i] == 1.0 then
                A333_button_switch_cover_position_target[i] = 0.0
                if is_timer_scheduled(A333_close_button_cover[i]) then
                    stop_timer(A333_close_button_cover[i])
                end
            end
        end
    end

end


for i = 0, NUM_GUARD_COVERS-1 do

    -- CREATE THE COVER HANDLER FUNCTIONS
	A333_guard_cover_CMDhandler[i] = function(phase, duration)

        if phase == 0 then
            if A333_guard_cover_pos_target[i] == 0.0 then
                A333_guard_cover_pos_target[i] = 1.0
            elseif A333_guard_cover_pos_target[i] == 1.0 then
                A333_guard_cover_pos_target[i] = 0.0
            end
        end
    end

end

-- A320 FIRE P/B: the guard has its own click area (laminar/A333/guard_coverNN); the pushbutton only
-- works with it open (A333.fire checks the guard).
function A333_fire_pb_with_guard(cover, fire_push_cmd, phase)
	if phase == 0 then
		fire_push_cmd:start()
	elseif phase == 2 then
		fire_push_cmd:stop()
	end
end

function A333_eng1_fire_pb_CMDhandler(phase, duration)
	A333_fire_pb_with_guard(8, A333CMD_engine1_fire_push, phase)
end

function A333_eng2_fire_pb_CMDhandler(phase, duration)
	A333_fire_pb_with_guard(9, A333CMD_engine2_fire_push, phase)
end

function A333_apu_fire_pb_CMDhandler(phase, duration)
	A333_fire_pb_with_guard(3, A333CMD_apu_fire_push, phase)
end

function A333_capt_EFIS_knob_left_CMDhandler(phase, duration)
	if phase == 0 then
		if A333_EFIS_mode_knob_captain == 5 then
			A333_EFIS_mode_knob_captain = 4
		elseif A333_EFIS_mode_knob_captain == 4 then
			A333_EFIS_mode_knob_captain = 3
		elseif A333_EFIS_mode_knob_captain == 3 then
			A333_EFIS_mode_knob_captain = 2
		elseif A333_EFIS_mode_knob_captain == 2 then
			A333_EFIS_mode_knob_captain = 1
		elseif A333_EFIS_mode_knob_captain == 1 then
			A333_EFIS_mode_knob_captain = 0
		end
	end
end

function A333_capt_EFIS_knob_right_CMDhandler(phase, duration)
	if phase == 0 then
		if A333_EFIS_mode_knob_captain == 0 then
			A333_EFIS_mode_knob_captain = 1
		elseif A333_EFIS_mode_knob_captain == 1 then
			A333_EFIS_mode_knob_captain = 2
		elseif A333_EFIS_mode_knob_captain == 2 then
			A333_EFIS_mode_knob_captain = 3
		elseif A333_EFIS_mode_knob_captain == 3 then
			A333_EFIS_mode_knob_captain = 4				-- PLAN is the last position (the A330's ENG is not on the A320)
		end
	end
end

function A333_fo_EFIS_knob_left_CMDhandler(phase, duration)
	if phase == 0 then
		if A333_EFIS_mode_knob_fo == 5 then
			A333_EFIS_mode_knob_fo = 4
		elseif A333_EFIS_mode_knob_fo == 4 then
			A333_EFIS_mode_knob_fo = 3
		elseif A333_EFIS_mode_knob_fo == 3 then
			A333_EFIS_mode_knob_fo = 2
		elseif A333_EFIS_mode_knob_fo == 2 then
			A333_EFIS_mode_knob_fo = 1
		elseif A333_EFIS_mode_knob_fo == 1 then
			A333_EFIS_mode_knob_fo = 0
		end
	end
end

function A333_fo_EFIS_knob_right_CMDhandler(phase, duration)
	if phase == 0 then
		if A333_EFIS_mode_knob_fo == 0 then
			A333_EFIS_mode_knob_fo = 1
		elseif A333_EFIS_mode_knob_fo == 1 then
			A333_EFIS_mode_knob_fo = 2
		elseif A333_EFIS_mode_knob_fo == 2 then
			A333_EFIS_mode_knob_fo = 3
		elseif A333_EFIS_mode_knob_fo == 3 then
			A333_EFIS_mode_knob_fo = 4					-- PLAN is the last position (the A330's ENG is not on the A320)
		end
	end
end

function A333_capt_EFIS_CSTR_CMDhandler(phase, duration)
	if phase == 0 then
		if simDR_EFIS_cstr_on_capt == 0 then
			A333_EFIS_CSTR_capt = 1
			simDR_EFIS_cstr_on_capt = 1
			simDR_EFIS_airport_on_capt = 0
			simDR_EFIS_fix_on_capt = 0
			simDR_EFIS_vor_on_capt = 0
			simDR_EFIS_ndb_on_capt = 0
		elseif simDR_EFIS_cstr_on_capt == 1 then
			A333_EFIS_CSTR_capt = 1
			simDR_EFIS_cstr_on_capt = 0
		end
	elseif phase == 2 then
		A333_EFIS_CSTR_capt = 0
	end
end

function A333_fo_EFIS_CSTR_CMDhandler(phase, duration)
	if phase == 0 then
		if simDR_EFIS_cstr_on_fo == 0 then
			A333_EFIS_CSTR_fo = 1
			simDR_EFIS_cstr_on_fo = 1
			simDR_EFIS_airport_on_fo = 0
			simDR_EFIS_fix_on_fo = 0
			simDR_EFIS_vor_on_fo = 0
			simDR_EFIS_ndb_on_fo = 0
		elseif simDR_EFIS_cstr_on_fo == 1 then
			A333_EFIS_CSTR_fo = 1
			simDR_EFIS_cstr_on_fo = 0
		end
	elseif phase == 2 then
		A333_EFIS_CSTR_fo = 0
	end
end

function A333_EFIS_tru_north_CMDhandler(phase, duration)
	if phase == 0 then
		if A333_tru_north_pos == 0 then
			A333_tru_north_pos = 1.2
			true_north_pos = 1
		elseif A333_tru_north_pos == 1 then
			A333_tru_north_pos = 1.2
			true_north_pos = 0
		end
	elseif phase == 2 then
		if true_north_pos == 1 then
			A333_tru_north_pos = 1
			simDR_tru_north_capt = 1
			simDR_tru_north_fo = 1
		elseif true_north_pos == 0 then
			A333_tru_north_pos = 0
			simDR_tru_north_capt = 0
			simDR_tru_north_fo = 0
		end
	end
end

-- A320 SEAT BELTS: two positions, 0 OFF / 1 ON
function A333_seatbelt_signs_up_CMDhandler(phase, duration)
	if phase == 0 then A333_switches_seatbelts = 1 end
end

function A333_seatbelt_signs_dn_CMDhandler(phase, duration)
	if phase == 0 then A333_switches_seatbelts = 0 end
end

function A333_smoking_signs_up_CMDhandler(phase, duration)
	if phase == 0 then
		if A333_switches_no_smoking == 0 then
			A333_switches_no_smoking = 1
		elseif A333_switches_no_smoking == 1 then
			A333_switches_no_smoking = 2
		end
	end
end

function A333_smoking_signs_dn_CMDhandler(phase, duration)
	if phase == 0 then
		if A333_switches_no_smoking == 2 then
			A333_switches_no_smoking = 1
		elseif A333_switches_no_smoking == 1 then
			A333_switches_no_smoking = 0
		end
	end
end

function A333_apu_master_sw_toggle_CMDhandler(phase, duration)
	if phase == 0 then
		A333_buttons_APU_master = A333_buttons_APU_master < 0.5 and 1 or 0
	end
end

function A333_apu_start_sw_toggle_CMDhandler(phase, duration)
	A333_apu_start_CMDhandler(phase, duration)
end

function A333_probe_window_heat_toggle_CMDhandler(phase, duration)
	if phase == 0 then
		if A333_buttons_probe_window_ice == 0 then
			A333_buttons_probe_window_ice = 1.2
			A333_probe_window_heat_monitor = 1
		elseif A333_buttons_probe_window_ice == 1 then
			A333_buttons_probe_window_ice = 1.2
			A333_probe_window_heat_monitor = 0
		end
	elseif phase == 2 then
		if A333_probe_window_heat_monitor == 1 then
			A333_buttons_probe_window_ice = 1
		elseif A333_probe_window_heat_monitor == 0 then
			A333_buttons_probe_window_ice = 0
		end
	end
end

function A333_weather_radar_left_CMDhandler(phase, duration)
	if phase == 0 then
		if A333_weather_radar_switch_pos == 1 then
			A333_weather_radar_switch_pos = 0
		elseif A333_weather_radar_switch_pos == 0 then
			A333_weather_radar_switch_pos = -1
		end
	end
end

function A333_weather_radar_right_CMDhandler(phase, duration)
	if phase == 0 then
		if A333_weather_radar_switch_pos == -1 then
			A333_weather_radar_switch_pos = 0
		elseif A333_weather_radar_switch_pos == 0 then
			A333_weather_radar_switch_pos = 1
		end
	end
end

function A333_pfd_nd_capt_swapCMDhandler(phase, duration)
	if phase == 0 then
		A333_pfd_nd_swap_capt_pos = 1
		if A333_pfd_nd_capt_swap_status == 0 then
			A333_pfd_nd_capt_swap_status = 1
		elseif A333_pfd_nd_capt_swap_status == 1 then
			A333_pfd_nd_capt_swap_status = 0
		end
	elseif phase == 2 then
		A333_pfd_nd_swap_capt_pos = 0
	end
end

function A333_pfd_nd_fo_swapCMDhandler(phase, duration)
	if phase == 0 then
		A333_pfd_nd_swap_fo_pos = 1
		if A333_pfd_nd_fo_swap_status == 0 then
			A333_pfd_nd_fo_swap_status = 1
		elseif A333_pfd_nd_fo_swap_status == 1 then
			A333_pfd_nd_fo_swap_status = 0
		end
	elseif phase == 2 then
		A333_pfd_nd_swap_fo_pos = 0
	end
end


-- COCKPIT DOOR (CDLS, pedestal): the toggle is spring-loaded to NORM. UNLOCK (up) unlocks the door
-- while it is held; LOCK (down) rejects a cabin access request and inhibits the keypad for 5 min.
function A333_cockpit_door_lock_up_CMDhandler(phase, duration)
	if phase == 0 then A333_cockpit_door_lock_pos = 1 elseif phase == 2 then A333_cockpit_door_lock_pos = 0 end
end

function A333_cockpit_door_lock_dn_CMDhandler(phase, duration)
	if phase == 0 then
		A333_cockpit_door_lock_pos = -1
		A320_cdls.deny = A320_CDLS_DENY_TIME
		A320_cdls.emergency = 0
	elseif phase == 2 then
		A333_cockpit_door_lock_pos = 0
	end
end

function A333_apu_battery_toggle_CMDhandler(phase, duration)
	if phase == 0 then
		if A333_buttons_batteryAPU_pos == 0 then
			A333_buttons_batteryAPU_pos = 1.2
			simDR_battery_apu = 1
		elseif A333_buttons_batteryAPU_pos == 1 then
			A333_buttons_batteryAPU_pos = 1.2
			simDR_battery_apu = 0
		end
	elseif phase == 2 then
		if simDR_battery_apu == 1 then
			A333_buttons_batteryAPU_pos = 1
		elseif simDR_battery_apu == 0 then
			A333_buttons_batteryAPU_pos = 0
		end
	end
end

-- BATTERY SELECT

function A333_batt_sel_up_CMDhandler(phase, duration)
	if phase == 0 then
		if A333_switches_battery_sel == 0 then
			A333_switches_battery_sel = 1
		elseif A333_switches_battery_sel == 1 then
			A333_switches_battery_sel = 2
		end
	end
end

function A333_batt_sel_dn_CMDhandler(phase, duration)
	if phase == 0 then
		if A333_switches_battery_sel == 2 then
			A333_switches_battery_sel = 1
		elseif A333_switches_battery_sel == 1 then
			A333_switches_battery_sel = 0
		end
	end
end

-- APU GEN: the pushbutton selection; A333.apu connects the generator with APU AVAIL
function A333_apu_gen_toggle_CMDhandler(phase, duration)
	if phase == 0 then
		A333_apu_gen_sel = A333_buttons_gen_apu_pos < 0.5 and 1 or 0
		A333_buttons_gen_apu_pos = 1.2
	elseif phase == 2 then
		A333_buttons_gen_apu_pos = A333_apu_gen_sel
	end
end
A333_apu_gen_sel = 1

-- IDG DISCONNECT

function A333_idg_disconnect(eng, phase)
	local guard = eng == 1 and A333DR_idg1_guard_pos or A333DR_idg2_guard_pos
	if phase == 0 then A333_idg_press_ok[eng] = guard >= 0.8 end
	if not A333_idg_press_ok[eng] then return end							-- guarded
	local pos = phase == 2 and 0 or 1
	if eng == 1 then A333_buttons_idg1_discon_pos = pos else A333_buttons_idg2_discon_pos = pos end
	if phase ~= 2 and simDR_idg_N2[eng - 1] > 14 then
		if eng == 1 then
			simDR_IDG1_disconnect = 6
			A333_IDG1_status = 0
		else
			simDR_IDG2_disconnect = 6
			A333_IDG2_status = 0
		end
	end
end
A333_idg_press_ok = {false, false}

function A333_idg1_disconnect_CMDhandler(phase, duration) A333_idg_disconnect(1, phase) end

-- GEN 1 LINE: OFF opens the generator 1 line contactor (AC 1 then comes through the bus tie);
-- the generator keeps running
function A333_gen1_line_toggleCMDhandler(phase, duration)
	if phase == 0 then
		A333DR_gen1_line = 1 - A333DR_gen1_line
		A333DR_gen1_line_pos = 1
		if A333DR_gen1_line == 0 then
			simDR_generator1 = 0
		elseif A333_buttons_gen1_pos >= 0.5 then
			simDR_generator1 = 1
		end
	elseif phase == 2 then
		A333DR_gen1_line_pos = 0
	end
end

function A333_emer_gen_test_guard_toggleCMDhandler(phase, duration)
	if phase == 0 then A333DR_emer_gen_test_guard = 1 - A333DR_emer_gen_test_guard end
end

function A333_emer_man_on_guard_toggleCMDhandler(phase, duration)
	if phase == 0 then A333DR_emer_man_on_guard = 1 - A333DR_emer_man_on_guard end
end

-- EMER GEN TEST (guarded, held): A333.elec runs the test while it is pressed; the ELEC page
-- comes up for the test
function A333_emer_gen_testCMDhandler(phase, duration)
	if phase == 0 then A333_emer_test_ok = A333DR_emer_gen_test_guard_pos >= 0.8 end
	if not A333_emer_test_ok then return end
	if phase == 0 then
		A333DR_emer_gen_test_pos = 1
		A333_emer_test_paged = A333DR_ecp_sys_page_pushbutton_annun[3] ~= 1
		if A333_emer_test_paged then A333_emer_page_pulse = 2 end
	elseif phase == 2 then
		A333DR_emer_gen_test_pos = 0
		if A333_emer_test_paged and A333DR_ecp_sys_page_pushbutton_annun[3] == 1 then
			A333_emer_page_pulse = 2
		end
		A333_emer_test_paged = false
	end
end
A333_emer_test_ok = false
A333_emer_page_pulse = 0		-- presses the ECAM ELEC key over two frames (the ECAM wants the edge)

-- RAT & EMER GEN MAN ON (guarded): deploys the RAT; it stays out (stowed on the ground only)
function A333_emer_man_onCMDhandler(phase, duration)
	if phase == 0 and A333DR_emer_man_on_guard_pos > 0.8 then
		A333DR_emer_man_on_pos = 1
		A333_rat_commanded = true
		simDR_ram_air_turbine = 1
	elseif phase == 2 then
		A333DR_emer_man_on_pos = 0
	end
end
function A333_idg2_disconnect_CMDhandler(phase, duration) A333_idg_disconnect(2, phase) end

function A333_ext_powerA_toggle_CMDhandler(phase, duration)
	if phase == 0 then
		A333_buttons_extA_pos = 1
		if simDR_ext_a_status == 0 then
			if A333_status_GPU_avail == 1 then
				simCMD_gpu_on:once()
			elseif A333_gpu_requested then
				A333_gpu_on_pending = not A333_gpu_on_pending
			end
		elseif simDR_ext_a_status == 1 then
			simCMD_gpu_off:once()
		end
	elseif phase == 2 then
		A333_buttons_extA_pos = 0
	end
end

function A333_GPU_connect_toggle_CMDhandler(phase, duration)
	if phase == 0 then
		A333_GPU_connect_toggle()
	end
end

function A333_ext_powerB_toggle_CMDhandler(phase, duration)
	if phase == 0 then
		if A333_buttons_extB_pos == 0 then
			A333_buttons_extB_pos = 1
		end
	elseif phase == 2 then
		A333_buttons_extB_pos = 0
	end
end

function A333_ac_ess_feed_toggle_CMDhandler(phase, duration)
	--[[
	if phase == 0 then
		if A333_buttons_ACESS_FEED_pos == 0 then
			A333_buttons_ACESS_FEED_pos = 1.2
			AC_ESS_feed_pos = 1
		elseif A333_buttons_ACESS_FEED_pos == 1 then
			A333_buttons_ACESS_FEED_pos = 1.2
			AC_ESS_feed_pos = 0
		end
	elseif phase == 2 then
		if AC_ESS_feed_pos == 1 then
			A333_buttons_ACESS_FEED_pos = 1
		elseif AC_ESS_feed_pos == 0 then
			A333_buttons_ACESS_FEED_pos = 0
		end
	end
	--]]

	if phase == 0 then
		A333_buttons_ACESS_FEED_pos = 1.2
		AC_ESS_feed_pos = 1.0 - AC_ESS_feed_pos
	elseif phase == 2 then
		A333_buttons_ACESS_FEED_pos = AC_ESS_feed_pos
	end

	-- SEE A333_ESS_BUS_manager() FOR OPERATIONS

end

function A333_galley_pwr_toggle_CMDhandler(phase, duration)
	if phase == 0 then
		if A333_buttons_galley_pos == 0 then
			A333_buttons_galley_pos = 1.2
			Galley_PWR_pos = 1
		elseif A333_buttons_galley_pos == 1 then
			A333_buttons_galley_pos = 1.2
			Galley_PWR_pos = 0
		end
	elseif phase == 2 then
		if Galley_PWR_pos == 1 then
			A333_buttons_galley_pos = 1
		elseif Galley_PWR_pos == 0 then
			A333_buttons_galley_pos = 0
		end
	end
end


function A333_commercial_pwr_toggle_CMDhandler(phase, duration)
	if phase == 0 then
		if A333_buttons_commercial_pos == 0 then
			A333_buttons_commercial_pos = 1.2
			Comm_PWR_pos = 1
		elseif A333_buttons_commercial_pos == 1 then
			A333_buttons_commercial_pos = 1.2
			Comm_PWR_pos = 0
		end
	elseif phase == 2 then
		if Comm_PWR_pos == 1 then
			A333_buttons_commercial_pos = 1
		elseif Comm_PWR_pos == 0 then
			A333_buttons_commercial_pos = 0
		end
	end
end

function A333_pack_flow_knob_left_CMDhandler(phase, duration)
	if phase == 0 then
		if A333_knobs_pack_flow_pos == 1 then
			A333_knobs_pack_flow_pos = 0
		elseif A333_knobs_pack_flow_pos == 0 then
			A333_knobs_pack_flow_pos = -1
		end
	end
end

function A333_pack_flow_knob_right_CMDhandler(phase, duration)
	if phase == 0 then
		if A333_knobs_pack_flow_pos == -1 then
			A333_knobs_pack_flow_pos = 0
		elseif A333_knobs_pack_flow_pos == 0 then
			A333_knobs_pack_flow_pos = 1
		end
	end
end

function A333_isol_valve_knob_left_CMDhandler(phase, duration)
	if phase == 0 then
		if A333_knobs_bleed_isol_valve_pos == 1 then
			A333_knobs_bleed_isol_valve_pos = 0
		elseif A333_knobs_bleed_isol_valve_pos == 0 then
			A333_knobs_bleed_isol_valve_pos = -1
		end
	end
end

function A333_isol_valve_knob_right_CMDhandler(phase, duration)
	if phase == 0 then
		if A333_knobs_bleed_isol_valve_pos == -1 then
			A333_knobs_bleed_isol_valve_pos = 0
		elseif A333_knobs_bleed_isol_valve_pos == 0 then
			A333_knobs_bleed_isol_valve_pos = 1
		end
	end
end

function A333_hot_air1_toggle_CMDhandler(phase, duration)
	if phase == 0 then
		if A333_switches_hot_air1_pos == 0 then
			A333_switches_hot_air1_pos = 1.2
			hot_air1_pos = 1
		elseif A333_switches_hot_air1_pos == 1 then
			A333_switches_hot_air1_pos = 1.2
			hot_air1_pos = 0
		end
	elseif phase == 2 then
		if hot_air1_pos == 1 then
			A333_switches_hot_air1_pos = 1
		elseif hot_air1_pos == 0 then
			A333_switches_hot_air1_pos = 0
		end
	end
end

function A333_hot_air2_toggle_CMDhandler(phase, duration)
	if phase == 0 then
		if A333_switches_hot_air2_pos == 0 then
			A333_switches_hot_air2_pos = 1.2
			hot_air2_pos = 1
		elseif A333_switches_hot_air2_pos == 1 then
			A333_switches_hot_air2_pos = 1.2
			hot_air2_pos = 0
		end
	elseif phase == 2 then
		if hot_air2_pos == 1 then
			A333_switches_hot_air2_pos = 1
		elseif hot_air2_pos == 0 then
			A333_switches_hot_air2_pos = 0
		end
	end
end

function A333_ram_air_guard_toggleCMDhandler(phase, duration)
	if phase == 0 then A333DR_ram_air_guard = 1 - A333DR_ram_air_guard end
end

function A333_ram_air_toggle_CMDhandler(phase, duration)
	if phase == 0 then A333_ram_air_press_ok = A333DR_ram_air_guard_pos >= 0.8 end
	if not A333_ram_air_press_ok then return end
	-- the pushbutton keeps its own state; the valve itself is A333_ram_air()
	if phase == 0 then
		A333_ram_air_pb = A333_switches_ram_air_pos < 0.5
		A333_switches_ram_air_pos = 1.2
	elseif phase == 2 then
		A333_switches_ram_air_pos = A333_ram_air_pb and 1 or 0
	end
end

-- FUEL

function A333_left_fuel_pump1_toggleCMDhandler(phase, duration)
	if phase == 0 then
		if A333_left_pump1_pos == 0 then
			A333_left_pump1_pos = 1.2
			left_pump1_pos = 1
		elseif A333_left_pump1_pos == 1 then
			A333_left_pump1_pos = 1.2
			left_pump1_pos = 0
		end
	elseif phase == 2 then
		if left_pump1_pos == 1 then
			A333_left_pump1_pos = 1
		elseif left_pump1_pos == 0 then
			A333_left_pump1_pos = 0
		end
	end
end

function A333_left_fuel_pump2_toggleCMDhandler(phase, duration)
	if phase == 0 then
		if A333_left_pump2_pos == 0 then
			A333_left_pump2_pos = 1.2
			left_pump2_pos = 1
		elseif A333_left_pump2_pos == 1 then
			A333_left_pump2_pos = 1.2
			left_pump2_pos = 0
		end
	elseif phase == 2 then
		if left_pump2_pos == 1 then
			A333_left_pump2_pos = 1
		elseif left_pump2_pos == 0 then
			A333_left_pump2_pos = 0
		end
	end
end

function A333_left_stby_fuel_pump_toggleCMDhandler(phase, duration)
	if phase == 0 then
		if A333_left_standby_pump_pos == 0 then
			A333_left_standby_pump_pos = 1.2
			left_standby_pump_pos = 1
		elseif A333_left_standby_pump_pos == 1 then
			A333_left_standby_pump_pos = 1.2
			left_standby_pump_pos = 0
		end
	elseif phase == 2 then
		if left_standby_pump_pos == 1 then
			A333_left_standby_pump_pos = 1
		elseif left_standby_pump_pos == 0 then
			A333_left_standby_pump_pos = 0
		end
	end
end

function A333_right_fuel_pump1_toggleCMDhandler(phase, duration)
	if phase == 0 then
		if A333_right_pump1_pos == 0 then
			A333_right_pump1_pos = 1.2
			right_pump1_pos = 1
		elseif A333_right_pump1_pos == 1 then
			A333_right_pump1_pos = 1.2
			right_pump1_pos = 0
		end
	elseif phase == 2 then
		if right_pump1_pos == 1 then
			A333_right_pump1_pos = 1
		elseif right_pump1_pos == 0 then
			A333_right_pump1_pos = 0
		end
	end
end

function A333_right_fuel_pump2_toggleCMDhandler(phase, duration)
	if phase == 0 then
		if A333_right_pump2_pos == 0 then
			A333_right_pump2_pos = 1.2
			right_pump2_pos = 1
		elseif A333_right_pump2_pos == 1 then
			A333_right_pump2_pos = 1.2
			right_pump2_pos = 0
		end
	elseif phase == 2 then
		if right_pump2_pos == 1 then
			A333_right_pump2_pos = 1
		elseif right_pump2_pos == 0 then
			A333_right_pump2_pos = 0
		end
	end
end

function A333_right_stby_fuel_pump_toggleCMDhandler(phase, duration)
	if phase == 0 then
		if A333_right_standby_pump_pos == 0 then
			A333_right_standby_pump_pos = 1.2
			right_standby_pump_pos = 1
		elseif A333_right_standby_pump_pos == 1 then
			A333_right_standby_pump_pos = 1.2
			right_standby_pump_pos = 0
		end
	elseif phase == 2 then
		if right_standby_pump_pos == 1 then
			A333_right_standby_pump_pos = 1
		elseif right_standby_pump_pos == 0 then
			A333_right_standby_pump_pos = 0
		end
	end
end

function A333_center_left_fuel_pump_toggleCMDhandler(phase, duration)
	if phase == 0 then
		if A333_center_left_pump_pos == 0 then
			A333_center_left_pump_pos = 1.2
			center_left_pump_pos = 1
		elseif A333_center_left_pump_pos == 1 then
			A333_center_left_pump_pos = 1.2
			center_left_pump_pos = 0
		end
	elseif phase == 2 then
		if center_left_pump_pos == 1 then
			A333_center_left_pump_pos = 1
		elseif center_left_pump_pos == 0 then
			A333_center_left_pump_pos = 0
		end
	end
end

function A333_center_right_fuel_pump_toggleCMDhandler(phase, duration)
	if phase == 0 then
		if A333_center_right_pump_pos == 0 then
			A333_center_right_pump_pos = 1.2
			center_right_pump_pos = 1
		elseif A333_center_right_pump_pos == 1 then
			A333_center_right_pump_pos = 1.2
			center_right_pump_pos = 0
		end
	elseif phase == 2 then
		if center_right_pump_pos == 1 then
			A333_center_right_pump_pos = 1
		elseif center_right_pump_pos == 0 then
			A333_center_right_pump_pos = 0
		end
	end
end

function A333_wing_x_feed_toggleCMDhandler(phase, duration)
	if phase == 0 then
		if A333_fuel_wing_crossfeed_pos == 0 then
			A333_fuel_wing_crossfeed_pos = 1.2
			fuel_wing_crossfeed_pos = 1
		elseif A333_fuel_wing_crossfeed_pos == 1 then
			A333_fuel_wing_crossfeed_pos = 1.2
			fuel_wing_crossfeed_pos = 0
		end
	elseif phase == 2 then
		if fuel_wing_crossfeed_pos == 1 then
			A333_fuel_wing_crossfeed_pos = 1
		elseif fuel_wing_crossfeed_pos == 0 then
			A333_fuel_wing_crossfeed_pos = 0
		end
	end
end

function A333_center_tank_xfr_toggleCMDhandler(phase, duration)
	if phase == 0 then
		if A333_fuel_center_xfr_pos == 0 then
			A333_fuel_center_xfr_pos = 1.2
			fuel_center_xfr_pos = 1
		elseif A333_fuel_center_xfr_pos == 1 then
			A333_fuel_center_xfr_pos = 1.2
			fuel_center_xfr_pos = 0
		end
	elseif phase == 2 then
		if fuel_center_xfr_pos == 1 then
			A333_fuel_center_xfr_pos = 1
		elseif fuel_center_xfr_pos == 0 then
			A333_fuel_center_xfr_pos = 0
		end
	end
end

function A333_trim_tank_xfr_toggleCMDhandler(phase, duration)
	if phase == 0 then
		if A333_fuel_trim_xfr_pos == 0 then
			A333_fuel_trim_xfr_pos = 1.2
			fuel_trim_xfr_pos = 1
		elseif A333_fuel_trim_xfr_pos == 1 then
			A333_fuel_trim_xfr_pos = 1.2
			fuel_trim_xfr_pos = 0
		end
	elseif phase == 2 then
		if fuel_trim_xfr_pos == 1 then
			A333_fuel_trim_xfr_pos = 1
		elseif fuel_trim_xfr_pos == 0 then
			A333_fuel_trim_xfr_pos = 0
		end
	end
end

function A333_outer_tank_xfr_toggleCMDhandler(phase, duration)
	if phase == 0 then
		if A333_fuel_outer_tank_xfr_pos == 0 then
			A333_fuel_outer_tank_xfr_pos = 1.2
			fuel_outer_tank_xfr_pos = 1
		elseif A333_fuel_outer_tank_xfr_pos == 1 then
			A333_fuel_outer_tank_xfr_pos = 1.2
			fuel_outer_tank_xfr_pos = 0
		end
	elseif phase == 2 then
		if fuel_outer_tank_xfr_pos == 1 then
			A333_fuel_outer_tank_xfr_pos = 1
		elseif fuel_outer_tank_xfr_pos == 0 then
			A333_fuel_outer_tank_xfr_pos = 0
		end
	end
end

function A333_trim_tank_feed_mode_upCMDhandler(phase, duration)
	if phase == 0 then
		if A333_guard_cover_pos[6] == 1 then
			if A333_trim_tank_feed_mode_pos == -1 then
				A333_trim_tank_feed_mode_pos = 0
			elseif A333_trim_tank_feed_mode_pos == 0 then
				A333_trim_tank_feed_mode_pos = 1
			end
		elseif A333_guard_cover_pos[6] == 0 then
			A333_trim_tank_feed_mode_pos = 0
		end
	end
end

function A333_trim_tank_feed_mode_dnCMDhandler(phase, duration)
	if phase == 0 then
		if A333_guard_cover_pos[6] == 1 then
			if A333_trim_tank_feed_mode_pos == 1 then
				A333_trim_tank_feed_mode_pos = 0
			elseif A333_trim_tank_feed_mode_pos == 0 then
				A333_trim_tank_feed_mode_pos = -1
			end
		elseif A333_guard_cover_pos[6] == 0 then
			A333_trim_tank_feed_mode_pos = 0
		end
	end
end

-- HYDRAULICS

function A333_rat_guard_toggleCMDhandler(phase, duration)
	if phase == 0 then A333DR_rat_guard = 1 - A333DR_rat_guard end
end

function A333_blue_pump_guard_toggleCMDhandler(phase, duration)
	if phase == 0 then A333DR_blue_pump_guard = 1 - A333DR_blue_pump_guard end
end

function A333_idg1_guard_toggleCMDhandler(phase, duration)
	if phase == 0 then A333DR_idg1_guard = 1 - A333DR_idg1_guard end
end

function A333_idg2_guard_toggleCMDhandler(phase, duration)
	if phase == 0 then A333DR_idg2_guard = 1 - A333DR_idg2_guard end
end

-- RAT MAN ON: momentary, works with the guard open; the RAT stays out (stowed on the ground only)
function A333_rat_man_onCMDhandler(phase, duration)
	if phase == 0 and A333DR_rat_guard_pos > 0.8 then
		A333DR_rat_man_pos = 1
		A333_rat_commanded = true
		simDR_ram_air_turbine = 1
	elseif phase == 2 then
		A333DR_rat_man_pos = 0
	end
end

function A333_ram_air_turbine_toggleCMDhandler(phase, duration)
	if phase == 0 then
		if A333_ram_air_turbine_pos == 0 then
			A333_ram_air_turbine_pos = 1.2
			RAT_pos = 1
			A333_rat_commanded = true
			simDR_ram_air_turbine = 1
		elseif A333_ram_air_turbine_pos == 1 then
			A333_ram_air_turbine_pos = 1.2
			RAT_pos = 0
		end
	elseif phase == 2 then
		if RAT_pos == 1 then
			A333_ram_air_turbine_pos = 1
		elseif RAT_pos == 0 then
			A333_ram_air_turbine_pos = 0
		end
	end
end

function A333_green_elec_hyd_pump_onCMDhandler(phase, duration)
	if phase == 0 then
		A333_elec_pump_green_on_pos = 1
		if A333_elec_pump_green_tog_pos >= 1 then
			simCMD_elec_hyd_green:once()
		elseif A333_elec_pump_green_tog_pos == 0 then
		end
	elseif phase == 2 then
		A333_elec_pump_green_on_pos = 0
	end
end

function A333_blue_elec_hyd_pump_onCMDhandler(phase, duration)
	if phase == 0 then
		A333_elec_pump_blue_on_pos = 1
		if A333_elec_pump_blue_tog_pos >= 1 then
			simCMD_elec_hyd_blue:once()
		elseif A333_elec_pump_blue_tog_pos == 0 then
		end
	elseif phase == 2 then
		A333_elec_pump_blue_on_pos = 0
	end
end

function A333_yellow_elec_hyd_pump_onCMDhandler(phase, duration)
	if phase == 0 then
		A333_elec_pump_yellow_on_pos = 1
		if A333_elec_pump_yellow_tog_pos >= 1 then
			simCMD_elec_hyd_yellow:once()
		elseif A333_elec_pump_yellow_tog_pos == 0 then
		end
	elseif phase == 2 then
		A333_elec_pump_yellow_on_pos = 0
	end
end

function A333_green_elec_hyd_pump_togCMDhandler(phase, duration)
	if phase == 0 then
		if A333_elec_pump_green_tog_pos == 0 then
			A333_elec_pump_green_tog_pos = 1.2
			green_hyd_pump_tog_pos = 1
		elseif A333_elec_pump_green_tog_pos == 1 then
			simCMD_elec_hyd_green_off:once()
			A333_elec_pump_green_tog_pos = 1.2
			green_hyd_pump_tog_pos = 0
		end
	elseif phase == 2 then
		if green_hyd_pump_tog_pos == 1 then
			A333_elec_pump_green_tog_pos = 1
		elseif green_hyd_pump_tog_pos == 0 then
			A333_elec_pump_green_tog_pos = 0
		end
	end
end

function A333_blue_elec_hyd_pump_togCMDhandler(phase, duration)
	if phase == 0 then A333_blue_pump_press_ok = A333DR_blue_pump_guard_pos >= 0.8 end
	if not A333_blue_pump_press_ok then return end							-- guarded: needs the guard open
	if phase == 0 then
		if A333_elec_pump_blue_tog_pos == 0 then
			A333_elec_pump_blue_tog_pos = 1.2
			blue_hyd_pump_tog_pos = 1
		elseif A333_elec_pump_blue_tog_pos == 1 then
			simCMD_elec_hyd_blue_off:once()
			A333_elec_pump_blue_tog_pos = 1.2
			blue_hyd_pump_tog_pos = 0
		end
	elseif phase == 2 then
		if blue_hyd_pump_tog_pos == 1 then
			A333_elec_pump_blue_tog_pos = 1
		elseif blue_hyd_pump_tog_pos == 0 then
			A333_elec_pump_blue_tog_pos = 0
		end
	end
end

function A333_yellow_elec_hyd_pump_togCMDhandler(phase, duration)
	if phase == 0 then
		if A333_elec_pump_yellow_tog_pos == 0 then
			A333_elec_pump_yellow_tog_pos = 1.2
			yellow_hyd_pump_tog_pos = 1
		elseif A333_elec_pump_yellow_tog_pos == 1 then
			simCMD_elec_hyd_yellow_off:once()
			A333_elec_pump_yellow_tog_pos = 1.2
			yellow_hyd_pump_tog_pos = 0
		end
	elseif phase == 2 then
		if yellow_hyd_pump_tog_pos == 1 then
			A333_elec_pump_yellow_tog_pos = 1
		elseif yellow_hyd_pump_tog_pos == 0 then
			A333_elec_pump_yellow_tog_pos = 0
		end
	end
end

-- GPWS

function A333_gpws_terr_toggleCMDhandler(phase, duration)
	if phase == 0 then
		if A333_gpws_terr_tog_pos == 0 then
			A333_gpws_terr_tog_pos = 1.2
			A333_gpws_terr_status = 1
		elseif A333_gpws_terr_tog_pos == 1 then
			A333_gpws_terr_tog_pos = 1.2
			A333_gpws_terr_status = 0
		end
	elseif phase == 2 then
		if A333_gpws_terr_status == 1 then
			A333_gpws_terr_tog_pos = 1
		elseif A333_gpws_terr_status == 0 then
			A333_gpws_terr_tog_pos = 0
		end
	end
end

function A333_gpws_sys_toggleCMDhandler(phase, duration)
	if phase == 0 then
		if A333_gpws_sys_tog_pos == 0 then
			A333_gpws_sys_tog_pos = 1.2
			A333_gpws_sys_status = 1
		elseif A333_gpws_sys_tog_pos == 1 then
			A333_gpws_sys_tog_pos = 1.2
			A333_gpws_sys_status = 0
		end
	elseif phase == 2 then
		if A333_gpws_sys_status == 1 then
			A333_gpws_sys_tog_pos = 1
		elseif A333_gpws_sys_status == 0 then
			A333_gpws_sys_tog_pos = 0
		end
	end
end

function A333_gpws_GS_toggleCMDhandler(phase, duration)
	if phase == 0 then
		if A333_gpws_GS_tog_pos == 0 then
			A333_gpws_GS_tog_pos = 1.2
			A333_gpws_GS_status = 1
		elseif A333_gpws_GS_tog_pos == 1 then
			A333_gpws_GS_tog_pos = 1.2
			A333_gpws_GS_status = 0
		end
	elseif phase == 2 then
		if A333_gpws_GS_status == 1 then
			A333_gpws_GS_tog_pos = 1
		elseif A333_gpws_GS_status == 0 then
			A333_gpws_GS_tog_pos = 0
		end
	end
end

function A333_gpws_ldg3_toggleCMDhandler(phase, duration)
	if phase == 0 then
		A333_gpws_ldg3_status = 1 - A333_gpws_ldg3_status
		A333_gpws_ldg3_tog_pos = 1.2
	elseif phase == 2 then
		A333_gpws_ldg3_tog_pos = A333_gpws_ldg3_status
	end
end

function A333_gpws_flap_toggleCMDhandler(phase, duration)
	if phase == 0 then
		if A333_gpws_flap_tog_pos == 0 then
			A333_gpws_flap_tog_pos = 1.2
			A333_gpws_flap_status = 1
		elseif A333_gpws_flap_tog_pos == 1 then
			A333_gpws_flap_tog_pos = 1.2
			A333_gpws_flap_status = 0
		end
	elseif phase == 2 then
		if A333_gpws_flap_status == 1 then
			A333_gpws_flap_tog_pos = 1
		elseif A333_gpws_flap_status == 0 then
			A333_gpws_flap_tog_pos = 0
		end
	end
end

function A333_call_mech_pushCMDhandler(phase, duration)
	if phase == 0 then
		A333_call_mech_pos = 1
	elseif phase == 2 then
		A333_call_mech_pos = 0
	end
end

function A333_call_flight_rest_pushCMDhandler(phase, duration)
	if phase == 0 then
		A333_call_flt_rest_pos = 1
	elseif phase == 2 then
		A333_call_flt_rest_pos = 0
	end
end

function A333_call_cabin_rest_pushCMDhandler(phase, duration)
	if phase == 0 then
		A333_call_cab_rest_pos = 1
	elseif phase == 2 then
		A333_call_cab_rest_pos = 0
	end
end

function A333_call_ALL_pushCMDhandler(phase, duration)
	if phase == 0 then
		A333_call_all_pos = 1
	elseif phase == 2 then
		A333_call_all_pos = 0
	end
end

function A333_call_purser_pushCMDhandler(phase, duration)
	if phase == 0 then
		A333_call_purs_pos = 1
	elseif phase == 2 then
		A333_call_purs_pos = 0
	end
end

function A333_call_fwd_pushCMDhandler(phase, duration)
	if phase == 0 then
		A333_call_fwd_pos = 1
	elseif phase == 2 then
		A333_call_fwd_pos = 0
	end
end

function A333_call_mid_pushCMDhandler(phase, duration)
	if phase == 0 then
		A333_call_mid_pos = 1
	elseif phase == 2 then
		A333_call_mid_pos = 0
	end
end

function A333_call_exit_pushCMDhandler(phase, duration)
	if phase == 0 then
		A333_call_exit_pos = 1
	elseif phase == 2 then
		A333_call_exit_pos = 0
	end
end

function A333_call_aft_pushCMDhandler(phase, duration)
	if phase == 0 then
		A333_call_aft_pos = 1
	elseif phase == 2 then
		A333_call_aft_pos = 0
	end
end

function A333_call_emer_guard_toggleCMDhandler(phase, duration)
	if phase == 0 then A333DR_call_emer_guard = 1 - A333DR_call_emer_guard end
end

-- EMER CALL (guarded): ON flashes ON and CALL until pressed again
function A333_call_emergency_toggleCMDhandler(phase, duration)
	if phase == 0 then A333_call_emer_press_ok = A333DR_call_emer_guard_pos >= 0.8 end
	if not A333_call_emer_press_ok then return end
	if phase == 0 then
		if A333_call_emergency_tog_pos == 0 then
			A333_call_emergency_tog_pos = 1.2
			emergency_call_switch_pos = 1
		elseif A333_call_emergency_tog_pos == 1 then
			A333_call_emergency_tog_pos = 1.2
			emergency_call_switch_pos = 0
		end
	elseif phase == 2 then
		if emergency_call_switch_pos == 1 then
			A333_call_emergency_tog_pos = 1
		elseif emergency_call_switch_pos == 0 then
			A333_call_emergency_tog_pos = 0
		end
	end
end

-- MISC

function A333_rain_rplnt_spray(side)
	local engines = simDR_engine1_running == 1 or simDR_engine2_running == 1
	if simDR_gear_on_ground == 1 and not engines then return end
	A333_rain_rplnt_left[side] = A333_RAIN_RPLNT_TIME
end

function A333_rain_repellent_capt_pushCMDhandler(phase, duration)
	if phase == 0 then
		A333_rain_repellent_capt_pos = 1
		A333_rain_rplnt_spray(1)
	elseif phase == 2 then
		A333_rain_repellent_capt_pos = 0
	end
end

function A333_rain_repellent_fo_pushCMDhandler(phase, duration)
	if phase == 0 then
		A333_rain_repellent_fo_pos = 1
		A333_rain_rplnt_spray(2)
	elseif phase == 2 then
		A333_rain_repellent_fo_pos = 0
	end
end

function A333_rain_rplnt()
	for s = 1, 2 do
		A333_rain_rplnt_left[s] = math.max(0, A333_rain_rplnt_left[s] - SIM_PERIOD)
		simDR_rain_repellent[s - 1] = A333_rain_rplnt_left[s] > 0 and 1 or 0
	end
end

function A333_foot_warmer_capt_upCMDhandler(phase, duration)
	if phase == 0 then
		if A333_foot_warmer_capt_pos == 0 then
			A333_foot_warmer_capt_pos = 1
		end
	end
end

function A333_foot_warmer_capt_dnCMDhandler(phase, duration)
	if phase == 0 then
		if A333_foot_warmer_capt_pos == 1 then
			A333_foot_warmer_capt_pos = 0
		end
	end
end

function A333_foot_warmer_fo_upCMDhandler(phase, duration)
	if phase == 0 then
		if A333_foot_warmer_fo_pos == 0 then
			A333_foot_warmer_fo_pos = 1
		end
	end
end

function A333_foot_warmer_fo_dnCMDhandler(phase, duration)
	if phase == 0 then
		if A333_foot_warmer_fo_pos == 1 then
			A333_foot_warmer_fo_pos = 0
		end
	end
end

function A333_oxy_mask_guard_toggleCMDhandler(phase, duration)
	if phase == 0 then A333DR_oxy_mask_guard = 1 - A333DR_oxy_mask_guard end
end

-- MASK MAN ON (guarded): drops the passenger masks
function A333_oxy_mask_man_onCMDhandler(phase, duration)
	if phase == 0 and A333DR_oxy_mask_guard_pos > 0.8 then
		simCMD_pax_oxy_drop:once()
		A333_pax_oxy_pos = 1
	elseif phase == 2 then
		A333_pax_oxy_pos = 0
	end
end

-- OXYGEN TMR RESET (maintenance panel, A320): momentary pushbutton; pushed, it resets the passenger oxygen
-- control circuit after the system has operated: the PASSENGER SYS ON light goes off
function A333_oxy_reset_togCMDhandler(phase, duration)
	if phase == 0 then
		A333_pax_oxy_reset_pos = 1
		pax_oxy_reset_pos = 1
		simDR_pax_oxy_fail = 0
	elseif phase == 2 then
		A333_pax_oxy_reset_pos = 0
		pax_oxy_reset_pos = 0
	end
end

function A333_pax_sys_togCMDhandler(phase, duration)
	if phase == 0 then
		if A333_pax_sys_pos == 0 then
			A333_pax_sys_pos = 1.2
			pax_sys_pos = 1
		elseif A333_pax_sys_pos == 1 then
			A333_pax_sys_pos = 1.2
			pax_sys_pos = 0
		end
	elseif phase == 2 then
		if pax_sys_pos == 1 then
			A333_pax_sys_pos = 1
		elseif pax_sys_pos == 0 then
			A333_pax_sys_pos = 0
		end
	end
end

function A333_pax_satcom_togCMDhandler(phase, duration)
	if phase == 0 then
		if A333_pax_satcom_pos == 0 then
			A333_pax_satcom_pos = 1.2
			pax_satcom_pos = 1
		elseif A333_pax_satcom_pos == 1 then
			A333_pax_satcom_pos = 1.2
			pax_satcom_pos = 0
		end
	elseif phase == 2 then
		if pax_satcom_pos == 1 then
			A333_pax_satcom_pos = 1
		elseif pax_satcom_pos == 0 then
			A333_pax_satcom_pos = 0
		end
	end
end

function A333_pax_IFEC_togCMDhandler(phase, duration)
	if phase == 0 then
		if A333_pax_IFEC_pos == 0 then
			A333_pax_IFEC_pos = 1.2
			pax_IFEC_pos = 1
		elseif A333_pax_IFEC_pos == 1 then
			A333_pax_IFEC_pos = 1.2
			pax_IFEC_pos = 0
		end
	elseif phase == 2 then
		if pax_IFEC_pos == 1 then
			A333_pax_IFEC_pos = 1
		elseif pax_IFEC_pos == 0 then
			A333_pax_IFEC_pos = 0
		end
	end
end

function A333_cabin_fan_togCMDhandler(phase, duration)
	if phase == 0 then
		if A333_cabin_fan_pos == 0 then
			A333_cabin_fan_pos = 1.2
			simDR_cabin_fan_mode = 2
		elseif A333_cabin_fan_pos == 1 then
			A333_cabin_fan_pos = 1.2
			simDR_cabin_fan_mode = 0
		end
	elseif phase == 2 then
		if simDR_cabin_fan_mode == 2 then
			A333_cabin_fan_pos = 1
		elseif simDR_cabin_fan_mode == 0 then
			A333_cabin_fan_pos = 0
		end
	end
end


-- AIR CONDITIONING CARGO

function A333_cargo_cond_fwd_isol_valve_posCMDhandler(phase, duration)
	if phase == 0 then
		if A333_cargo_cond_fwd_isol_valve_pos == 0 then
			A333_cargo_cond_fwd_isol_valve_pos = 1.2
			cargo_fwd_isol_valve_pos = 1
		elseif A333_cargo_cond_fwd_isol_valve_pos == 1 then
			A333_cargo_cond_fwd_isol_valve_pos = 1.2
			cargo_fwd_isol_valve_pos = 0
		end
	elseif phase == 2 then
		if cargo_fwd_isol_valve_pos == 1 then
			A333_cargo_cond_fwd_isol_valve_pos = 1
		elseif cargo_fwd_isol_valve_pos == 0 then
			A333_cargo_cond_fwd_isol_valve_pos = 0
		end
	end
end

function A333_cargo_cond_bulk_isol_valve_posCMDhandler(phase, duration)
	if phase == 0 then
		if A333_cargo_cond_bulk_isol_valve_pos == 0 then
			A333_cargo_cond_bulk_isol_valve_pos = 1.2
			cargo_bulk_isol_valve_pos = 1
		elseif A333_cargo_cond_bulk_isol_valve_pos == 1 then
			A333_cargo_cond_bulk_isol_valve_pos = 1.2
			cargo_bulk_isol_valve_pos = 0
		end
	elseif phase == 2 then
		if cargo_bulk_isol_valve_pos == 1 then
			A333_cargo_cond_bulk_isol_valve_pos = 1
		elseif cargo_bulk_isol_valve_pos == 0 then
			A333_cargo_cond_bulk_isol_valve_pos = 0
		end
	end
end

function A333_cargo_cond_hot_air_posCMDhandler(phase, duration)
	if phase == 0 then
		if A333_cargo_cond_hot_air_pos == 0 then
			A333_cargo_cond_hot_air_pos = 1.2
			cargo_hot_air_pos = 1
		elseif A333_cargo_cond_hot_air_pos == 1 then
			A333_cargo_cond_hot_air_pos = 1.2
			cargo_hot_air_pos = 0
		end
	elseif phase == 2 then
		if cargo_hot_air_pos == 1 then
			A333_cargo_cond_hot_air_pos = 1
		elseif cargo_hot_air_pos == 0 then
			A333_cargo_cond_hot_air_pos = 0
		end
	end
end

function A333_cargo_cond_cooling_knob_leftCMDhandler(phase, duration)
	if phase == 0 then
		if A333_cargo_cond_cooling_knob_pos == 2 then
			A333_cargo_cond_cooling_knob_pos = 1
		elseif A333_cargo_cond_cooling_knob_pos == 1 then
			A333_cargo_cond_cooling_knob_pos = 0
		end
	end
end

function A333_cargo_cond_cooling_knob_rightCMDhandler(phase, duration)
	if phase == 0 then
		if A333_cargo_cond_cooling_knob_pos == 0 then
			A333_cargo_cond_cooling_knob_pos = 1
		elseif A333_cargo_cond_cooling_knob_pos == 1 then
			A333_cargo_cond_cooling_knob_pos = 2
		end
	end
end

-- CVR

-- CVR ERASE: held for 2 s on the ground with the parking brake set erases the CVR
function A333_rcdr_cvr_erase_pushCMDhandler(phase, duration)
	if phase == 0 then
		A333_cvr_erase_pos = 1
	elseif phase == 1 then
		if duration >= 2 and A333_rcdr_ground_test_ok() then A333DR_rcdr_cvr_erased = 1 end
	elseif phase == 2 then
		A333_cvr_erase_pos = 0
	end
end

-- CVR TEST: held, on the ground with the parking brake set and the recorders energized: test tone
function A333_rcdr_cvr_test_pushCMDhandler(phase, duration)
	if phase == 0 then
		A333_cvr_test_pos = 1
		A333_rcdr.test_held = true
	elseif phase == 2 then
		A333_cvr_test_pos = 0
		A333_rcdr.test_held = false
	end
end

function A333_rcdr_ground_test_ok()
	return simDR_gear_on_ground == 1 and simDR_parking_brake > 0.5 and A333DR_rcdr_energized == 1
end

-- GND CTL: alternate action. ON (light ON): the recorders are energized on the ground too
function A333_rcdr_ground_control_pushCMDhandler(phase, duration)
	if phase == 0 then
		A333_rcdr.gnd_ctl = not A333_rcdr.gnd_ctl
		A333_flight_recorder_ground_pos = 1.2
	elseif phase == 2 then
		A333_flight_recorder_ground_pos = A333_rcdr.gnd_ctl and 1 or 0
	end
end

-- GEAR

-- A320 GRAVITY GEAR EXTN crank (aft pedestal). A click on the red arm pulls the handle up (it folds up about the
-- forward end of the arm); then the handle is dragged round (cockpit_3d/a320_cockpit.obj drag-rotate on grav_crank_turns) 3 turns
-- clockwise and the gear free-falls (X-Plane's emergency extension). Turned back to 0 the hydraulics are
-- reconnected, and a click on the red arm folds the handle down. The gravity_extension_down / _up commands
-- (held) do the same for key bindings: about 1.5 s per turn.
-- X-Plane's landing_gear_emer_on only lets the gear down with the gear lever down; on the A320 the gear free-falls
-- after the 3 turns whatever the lever: the deploy ratio is driven here (nose 10 s, mains 8 s) and held down until
-- the crank is turned back.
A320_GRAV_T_HANDLE, A320_GRAV_T_TURN = 0.4, 1.5
A320_GRAV_T_FALL = {10, 8, 8}
-- XLua wraps global tables: every key keeps a value (reading a missing one recurses without end and stops the
-- script) and no table is stored in them (namespace_write fails on it), hence the three numbers
A320_grav = {dir = 0, extended = false, up_tar = 0, falling = false, dep1 = 0, dep2 = 0, dep3 = 0, err = false, door_init = false, act_set = false}
simDR_grav_gear_act_fail			= find_dataref("sim/operation/failures/rel_gear_act")
simDR_grav_green_press				= find_dataref("sim/cockpit2/hydraulics/indicators/hydraulic_pressure_1")
-- gear doors (Fuselage.obj): the deploy ratio, but held at the doors-open point (nose 0.25, mains 0.2) while the
-- gravity extension is selected: no hydraulics to close them; they close in about 1 s after the reset
A320_gear_door						= create_dataref("laminar/A333/gear/door_ratio", "array[3]")
simDR_grav_nose_deploy				= find_dataref("sim/flightmodel2/gear/deploy_ratio[0]")
simDR_grav_gear_dep0				= find_dataref("sim/aircraft/parts/acf_gear_deploy[0]")
simDR_grav_gear_dep1				= find_dataref("sim/aircraft/parts/acf_gear_deploy[1]")
simDR_grav_gear_dep2				= find_dataref("sim/aircraft/parts/acf_gear_deploy[2]")

local function A320_grav_free_fall(g)
	if not g.falling then
		g.falling = true
		g.dep1, g.dep2, g.dep3 = simDR_grav_gear_dep0, simDR_grav_gear_dep1, simDR_grav_gear_dep2
	end
	g.dep1 = math.min(1, g.dep1 + SIM_PERIOD / A320_GRAV_T_FALL[1])
	g.dep2 = math.min(1, g.dep2 + SIM_PERIOD / A320_GRAV_T_FALL[2])
	g.dep3 = math.min(1, g.dep3 + SIM_PERIOD / A320_GRAV_T_FALL[3])
	simDR_grav_gear_dep0 = g.dep1
	simDR_grav_gear_dep1 = g.dep2
	simDR_grav_gear_dep2 = g.dep3
end

function A333_ldg_grav_extn_upCMDhandler(phase, duration)
	if phase == 2 then A320_grav.dir = 0 else A320_grav.dir = -1 end
end

function A333_ldg_grav_extn_dnCMDhandler(phase, duration)
	if phase == 2 then A320_grav.dir = 0 else A320_grav.dir = 1 end
end

function A320_grav_handle_unfold_CMDhandler(phase, duration)
	if phase == 0 then A320_grav.up_tar = 1 end
end

function A320_grav_handle_fold_CMDhandler(phase, duration)
	if phase == 0 and A320_grav_crank_turns <= 0.001 then A320_grav.up_tar = 0 end
end

function A320_gear_gravity_crank()
	local g = A320_grav
	if g.dir > 0 then
		if A320_grav_handle_up < 1 then g.up_tar = 1
		else A320_grav_crank_turns = A320_grav_crank_turns + SIM_PERIOD / A320_GRAV_T_TURN end
	elseif g.dir < 0 then
		if A320_grav_crank_turns > 0 then A320_grav_crank_turns = A320_grav_crank_turns - SIM_PERIOD / A320_GRAV_T_TURN
		else g.up_tar = 0 end
	end
	local step = SIM_PERIOD / A320_GRAV_T_HANDLE
	if g.up_tar > A320_grav_handle_up then A320_grav_handle_up = math.min(1, A320_grav_handle_up + step)
	elseif g.up_tar < A320_grav_handle_up then A320_grav_handle_up = math.max(0, A320_grav_handle_up - step) end
	-- the crank turns only with the handle up (the drag writes the turns directly)
	if A320_grav_handle_up < 1 then A320_grav_crank_turns = 0 end
	A320_grav_crank_turns = math.max(0, math.min(3, A320_grav_crank_turns))
	if A320_grav_crank_turns >= 2.98 and not g.extended then
		g.extended = true
		simCMD_ldg_gear_emer_on:once()
	elseif A320_grav_crank_turns <= 0.02 and g.extended then
		g.extended = false
		simCMD_ldg_gear_emer_off:once()
	end
	-- free fall
	if g.extended then
		-- protected: an error here must not stop the rest of A333_ALL_switches
		local ok, err = pcall(A320_grav_free_fall, g)
		if not ok and not g.err then g.err = true; print("A320 gravity gear free fall: " .. tostring(err)) end
	else
		g.falling = false
	end
	-- the gear is moved by the green system: X-Plane moved it without any pressure. With the gravity extension
	-- selected (hydraulics isolated) or green below 1500 psi the gear cannot move hydraulically: X-Plane's gear
	-- actuator failure, the lever stays free; only a failure set here is cleared
	-- (and on the ground with the lever up, e.g. left up after a gravity extension and the crank turned back: the
	-- LGCIU does not retract the gear with weight on the wheels)
	local gear_hyd_off = g.extended or simDR_grav_green_press < 1500
		or (simDR_gear_handle_down == 0 and A333_gear_lever_locked_down())
	if gear_hyd_off and simDR_grav_gear_act_fail ~= 6 then
		simDR_grav_gear_act_fail = 6
		g.act_set = true
	elseif not gear_hyd_off and g.act_set then
		simDR_grav_gear_act_fail = 0
		g.act_set = false
	end
	local dep = {simDR_grav_nose_deploy, simDR_main_gear_L_deploy, simDR_main_gear_R_deploy}
	local open = {0.25, 0.2, 0.2}
	for i = 1, 3 do
		local tgt = g.extended and math.min(dep[i], open[i]) or dep[i]
		local cur = A320_gear_door[i - 1]
		if not g.door_init then cur = tgt end
		A320_gear_door[i - 1] = cur + math.max(-SIM_PERIOD, math.min(SIM_PERIOD, tgt - cur))
	end
	g.door_init = true
	A320_grav_extended = g.extended and 1 or 0
	A320_grav_click = math.floor(A320_grav_crank_turns * 4)
	A333_gear_gravity_extension_pos = g.extended and -1 or 0
end

function A333_gear_brake_fan_togCMDhandler(phase, duration)
	if phase == 0 then
		if A333_brake_fan_pos == 0 then
			A333_brake_fan_pos = 1.2
			brake_fan_request = 1
		elseif A333_brake_fan_pos == 1 then
			A333_brake_fan_pos = 1.2
			brake_fan_request = 0
		end
	elseif phase == 2 then
		if brake_fan_request == 1 then
			A333_brake_fan_pos = 1
		elseif brake_fan_request == 0 then
			A333_brake_fan_pos = 0
		end
	end
end

-- ADIRS

function A333_adirs_ir1_toggleCMDhandler(phase, duration)
	if phase == 0 then
		if A333_adirs_ir1_pos == 0 then
			A333_adirs_ir1_pos = 1.2
			A333_adirs_ir1_mode = 1
		elseif A333_adirs_ir1_pos == 1 then
			A333_adirs_ir1_pos = 1.2
			A333_adirs_ir1_mode = 0
			A333_ahars1_starting = 0
		end
	elseif phase == 2 then
		if A333_adirs_ir1_mode == 1 then
			A333_adirs_ir1_pos = 1
			A333_ir1_trigger = 1
		elseif A333_adirs_ir1_mode == 0 then
			A333_adirs_ir1_pos = 0
			A333_ir1_trigger = 2
		end
	end
end

function A333_adirs_ir3_toggleCMDhandler(phase, duration)
	if phase == 0 then
		if A333_adirs_ir3_pos == 0 then
			A333_adirs_ir3_pos = 1.2
			A333_adirs_ir3_mode = 1
		elseif A333_adirs_ir3_pos == 1 then
			A333_adirs_ir3_pos = 1.2
			A333_adirs_ir3_mode = 0
		end
	elseif phase == 2 then
		if A333_adirs_ir3_mode == 1 then
			A333_adirs_ir3_pos = 1
		elseif A333_adirs_ir3_mode == 0 then
			A333_adirs_ir3_pos = 0
		end
	end
end

function A333_adirs_ir2_toggleCMDhandler(phase, duration)
	if phase == 0 then
		if A333_adirs_ir2_pos == 0 then
			A333_adirs_ir2_pos = 1.2
			A333_adirs_ir2_mode = 1
		elseif A333_adirs_ir2_pos == 1 then
			A333_adirs_ir2_pos = 1.2
			A333_adirs_ir2_mode = 0
			A333_ahars2_starting = 0
		end
	elseif phase == 2 then
		if A333_adirs_ir2_mode == 1 then
			A333_adirs_ir2_pos = 1
			A333_ir2_trigger = 1
		elseif A333_adirs_ir2_mode == 0 then
			A333_adirs_ir2_pos = 0
			A333_ir2_trigger = 2
		end
	end
end

function A333_adirs_adr1_toggleCMDhandler(phase, duration)
	if phase == 0 then
		if A333_adirs_adr1_pos == 0 then
			A333_adirs_adr1_pos = 1.2
			A333_adirs_adr1_mode = 1
		elseif A333_adirs_adr1_pos == 1 then
			A333_adirs_adr1_pos = 1.2
			A333_adirs_adr1_mode = 0
		end
	elseif phase == 2 then
		if A333_adirs_adr1_mode == 1 then
			A333_adirs_adr1_pos = 1
		elseif A333_adirs_adr1_mode == 0 then
			A333_adirs_adr1_pos = 0
		end
	end
end

function A333_adirs_adr3_toggleCMDhandler(phase, duration)
	if phase == 0 then
		if A333_adirs_adr3_pos == 0 then
			A333_adirs_adr3_pos = 1.2
			A333_adirs_adr3_mode = 1
		elseif A333_adirs_adr3_pos == 1 then
			A333_adirs_adr3_pos = 1.2
			A333_adirs_adr3_mode = 0
		end
	elseif phase == 2 then
		if A333_adirs_adr3_mode == 1 then
			A333_adirs_adr3_pos = 1
		elseif A333_adirs_adr3_mode == 0 then
			A333_adirs_adr3_pos = 0
		end
	end
end


function A333_adirs_adr2_toggleCMDhandler(phase, duration)
	if phase == 0 then
		if A333_adirs_adr2_pos == 0 then
			A333_adirs_adr2_pos = 1.2
			A333_adirs_adr2_mode = 1
		elseif A333_adirs_adr2_pos == 1 then
			A333_adirs_adr2_pos = 1.2
			A333_adirs_adr2_mode = 0
		end
	elseif phase == 2 then
		if A333_adirs_adr2_mode == 1 then
			A333_adirs_adr2_pos = 1
		elseif A333_adirs_adr2_mode == 0 then
			A333_adirs_adr2_pos = 0
		end
	end
end


function A333_adirs_ir1_knob_leftCMDhandler(phase, duration)
	if phase == 0 then
		if A333_adirs_ir1_knob == 2 then
			A333_adirs_ir1_knob = 1
		elseif A333_adirs_ir1_knob == 1 then
			A333_adirs_ir1_knob = 0
			A333_ahars1_starting = 0
		end
	elseif phase == 2 then
		if A333_adirs_ir1_knob == 0 then
			A333_ir1_trigger = 2
		elseif A333_adirs_ir1_knob ~= 0 then
			A333_ir1_trigger = 1
		end
	end
end

function A333_adirs_ir1_knob_rightCMDhandler(phase, duration)
	if phase == 0 then
		if A333_adirs_ir1_knob == 0 then
			A333_adirs_ir1_knob = 1
		elseif A333_adirs_ir1_knob == 1 then
			A333_adirs_ir1_knob = 2
		end
	elseif phase == 2 then
		if A333_adirs_ir1_knob == 0 then
			A333_ir1_trigger = 2
		elseif A333_adirs_ir1_knob ~= 0 then
			A333_ir1_trigger = 1
		end
	end
end

function A333_adirs_ir3_knob_leftCMDhandler(phase, duration)
	if phase == 0 then
		if A333_adirs_ir3_knob == 2 then
			A333_adirs_ir3_knob = 1
		elseif A333_adirs_ir3_knob == 1 then
			A333_adirs_ir3_knob = 0
		end
	end
end

function A333_adirs_ir3_knob_rightCMDhandler(phase, duration)
	if phase == 0 then
		if A333_adirs_ir3_knob == 0 then
			A333_adirs_ir3_knob = 1
		elseif A333_adirs_ir3_knob == 1 then
			A333_adirs_ir3_knob = 2
		end
	end
end

function A333_adirs_ir2_knob_leftCMDhandler(phase, duration)
	if phase == 0 then
		if A333_adirs_ir2_knob == 2 then
			A333_adirs_ir2_knob = 1
		elseif A333_adirs_ir2_knob == 1 then
			A333_adirs_ir2_knob = 0
			A333_ahars2_starting = 0
		end
	elseif phase == 2 then
		if A333_adirs_ir2_knob == 0 then
			A333_ir2_trigger = 2
		elseif A333_adirs_ir2_knob ~= 0 then
			A333_ir2_trigger = 1
		end
	end
end

function A333_adirs_ir2_knob_rightCMDhandler(phase, duration)
	if phase == 0 then
		if A333_adirs_ir2_knob == 0 then
			A333_adirs_ir2_knob = 1
		elseif A333_adirs_ir2_knob == 1 then
			A333_adirs_ir2_knob = 2
		end
	elseif phase == 2 then
		if A333_adirs_ir2_knob == 0 then
			A333_ir2_trigger = 2
		elseif A333_adirs_ir2_knob ~= 0 then
			A333_ir2_trigger = 1
		end
	end
end

-- FLIGHT CONTROL COMPUTERS

function A333_fcc_prim1_toggleCMDhandler(phase, duration)
	if phase == 0 then
		if A333_prim1_pos == 0 then
			A333_prim1_pos = 1.2
			fcc_prim1 = 1
		elseif A333_prim1_pos == 1 then
			A333_prim1_pos = 1.2
			fcc_prim1 = 0
		end
	elseif phase == 2 then
		if fcc_prim1 == 1 then
			A333_prim1_pos = 1
		elseif fcc_prim1 == 0 then
			A333_prim1_pos = 0
		end
	end
end

function A333_fcc_prim2_toggleCMDhandler(phase, duration)
	if phase == 0 then
		if A333_prim2_pos == 0 then
			A333_prim2_pos = 1.2
			fcc_prim2 = 1
		elseif A333_prim2_pos == 1 then
			A333_prim2_pos = 1.2
			fcc_prim2 = 0
		end
	elseif phase == 2 then
		if fcc_prim2 == 1 then
			A333_prim2_pos = 1
		elseif fcc_prim2 == 0 then
			A333_prim2_pos = 0
		end
	end
end

function A333_fcc_prim3_toggleCMDhandler(phase, duration)
	if phase == 0 then
		if A333_prim3_pos == 0 then
			A333_prim3_pos = 1.2
			fcc_prim3 = 1
		elseif A333_prim3_pos == 1 then
			A333_prim3_pos = 1.2
			fcc_prim3 = 0
		end
	elseif phase == 2 then
		if fcc_prim3 == 1 then
			A333_prim3_pos = 1
		elseif fcc_prim3 == 0 then
			A333_prim3_pos = 0
		end
	end
end

function A333_fcc_sec1_toggleCMDhandler(phase, duration)
	if phase == 0 then
		if A333_sec1_pos == 0 then
			A333_sec1_pos = 1.2
			fcc_sec1 = 1
		elseif A333_sec1_pos == 1 then
			A333_sec1_pos = 1.2
			fcc_sec1 = 0
		end
	elseif phase == 2 then
		if fcc_sec1 == 1 then
			A333_sec1_pos = 1
		elseif fcc_sec1 == 0 then
			A333_sec1_pos = 0
		end
	end
end

function A333_fcc_sec2_toggleCMDhandler(phase, duration)
	if phase == 0 then
		if A333_sec2_pos == 0 then
			A333_sec2_pos = 1.2
			fcc_sec2 = 1
		elseif A333_sec2_pos == 1 then
			A333_sec2_pos = 1.2
			fcc_sec2 = 0
		end
	elseif phase == 2 then
		if fcc_sec2 == 1 then
			A333_sec2_pos = 1
		elseif fcc_sec2 == 0 then
			A333_sec2_pos = 0
		end
	end
end

A333_fcc_sec3_state = 0
A333_fcc_elac1_state = 0

function A333_fcc_elac1_toggleCMDhandler(phase, duration)
	if phase == 0 then
		if A333_elac1_pos == 0 then
			A333_elac1_pos = 1.2
			A333_fcc_elac1_state = 1
		elseif A333_elac1_pos == 1 then
			A333_elac1_pos = 1.2
			A333_fcc_elac1_state = 0
		end
	elseif phase == 2 then
		if A333_fcc_elac1_state == 1 then
			A333_elac1_pos = 1
		elseif A333_fcc_elac1_state == 0 then
			A333_elac1_pos = 0
		end
	end
end

function A333_fcc_sec3_toggleCMDhandler(phase, duration)
	if phase == 0 then
		if A333_sec3_pos == 0 then
			A333_sec3_pos = 1.2
			A333_fcc_sec3_state = 1
		elseif A333_sec3_pos == 1 then
			A333_sec3_pos = 1.2
			A333_fcc_sec3_state = 0
		end
	elseif phase == 2 then
		if A333_fcc_sec3_state == 1 then
			A333_sec3_pos = 1
		elseif A333_fcc_sec3_state == 0 then
			A333_sec3_pos = 0
		end
	end
end



-- ECAM CONTROL PANEL

function A333_ecam_button_eng_CMDhandler(phase, duration)
	if phase == 0 then
		A333_ecam_button_eng_pos = 1
		if A333DR_ecp_pushbutton_process_step[1] == 0 then
			A333DR_ecp_pushbutton_process_step[1] = 1
		end
	elseif phase == 2 then
		A333_ecam_button_eng_pos = 0
	end
end

function A333_ecam_button_bleed_CMDhandler(phase, duration)
	if phase == 0 then
		A333_ecam_button_bleed_pos = 1
		if A333DR_ecp_pushbutton_process_step[2] == 0 then
			A333DR_ecp_pushbutton_process_step[2] = 1
		end
	elseif phase == 2 then
		A333_ecam_button_bleed_pos = 0
	end
end

function A333_ecam_button_press_CMDhandler(phase, duration)
	if phase == 0 then
		A333_ecam_button_press_pos = 1
		if A333DR_ecp_pushbutton_process_step[3] == 0 then
			A333DR_ecp_pushbutton_process_step[3] = 1
		end
	elseif phase == 2 then
		A333_ecam_button_press_pos = 0
	end
end

function A333_ecam_button_el_ac_CMDhandler(phase, duration)
	if phase == 0 then
		A333_ecam_button_el_ac_pos = 1
		if A333DR_ecp_pushbutton_process_step[4] == 0 then
			A333DR_ecp_pushbutton_process_step[4] = 1
		end
	elseif phase == 2 then
		A333_ecam_button_el_ac_pos = 0
	end
end

function A333_ecam_button_el_dc_CMDhandler(phase, duration)
	if phase == 0 then
		A333_ecam_button_el_dc_pos = 1
		if A333DR_ecp_pushbutton_process_step[5] == 0 then
			A333DR_ecp_pushbutton_process_step[5] = 1
		end
	elseif phase == 2 then
		A333_ecam_button_el_dc_pos = 0
	end
end

-- The A320 has one ELEC key and one ELEC page (AC and DC together): it calls the page, a second
-- press goes back to automatic.
function A333_ecam_button_elec_CMDhandler(phase, duration)
	if phase == 0 then
		A333_ecam_button_el_ac_pos = 1
		local systemPage = A333DR_ecp_sys_page_pushbutton_annun[4] == 1 and 5 or 4
		if A333DR_ecp_pushbutton_process_step[systemPage] == 0 then
			A333DR_ecp_pushbutton_process_step[systemPage] = 1
		end
	elseif phase == 2 then
		A333_ecam_button_el_ac_pos = 0
	end
end

function A333_ecam_button_hyd_CMDhandler(phase, duration)
	if phase == 0 then
		A333_ecam_button_hyd_pos = 1
		if A333DR_ecp_pushbutton_process_step[6] == 0 then
			A333DR_ecp_pushbutton_process_step[6] = 1
		end
	elseif phase == 2 then
		A333_ecam_button_hyd_pos = 0
	end
end

function A333_ecam_button_cbs_CMDhandler(phase, duration)
	if phase == 0 then
		A333_ecam_button_cbs_pos = 1
		if A333DR_ecp_pushbutton_process_step[7] == 0 then
			A333DR_ecp_pushbutton_process_step[7] = 1
		end
	elseif phase == 2 then
		A333_ecam_button_cbs_pos = 0
	end
end

function A333_ecam_button_apu_CMDhandler(phase, duration)
	if phase == 0 then
		A333_ecam_button_apu_pos = 1
		if A333DR_ecp_pushbutton_process_step[8] == 0 then
			A333DR_ecp_pushbutton_process_step[8] = 1
		end
	elseif phase == 2 then
		A333_ecam_button_apu_pos = 0
	end
end

function A333_ecam_button_cond_CMDhandler(phase, duration)
	if phase == 0 then
		A333_ecam_button_cond_pos = 1
		if A333DR_ecp_pushbutton_process_step[9] == 0 then
			A333DR_ecp_pushbutton_process_step[9] = 1
		end
	elseif phase == 2 then
		A333_ecam_button_cond_pos = 0
	end
end

function A333_ecam_button_door_CMDhandler(phase, duration)
	if phase == 0 then
		A333_ecam_button_door_pos = 1
		if A333DR_ecp_pushbutton_process_step[10] == 0 then
			A333DR_ecp_pushbutton_process_step[10] = 1
		end
	elseif phase == 2 then
		A333_ecam_button_door_pos = 0
	end
end

function A333_ecam_button_wheel_CMDhandler(phase, duration)
	if phase == 0 then
		A333_ecam_button_wheel_pos = 1
		if A333DR_ecp_pushbutton_process_step[11] == 0 then
			A333DR_ecp_pushbutton_process_step[11] = 1
		end
	elseif phase == 2 then
		A333_ecam_button_wheel_pos = 0
	end
end

function A333_ecam_button_f_ctl_CMDhandler(phase, duration)
	if phase == 0 then
		A333_ecam_button_f_ctl_pos = 1
		if A333DR_ecp_pushbutton_process_step[12] == 0 then
			A333DR_ecp_pushbutton_process_step[12] = 1
		end
	elseif phase == 2 then
		A333_ecam_button_f_ctl_pos = 0
	end
end

function A333_ecam_button_fuel_CMDhandler(phase, duration)
	if phase == 0 then
		A333_ecam_button_fuel_pos = 1
		if A333DR_ecp_pushbutton_process_step[13] == 0 then
			A333DR_ecp_pushbutton_process_step[13] = 1
		end
	elseif phase == 2 then
		A333_ecam_button_fuel_pos = 0
	end
end

function A333_ecam_button_all_CMDhandler(phase, duration)
	if phase == 0 then
		A333_ecam_button_all_pos = 1
		A333DR_ecp_pushbutton_process_step[14] = 0.5
	elseif phase == 2 then
		A333_ecam_button_all_pos = 0
		A333DR_ecp_pushbutton_process_step[14] = 0
	end
end

function A333_ecam_button_to_config_CMDhandler(phase, duration)
	if phase == 0 then
		A333_ecam_button_to_config_pos = 1
	elseif phase == 2 then
		A333_ecam_button_to_config_pos = 0
	end
end

function A333_ecam_button_clr_capt_CMDhandler(phase, duration)
	if phase == 0 then
		A333_ecam_button_clr_capt_pos = 1
		if A333DR_ecp_pushbutton_process_step[17] == 0 then
			A333DR_ecp_pushbutton_process_step[17] = 1
		end
	elseif phase == 2 then
		A333_ecam_button_clr_capt_pos = 0
	end
end

function A333_ecam_button_clr_fo_CMDhandler(phase, duration)
	if phase == 0 then
		A333_ecam_button_clr_fo_pos = 1
		if A333DR_ecp_pushbutton_process_step[20] == 0 then
			A333DR_ecp_pushbutton_process_step[20] = 1
		end
	elseif phase == 2 then
		A333_ecam_button_clr_fo_pos = 0
	end
end

function A333_ecam_button_sts_CMDhandler(phase, duration)
	if phase == 0 then
		A333_ecam_button_sts_pos = 1
		if A333DR_ecp_pushbutton_process_step[15] == 0 then
			A333DR_ecp_pushbutton_process_step[15] = 1
		end
	elseif phase == 2 then
		A333_ecam_button_sts_pos = 0
	end
end

function A333_ecam_button_rcl_CMDhandler(phase, duration)
	if phase == 0 then
		A333_ecam_button_rcl_pos = 1
		if A333DR_ecp_pushbutton_process_step[19] == 0 then
			A333DR_ecp_pushbutton_process_step[19] = 1
		end
	elseif phase == 2 then
		A333_ecam_button_rcl_pos = 0
	end
end

function A333_ecam_button_emer_cancel_CMDhandler(phase, duration)		-- TODO: NOT IMPLEMENTED
	if phase == 0 then
		A333_ecam_button_emer_cancel_pos = 1
	elseif phase == 2 then
		A333_ecam_button_emer_cancel_pos = 0
	end
end







-- EVAC

function A333_evac_guard_toggleCMDhandler(phase, duration)
	if phase == 0 then A333DR_evac_guard = 1 - A333DR_evac_guard end
end

function A333_evac_capt_purs_toggleCMDhandler(phase, duration)
	if phase == 0 then A333_evac_capt_purs_pos = 1 - A333_evac_capt_purs_pos end
end

-- EVAC COMMAND (guarded): ON sounds the horn and flashes EVAC; OFF stops both
function A333_evac_command_togCMDhandler(phase, duration)
	if phase == 0 then A333_evac_press_ok = A333DR_evac_guard_pos >= 0.8 end
	if not A333_evac_press_ok then return end
	if phase == 0 then
		if A333_evac_command_pos == 0 then
			A333_evac_command_pos = 1.2
			A333_evac_horn_on = 1
			evac_command_pos = 1
		elseif A333_evac_command_pos == 1 then
			A333_evac_command_pos = 1.2
			A333_evac_horn_on = 0
			evac_command_pos = 0
		end
	elseif phase == 2 then
		if evac_command_pos == 1 then
			A333_evac_command_pos = 1
		elseif evac_command_pos == 0 then
			A333_evac_command_pos = 0
		end
	end
end

function A333_evac_horn_off_pushCMDhandler(phase, duration)
	if phase == 0 then
		A333_evac_horn_off_pos = 1
		A333_evac_horn_on = 0
	elseif phase == 2 then
		A333_evac_horn_off_pos = 0
	end
end

function A333_evac_capt_purs_upCMDhandler(phase, duration)
	if phase == 0 then
		if A333_evac_capt_purs_pos == 0 then
			A333_evac_capt_purs_pos = 1
		end
	end
end

function A333_evac_capt_purs_dnCMDhandler(phase, duration)
	if phase == 0 then
		if A333_evac_capt_purs_pos == 1 then
			A333_evac_capt_purs_pos = 0
		end
	end
end

function A320_door_video_toggleCMDhandler(phase, duration)
	if phase == 0 then A320_door_video_off = 1 - A320_door_video_off end
end

function A320_door_video_sd_CMDhandler(phase, duration)
	if phase == 0 then
		A320_door_video_sel = not A320_door_video_sel
		A320_door_video_pb_pos = 1
	elseif phase == 2 then
		A320_door_video_pb_pos = 0
	end
end

function A320_aft_ovhd_lights()
	local test = A320DR_aft_ovhd_ann_lt == 2
	local pa = A320DR_pa_capt >= 0.5 or A320DR_pa_fo >= 0.5 or A320DR_pa_obs >= 0.5
	A320_annun_pa_in_use = ((test or pa) and 1 or 0) * A320DR_aft_ovhd_brt
	A320_annun_door_video_off = ((test or A320_door_video_off >= 0.5) and 1 or 0) * A320DR_aft_ovhd_brt
	A320_door_video_on = (A320_door_video_off < 0.5 and A320DR_cdss_dc > 0.5) and 1 or 0
	if not A320_door_video_sel then A320_door_video_sd = 0 elseif A320_door_video_on == 1 then A320_door_video_sd = 1 else A320_door_video_sd = 2 end
end

-- DITCHING is guarded (laminar/A333/buttons/ditching_guard_pos, no sound)
function A333_ditching_guard_toggleCMDhandler(phase, duration)
	if phase == 0 then A333DR_ditching_guard = 1 - A333DR_ditching_guard end
end
A333_ditching_press_ok = false

function A333_ditching_togCMDhandler(phase, duration)
	if phase == 0 then A333_ditching_press_ok = A333DR_ditching_guard_pos >= 0.8 end
	if not A333_ditching_press_ok then return end
	if phase == 0 then
		if A333_ditching_pos == 0 then
			A333_ditching_pos = 1.2
			A333_ditching_status = 1
		elseif A333_ditching_pos == 1 then
			A333_ditching_pos = 1.2
			A333_ditching_status = 0
		end
	elseif phase == 2 then
		if A333_ditching_status == 1 then
			A333_ditching_pos = 1
		elseif A333_ditching_status == 0 then
			A333_ditching_pos = 0
		end
	end
end

function A333_ventilation_blower_ovrd_togCMDhandler(phase, duration)
	if phase == 0 then
		A333_vent_blower_auto = A333_ventilation_blower_ovrd_pos < 0.5
		A333_ventilation_blower_ovrd_pos = 1.2
	elseif phase == 2 then
		A333_ventilation_blower_ovrd_pos = A333_vent_blower_auto and 1 or 0
	end
end
A333_vent_blower_auto = true

function A333_ventilation_extract_ovrd_togCMDhandler(phase, duration)
	if phase == 0 then
		if A333_ventilation_extract_ovrd_pos == 0 then
			A333_ventilation_extract_ovrd_pos = 1.2
			A333_ventilation_extract_status = 1
		elseif A333_ventilation_extract_ovrd_pos == 1 then
			A333_ventilation_extract_ovrd_pos = 1.2
			A333_ventilation_extract_status = 0
		end
	elseif phase == 2 then
		if A333_ventilation_extract_status == 1 then
			A333_ventilation_extract_ovrd_pos = 1
		elseif A333_ventilation_extract_status == 0 then
			A333_ventilation_extract_ovrd_pos = 0
		end
	end
end

-- BAROMETER

function A333_pull_std_capt_pushCMDhandler(phase, duration)
	if phase == 0 then
		A333_capt_pull_std_pos = -1
		A333_capt_baro_mode = 0
	elseif phase == 2 then
		A333_capt_pull_std_pos = 0
	end
end

function A333_pull_std_capt_pullCMDhandler(phase, duration)
	if phase == 0 then
		A333_capt_pull_std_pos = 1
		A333_capt_baro_mode = 1
	elseif phase == 2 then
		A333_capt_pull_std_pos = 0
	end
end

function A333_pull_std_fo_pushCMDhandler(phase, duration)
	if phase == 0 then
		A333_fo_pull_std_pos = -1
		A333_fo_baro_mode = 0
	elseif phase == 2 then
		A333_fo_pull_std_pos = 0
	end
end

function A333_pull_std_fo_pullCMDhandler(phase, duration)
	if phase == 0 then
		A333_fo_pull_std_pos = 1
		A333_fo_baro_mode = 1
	elseif phase == 2 then
		A333_fo_pull_std_pos = 0
	end
end

-- one click on the baro knob: pull for STD when on QNH, push back to QNH when on STD (as on the A320)
local capt_std_toggle_pull, fo_std_toggle_pull = true, true

function A333_baro_std_capt_toggleCMDhandler(phase, duration)
	if phase == 0 then capt_std_toggle_pull = (A333_capt_baro_mode == 0) end
	if capt_std_toggle_pull then A333_pull_std_capt_pullCMDhandler(phase, duration) else A333_pull_std_capt_pushCMDhandler(phase, duration) end
end

function A333_baro_std_fo_toggleCMDhandler(phase, duration)
	if phase == 0 then fo_std_toggle_pull = (A333_fo_baro_mode == 0) end
	if fo_std_toggle_pull then A333_pull_std_fo_pullCMDhandler(phase, duration) else A333_pull_std_fo_pushCMDhandler(phase, duration) end
end



function A333_capt_inHg_CMDhandler(phase, duration)
	if phase == 0 then
		A333_capt_baro_inHg_hPa_pos = 0
	end
end

function A333_capt_hPa_CMDhandler(phase, duration)
	if phase == 0 then
		A333_capt_baro_inHg_hPa_pos = 1
	end
end

function A333_fo_inHg_CMDhandler(phase, duration)
	if phase == 0 then
		A333_fo_baro_inHg_hPa_pos = 0
	end
end

function A333_fo_hPa_CMDhandler(phase, duration)
	if phase == 0 then
		A333_fo_baro_inHg_hPa_pos = 1
	end
end

function A333_capt_ils_bars_pushCMDhandler(phase, duration)
	if phase == 0 then
		A333_capt_ils_bars_pos = 1
		if A333_capt_ls_bars_status == 0 then
			A333_capt_ls_bars_status = 1
		elseif A333_capt_ls_bars_status == 1 then
			A333_capt_ls_bars_status = 0
		end
	elseif phase == 2 then
		A333_capt_ils_bars_pos = 0
	end
end

function A333_fo_ils_bars_pushCMDhandler(phase, duration)
	if phase == 0 then
		A333_fo_ils_bars_pos = 1
		if A333_fo_ls_bars_status == 0 then
			A333_fo_ls_bars_status = 1
		elseif A333_fo_ls_bars_status == 1 then
			A333_fo_ls_bars_status = 0
		end
	elseif phase == 2 then
		A333_fo_ils_bars_pos = 0
	end
end



-- Cabin keypad: one press is a routine access request (a chime in the cockpit, the crew unlocks the
-- door with UNLOCK); a second press within 2 s is the emergency code: chimes every 2 s, and with no
-- LOCK within 30 s the door unlocks for 5 s. The keypad is inhibited while access is denied.
function A333_cockpit_door_keypadCMDhandler(phase, duration)
	if phase ~= 0 or A320_cdls.deny > 0 then return end
	local now = A320_cdls.now
	if now - A320_cdls.last_key < 2 and A320_cdls.emergency == 0 then
		A320_cdls.emergency = A320_CDLS_EMER_DELAY
	else
		A320_cdls.chime = 1
	end
	A320_cdls.last_key = now
end

-- THREE POSITION LIGHTING SWITCHES

function A333_capt_console_light_up_CMDhandler(phase, duration)
	if phase == 0 then
		if simDR_generic_brightness[10] == 0 then
			simDR_generic_brightness[10] = 0.5
		elseif simDR_generic_brightness[10] == 0.5 then
			simDR_generic_brightness[10] = 1
		end
	end
end

function A333_capt_console_light_dn_CMDhandler(phase, duration)
	if phase == 0 then
		if simDR_generic_brightness[10] == 1 then
			simDR_generic_brightness[10] = 0.5
		elseif simDR_generic_brightness[10] == 0.5 then
			simDR_generic_brightness[10] = 0
		end
	end
end

function A333_fo_console_light_up_CMDhandler(phase, duration)
	if phase == 0 then
		if simDR_generic_brightness[13] == 0 then
			simDR_generic_brightness[13] = 0.5
		elseif simDR_generic_brightness[13] == 0.5 then
			simDR_generic_brightness[13] = 1
		end
	end
end

function A333_fo_console_light_dn_CMDhandler(phase, duration)
	if phase == 0 then
		if simDR_generic_brightness[13] == 1 then
			simDR_generic_brightness[13] = 0.5
		elseif simDR_generic_brightness[13] == 0.5 then
			simDR_generic_brightness[13] = 0
		end
	end
end

function A333_taxi_light_up_CMDhandler(phase, duration)
	if phase == 0 then
		if simDR_landing_light_brightness[1] == 0 then
			simDR_landing_light_brightness[1] = 0.5
		elseif simDR_landing_light_brightness[1] == 0.5 then
			simDR_landing_light_brightness[1] = 1
		end
	end
end

function A333_landing_light_L_toggle_CMDhandler(phase, duration)
	if phase == 0 then
		simCMD_landing_L_tog:once()
	end
end

function A333_landing_light_R_toggle_CMDhandler(phase, duration)
	if phase == 0 then
		simCMD_landing_R_tog:once()
	end
end

function A333_taxi_light_dn_CMDhandler(phase, duration)
	if phase == 0 then
		if simDR_landing_light_brightness[1] == 1 then
			simDR_landing_light_brightness[1] = 0.5
		elseif simDR_landing_light_brightness[1] == 0.5 then
			simDR_landing_light_brightness[1] = 0
		end
	end
end


-- ENGINE MODE SELECTOR

function A333_eng_mode_left_CMDhandler(phase, duration)
	if phase == 0 then
		if A333DR_eng_mode_selector_pos == 1 then
			A333DR_eng_mode_selector_pos = 0
		elseif A333DR_eng_mode_selector_pos == 0 then
			A333DR_eng_mode_selector_pos = -1
		end
	end
end

function A333_eng_mode_right_CMDhandler(phase, duration)
	if phase == 0 then
		if A333DR_eng_mode_selector_pos == -1 then
			A333DR_eng_mode_selector_pos = 0
		elseif A333DR_eng_mode_selector_pos == 0 then
			A333DR_eng_mode_selector_pos = 1
		end
	end
end

-- PARKING BRAKE

function A333_parking_brake_left_CMDhandler(phase, duration)
	if phase == 0 then
		A333_switches_park_brake_pos_tar = 0
	end
end

function A333_parking_brake_right_CMDhandler(phase, duration)
	if phase == 0 then
		A333_switches_park_brake_pos_tar = 1
	end
end

-- AI

function A333_ai_switches_quick_start_CMDhandler(phase, duration)
    if phase == 0 then
	  	A333_set_switches_all_modes()
	  	A333_set_switches_CD()
	  	A333_set_switches_ER()
	end
end

-- SEAT ARMRESTS: each click folds the armrest up or down (see A333_armrests)
A333_armrest_target = {capt_in = 0, capt_out = 0, fo_in = 0, fo_out = 0}
function A333_armrest_capt_in_toggle_CMDhandler(phase, duration) if phase == 0 then A333_armrest_target.capt_in = 1 - A333_armrest_target.capt_in end end
function A333_armrest_capt_out_toggle_CMDhandler(phase, duration) if phase == 0 then A333_armrest_target.capt_out = 1 - A333_armrest_target.capt_out end end
function A333_armrest_fo_in_toggle_CMDhandler(phase, duration) if phase == 0 then A333_armrest_target.fo_in = 1 - A333_armrest_target.fo_in end end
function A333_armrest_fo_out_toggle_CMDhandler(phase, duration) if phase == 0 then A333_armrest_target.fo_out = 1 - A333_armrest_target.fo_out end end

-- PEDALS DISC pushbutton handlers, one per tiller (see A333_nose_wheel_steering)
function A333_pedals_disc_capt_CMDhandler(phase, duration)
	if phase == 0 then A333_pedals_disc_capt_pos = 1 elseif phase == 2 then A333_pedals_disc_capt_pos = 0 end
end

function A333_pedals_disc_fo_CMDhandler(phase, duration)
	if phase == 0 then A333_pedals_disc_fo_pos = 1 elseif phase == 2 then A333_pedals_disc_fo_pos = 0 end
end

--*************************************************************************************--
--** 				                 CUSTOM COMMANDS                			     **--
--*************************************************************************************--

----- BUTTON SWITCH COVERS --------------------------------------------------------------
A333CMD_button_switch_cover = {}
for i = 0, NUM_BTN_SW_COVERS-1 do
    A333CMD_button_switch_cover[i] = create_command("laminar/A333/button_switch_cover" .. string.format("%02d", i), "Button Switch Cover" .. string.format("%02d", i), A333_button_switch_cover_CMDhandler[i])
end

A333CMD_engine1_fire_push		= find_command("laminar/A333/fire/switches/engine1_fire_push")
A333CMD_engine2_fire_push		= find_command("laminar/A333/fire/switches/engine2_fire_push")
A333CMD_apu_fire_push			= find_command("laminar/A333/fire/switches/apu_fire_push")
A333CMD_eng1_fire_pb			= create_command("laminar/A333/fire/switches/engine1_fire_pb", "ENG 1 FIRE P/B (opens the guard)", A333_eng1_fire_pb_CMDhandler)
A333CMD_eng2_fire_pb			= create_command("laminar/A333/fire/switches/engine2_fire_pb", "ENG 2 FIRE P/B (opens the guard)", A333_eng2_fire_pb_CMDhandler)
A333CMD_apu_fire_pb				= create_command("laminar/A333/fire/switches/apu_fire_pb", "APU FIRE P/B (opens the guard)", A333_apu_fire_pb_CMDhandler)

A333CMD_guard_cover = {}
for i = 0, NUM_GUARD_COVERS-1 do
	A333CMD_guard_cover[i] = create_command("laminar/A333/guard_cover" .. string.format("%02d", i), "Guard Cover" .. string.format("%02d", i), A333_guard_cover_CMDhandler[i])
end

----- EFIS -----

A333CMD_capt_efis_knob_mode_left		= create_command("laminar/A333/knobs/capt_EFIS_knob_left", "Captain EFIS Mode Knob Left", A333_capt_EFIS_knob_left_CMDhandler)
A333CMD_capt_efis_knob_mode_right		= create_command("laminar/A333/knobs/capt_EFIS_knob_right", "Captain EFIS Mode Knob Right", A333_capt_EFIS_knob_right_CMDhandler)

A333CMD_fo_efis_knob_mode_left			= create_command("laminar/A333/knobs/fo_EFIS_knob_left", "F/O EFIS Mode Knob Left", A333_fo_EFIS_knob_left_CMDhandler)
A333CMD_fo_efis_knob_mode_right			= create_command("laminar/A333/knobs/fo_EFIS_knob_right", "F/O EFIS Mode Knob Right", A333_fo_EFIS_knob_right_CMDhandler)

A333CMD_capt_efis_CSTR					= create_command("laminar/A333/buttons/capt_EFIS_CSTR", "Captain EFIS Constraint Button", A333_capt_EFIS_CSTR_CMDhandler)
A333CMD_fo_efis_CSTR					= create_command("laminar/A333/buttons/fo_EFIS_CSTR", "F/O EFIS Constraint Button", A333_fo_EFIS_CSTR_CMDhandler)

A333CMD_efis_tru_north					= create_command("laminar/A333/buttons/EFIS_tru_north", "True North Reference Button", A333_EFIS_tru_north_CMDhandler)

A333CMD_weather_radar_left				= create_command("laminar/A333/switches/weather_radar_left", "Weather Radar Left Switch", A333_weather_radar_left_CMDhandler)
A333CMD_weather_radar_right				= create_command("laminar/A333/switches/weather_radar_right", "Weather Radar Right Switch", A333_weather_radar_right_CMDhandler)

A333CMD_pfd_nd_capt_swap				= create_command("laminar/A333/buttons/pfd_nd_capt_swap", "PFD/ND Swap Captain Side", A333_pfd_nd_capt_swapCMDhandler)
A333CMD_pfd_nd_fo_swap					= create_command("laminar/A333/buttons/pfd_nd_fo_swap", "PFD/ND Swap F/O Side", A333_pfd_nd_fo_swapCMDhandler)

A333CMD_capt_ils_bars_push				= create_command("laminar/A333/buttons/capt_ils_bars_push", "Captain LS Bars Toggle", A333_capt_ils_bars_pushCMDhandler)
A333CMD_fo_ils_bars_push				= create_command("laminar/A333/buttons/fo_ils_bars_push", "F/O LS Bars Toggle", A333_fo_ils_bars_pushCMDhandler)


----- SMOKING/SEATBELTS -----

A333CMD_seatbelt_signs_up				= create_command("laminar/A333/switches/seatbelt_signs_up", "Seatbelt Signs Switch Up", A333_seatbelt_signs_up_CMDhandler)
A333CMD_seatbelt_signs_dn				= create_command("laminar/A333/switches/seatbelt_signs_dn", "Seatbelt Signs Switch Down", A333_seatbelt_signs_dn_CMDhandler)

A333CMD_smoking_signs_up				= create_command("laminar/A333/switches/smoking_signs_up", "No Smoking Signs Switch Up", A333_smoking_signs_up_CMDhandler)
A333CMD_smoking_signs_dn				= create_command("laminar/A333/switches/smoking_signs_dn", "No Smoking Signs Switch Down", A333_smoking_signs_dn_CMDhandler)

----- APU -----

A333CMD_apu_master_sw_toggle			= create_command("laminar/A333/buttons/APU_master", "APU Master Switch", A333_apu_master_sw_toggle_CMDhandler)
A333CMD_apu_start_sw_push				= create_command("laminar/A333/buttons/APU_start", "APU Starter Switch", A333_apu_start_sw_toggle_CMDhandler)

----- ANTI ICE -----

A333CMD_probe_window_heat_toggle		= create_command("laminar/A333/buttons/probe_window_heat_toggle", "Probe/Window Heat Switch", A333_probe_window_heat_toggle_CMDhandler)

----- DOOR LOCK -----

A333CMD_cockpit_door_lock_up			= create_command("laminar/A333/switches/cockpit_door_lock_up", "Cockpit Door Lock Up", A333_cockpit_door_lock_up_CMDhandler)
A333CMD_cockpit_door_lock_dn			= create_command("laminar/A333/switches/cockpit_door_lock_dn", "Cockpit Door Lock Down", A333_cockpit_door_lock_dn_CMDhandler)

----- APU GENS BATTS IDG ELEC -----

A333CMD_apu_battery_toggle				= create_command("laminar/A333/buttons/APU_batt_toggle", "APU Battery Toggle", A333_apu_battery_toggle_CMDhandler)
A333CMD_battery_select_up				= create_command("laminar/A333/switches/battery_display_up", "Battery Display Select Up", A333_batt_sel_up_CMDhandler)
A333CMD_battery_select_dn				= create_command("laminar/A333/switches/battery_display_dn", "Battery Display Select Down", A333_batt_sel_dn_CMDhandler)
A333CMD_apu_generator_toggle			= create_command("laminar/A333/buttons/APU_gen_toggle", "APU Generator Toggle", A333_apu_gen_toggle_CMDhandler)

A333CMD_idg_disconnect1_toggle			= create_command("laminar/A333/buttons/IDG1_disconnect", "IDG1 Disconnect", A333_idg1_disconnect_CMDhandler)
A333CMD_idg_disconnect2_toggle			= create_command("laminar/A333/buttons/IDG2_disconnect", "IDG2 Disconnect", A333_idg2_disconnect_CMDhandler)

A333CMD_ext_powerA_toggle				= create_command("laminar/A333/buttons/external_powerA_toggle", "External Power A", A333_ext_powerA_toggle_CMDhandler)
A333CMD_ext_powerB_toggle				= create_command("laminar/A333/buttons/external_powerB_toggle", "External Power B", A333_ext_powerB_toggle_CMDhandler)
A333CMD_GPU_connect_toggle				= create_command("laminar/A333/ground/GPU_connect_toggle", "Ground Power Unit Connect / Disconnect", A333_GPU_connect_toggle_CMDhandler)
A333CMD_AC_ESS_feed_toggle				= create_command("laminar/A333/buttons/ACESSFeed_toggle", "AC ESS Feed", A333_ac_ess_feed_toggle_CMDhandler)
A333CMD_galley_pwr_toggle				= create_command("laminar/A333/buttons/galley_toggle", "Galley Power", A333_galley_pwr_toggle_CMDhandler)
A333CMD_commercial_pwr_toggle			= create_command("laminar/A333/buttons/commercial_toggle", "Commercial Power", A333_commercial_pwr_toggle_CMDhandler)

----- PRESSURIZATION / AIR -----

A333CMD_pack_flow_knob_left				= create_command("laminar/A333/knobs/press_press_flow_left", "Pack Flow Knob Left", A333_pack_flow_knob_left_CMDhandler)
A333CMD_pack_flow_knob_right			= create_command("laminar/A333/knobs/press_press_flow_right", "Pack Flow Knob Right", A333_pack_flow_knob_right_CMDhandler)

A333CMD_isol_valve_knob_left			= create_command("laminar/A333/knobs/press_isol_valve_left", "Bleed Duct Isolation Valve Knob Left", A333_isol_valve_knob_left_CMDhandler)
A333CMD_isol_valve_knob_right			= create_command("laminar/A333/knobs/press_isol_valve_right", "Bleed Duct Isolation Valve Knob Left", A333_isol_valve_knob_right_CMDhandler)

A333CMD_hot_air1_toggle					= create_command("laminar/A333/switches/hot_air1_toggle", "Hot Air 1 Toggle", A333_hot_air1_toggle_CMDhandler)
A333CMD_hot_air2_toggle					= create_command("laminar/A333/switches/hot_air2_toggle", "Hot Air 2 Toggle", A333_hot_air2_toggle_CMDhandler)
A333CMD_ram_air_guard_toggle			= create_command("laminar/A333/switches/ram_air_guard_toggle", "RAM AIR guard open/close", A333_ram_air_guard_toggleCMDhandler)
A333CMD_ram_air_toggle					= create_command("laminar/A333/switches/ram_air_toggle", "Emergency Ram Air Toggle", A333_ram_air_toggle_CMDhandler)

----- FUEL SYSTEM -----

A333CMD_left_fuel_pump1_toggle			= create_command("laminar/A333/switches/left1_pump_toggle", "Left 1 Fuel Pump", A333_left_fuel_pump1_toggleCMDhandler)
A333CMD_left_fuel_pump2_toggle			= create_command("laminar/A333/switches/left2_pump_toggle", "Left 2 Fuel Pump", A333_left_fuel_pump2_toggleCMDhandler)
A333CMD_left_stby_fuel_pump_toggle		= create_command("laminar/A333/switches/left_stby_pump_toggle", "Left Standby Fuel Pump", A333_left_stby_fuel_pump_toggleCMDhandler)

A333CMD_right_fuel_pump1_toggle			= create_command("laminar/A333/switches/right1_pump_toggle", "Right 1 Fuel Pump", A333_right_fuel_pump1_toggleCMDhandler)
A333CMD_right_fuel_pump2_toggle			= create_command("laminar/A333/switches/right2_pump_toggle", "Right 2 Fuel Pump", A333_right_fuel_pump2_toggleCMDhandler)
A333CMD_right_stby_fuel_pump_toggle		= create_command("laminar/A333/switches/right_stby_pump_toggle", "Right Standby Fuel Pump", A333_right_stby_fuel_pump_toggleCMDhandler)

A333CMD_center_left_fuel_pump_toggle	= create_command("laminar/A333/switches/center_left_pump_toggle", "Left Center Fuel Pump", A333_center_left_fuel_pump_toggleCMDhandler)
A333CMD_center_right_fuel_pump_toggle	= create_command("laminar/A333/switches/center_right_pump_toggle", "Right Center Fuel Pump", A333_center_right_fuel_pump_toggleCMDhandler)

A333CMD_wing_x_feed_toggle				= create_command("laminar/A333/switches/wing_x_feed_toggle", "Wing X Feed", A333_wing_x_feed_toggleCMDhandler)

A333CMD_center_tank_xfr_toggle			= create_command("laminar/A333/switches/center_xfr_toggle", "Center XFR Pump", A333_center_tank_xfr_toggleCMDhandler)
A333CMD_trim_tank_xfr_toggle			= create_command("laminar/A333/switches/trim_xfr_toggle", "Trim XFR FWD Pump", A333_trim_tank_xfr_toggleCMDhandler)
A333CMD_outer_tank_xfr_toggle			= create_command("laminar/A333/switches/outer_tank_xfr_toggle", "Outer Tank XFR Pump", A333_outer_tank_xfr_toggleCMDhandler)

A333CMD_trim_tank_feed_mode_up			= create_command("laminar/A333/switches/trim_tank_feed_up", "Trim Tank Feed Mode Up", A333_trim_tank_feed_mode_upCMDhandler)
A333CMD_trim_tank_feed_mode_dn			= create_command("laminar/A333/switches/trim_tank_feed_dn", "Trim Tank Feed Mode Down", A333_trim_tank_feed_mode_dnCMDhandler)

----- HYDRAULICS -----

A333CMD_gen1_line_toggle				= create_command("laminar/A333/buttons/elec/gen1_line_toggle", "GEN 1 LINE", A333_gen1_line_toggleCMDhandler)
A333CMD_emer_gen_test_guard_toggle		= create_command("laminar/A333/buttons/elec/emer_gen_test_guard_toggle", "EMER GEN TEST guard open/close", A333_emer_gen_test_guard_toggleCMDhandler)
A333CMD_emer_gen_test					= create_command("laminar/A333/buttons/elec/emer_gen_test", "EMER GEN TEST (guard open, hold)", A333_emer_gen_testCMDhandler)
A333CMD_emer_man_on_guard_toggle		= create_command("laminar/A333/buttons/elec/emer_man_on_guard_toggle", "RAT & EMER GEN MAN ON guard open/close", A333_emer_man_on_guard_toggleCMDhandler)
A333CMD_emer_man_on					= create_command("laminar/A333/buttons/elec/emer_man_on", "RAT & EMER GEN MAN ON (guard open)", A333_emer_man_onCMDhandler)
A333CMD_idg1_guard_toggle				= create_command("laminar/A333/buttons/elec/idg1_guard_toggle", "IDG 1 guard open/close", A333_idg1_guard_toggleCMDhandler)
A333CMD_idg2_guard_toggle				= create_command("laminar/A333/buttons/elec/idg2_guard_toggle", "IDG 2 guard open/close", A333_idg2_guard_toggleCMDhandler)
A333CMD_blue_pump_guard_toggle			= create_command("laminar/A333/buttons/hyd/blue_pump_guard_toggle", "BLUE ELEC PUMP guard open/close", A333_blue_pump_guard_toggleCMDhandler)
A333CMD_rat_guard_toggle				= create_command("laminar/A333/buttons/hyd/rat_guard_toggle", "RAT MAN ON guard open/close", A333_rat_guard_toggleCMDhandler)
A333CMD_rat_man_on						= create_command("laminar/A333/buttons/hyd/rat_man_on", "RAT MAN ON (guard open)", A333_rat_man_onCMDhandler)
A333CMD_ram_air_turbine_toggle			= create_command("laminar/A330/buttons/hyd/ram_air_turbine_deploy", "Ram Air Turbine Manual Deploy", A333_ram_air_turbine_toggleCMDhandler)

A333CMD_elec_green_on					= create_command("laminar/A330/buttons/hyd/elec_green_on", "Green Electric Hydraulic Pump ON", A333_green_elec_hyd_pump_onCMDhandler)
A333CMD_elec_blue_on					= create_command("laminar/A330/buttons/hyd/elec_blue_on", "Blue Electric Hydraulic Pump ON", A333_blue_elec_hyd_pump_onCMDhandler)
A333CMD_elec_yellow_on					= create_command("laminar/A330/buttons/hyd/elec_yellow_on", "Yellow Electric Hydraulic Pump ON", A333_yellow_elec_hyd_pump_onCMDhandler)

A333CMD_elec_green_off_tog				= create_command("laminar/A330/buttons/hyd/elec_green_toggle", "PTU AUTO/OFF (A320; the A330 green electric pump pushbutton)", A333_green_elec_hyd_pump_togCMDhandler)
A333CMD_elec_blue_off_tog				= create_command("laminar/A330/buttons/hyd/elec_blue_toggle", "Blue Electric Hydraulic Pump OFF/AUTO", A333_blue_elec_hyd_pump_togCMDhandler)
A333CMD_elec_yellow_off_tog				= create_command("laminar/A330/buttons/hyd/elec_yellow_toggle", "Yellow Electric Hydraulic Pump OFF/AUTO", A333_yellow_elec_hyd_pump_togCMDhandler)

-- GPWS SYSTEMS

A333CMD_gpws_terr_tog					= create_command("laminar/A333/buttons/gpws/terr_toggle", "Terrain Awareness Display ON/OFF", A333_gpws_terr_toggleCMDhandler)
A333CMD_gpws_system_tog					= create_command("laminar/A333/buttons/gpws/sys_toggle","GPWS System ON/OFF", A333_gpws_sys_toggleCMDhandler)
A333CMD_gpws_GS_mode_tog				= create_command("laminar/A333/buttons/gpws/gs_mode_toggle", "GPWS Glide Slope Mode ON/OFF", A333_gpws_GS_toggleCMDhandler)
A333CMD_gpws_ldg3_tog					= create_command("laminar/A333/buttons/gpws/ldg_flap3_toggle", "GPWS LDG FLAP 3 ON/OFF", A333_gpws_ldg3_toggleCMDhandler)
A333CMD_gpws_flap_mode_tog				= create_command("laminar/A333/buttons/gpws/flap_mode_toggle", "GPWS Flap Mode ON/OFF", A333_gpws_flap_toggleCMDhandler)

-- CALL BUTTONS

A333CMD_call_mech						= create_command("laminar/A333/buttons/call/mech_push", "Mechanical Call", A333_call_mech_pushCMDhandler)
A333CMD_call_flt_rest					= create_command("laminar/A333/buttons/call/flt_rest_push", "Flight Rest Call", A333_call_flight_rest_pushCMDhandler)
A333CMD_call_cab_rest					= create_command("laminar/A333/buttons/call/cab_rest_push", "Cabin Rest Call", A333_call_cabin_rest_pushCMDhandler)
A333CMD_call_all						= create_command("laminar/A333/buttons/call/all_push", "ALL Call", A333_call_ALL_pushCMDhandler)
A333CMD_call_purs						= create_command("laminar/A333/buttons/call/purs_push", "Purser Call", A333_call_purser_pushCMDhandler)
A333CMD_call_fwd						= create_command("laminar/A333/buttons/call/fwd_push", "FWD Station Call", A333_call_fwd_pushCMDhandler)
A333CMD_call_mid						= create_command("laminar/A333/buttons/call/mid_push", "MID Station Call", A333_call_mid_pushCMDhandler)
A333CMD_call_exit						= create_command("laminar/A333/buttons/call/exit_push", "Exit Station Call", A333_call_exit_pushCMDhandler)
A333CMD_call_aft						= create_command("laminar/A333/buttons/call/aft_push", "AFT Station Call", A333_call_aft_pushCMDhandler)
A333CMD_call_emer_guard_toggle			= create_command("laminar/A333/buttons/call/emer_guard_toggle", "CALLS EMER guard open/close", A333_call_emer_guard_toggleCMDhandler)
A333CMD_call_emergency_tog				= create_command("laminar/A333/buttons/call/emergency_toggle", "Emergency Call", A333_call_emergency_toggleCMDhandler)

-- MISC

A333CMD_rain_repellent_capt				= create_command("laminar/A333/buttons/misc/rain_repellent_capt", "CAPT RAIN RPLNT", A333_rain_repellent_capt_pushCMDhandler)
A333CMD_rain_repellent_fo				= create_command("laminar/A333/buttons/misc/rain_repellent_fo", "F/O RAIN RPLNT", A333_rain_repellent_fo_pushCMDhandler)

A333CMD_foot_warmer_capt_up				= create_command("laminar/A333/switches/misc/capt_foot_warmer_up", "Captain Foot Warmer ON", A333_foot_warmer_capt_upCMDhandler)
A333CMD_foot_warmer_capt_dn				= create_command("laminar/A333/switches/misc/capt_foot_warmer_dn", "Captain Foot Warmer OFF", A333_foot_warmer_capt_dnCMDhandler)

A333CMD_foot_warmer_fo_up				= create_command("laminar/A333/switches/misc/fo_foot_warmer_up", "F/O Foot Warmer ON", A333_foot_warmer_fo_upCMDhandler)
A333CMD_foot_warmer_fo_dn				= create_command("laminar/A333/switches/misc/fo_foot_warmer_dn", "F/O Foot Warmer OFF", A333_foot_warmer_fo_dnCMDhandler)

A333CMD_flight_recorder_push			= create_command("laminar/A333/buttons/rcdr/ground_control_push", "Flight Recorders Ground ON", A333_rcdr_ground_control_pushCMDhandler)
A333CMD_cvr_erase_push					= create_command("laminar/A333/buttons/rcdr/cvr_erase_push", "Cockpit Voice Recorder Erase", A333_rcdr_cvr_erase_pushCMDhandler)
A333CMD_cvr_test_push					= create_command("laminar/A333/buttons/rcdr/cvr_test_push", "Cockpit Voice Recorder Test", A333_rcdr_cvr_test_pushCMDhandler)

A333CMD_oxy_mask_guard_toggle			= create_command("laminar/A333/buttons/oxy/mask_guard_toggle", "OXYGEN MASK MAN ON guard open/close", A333_oxy_mask_guard_toggleCMDhandler)
A333CMD_oxy_mask_man_on				= create_command("laminar/A333/buttons/oxy/mask_man_on", "OXYGEN MASK MAN ON (guard open)", A333_oxy_mask_man_onCMDhandler)
A333CMD_oxy_reset_tog					= create_command("laminar/A333/buttons/oxygen/pax_reset_toggle", "Oxygen TMR Reset", A333_oxy_reset_togCMDhandler)

A333CMD_pax_sys_tog						= create_command("laminar/A333/buttons/pax_sys_toggle", "Passenger Electrical System ON/OFF", A333_pax_sys_togCMDhandler)
A333CMD_pax_satcom_tog					= create_command("laminar/A333/buttons/pax_satcom_toggle", "Passenger SATCOM System ON/OFF", A333_pax_satcom_togCMDhandler)
A333CMD_pax_IFEC_tog					= create_command("laminar/A333/buttons/pax_IFEC_toggle", "Passenger In Flight Entertainment System ON/OFF", A333_pax_IFEC_togCMDhandler)

A333CMD_cargo_cond_fwd_isol_valve_tog	= create_command("laminar/A333/buttons/cargo_cond/fwd_isol_valve_tog", "Cargo Air Con FWD Isol Valve ON/OFF", A333_cargo_cond_fwd_isol_valve_posCMDhandler)
A333CMD_cargo_cond_bulk_isol_valve_tog	= create_command("laminar/A333/buttons/cargo_cond/bulk_isol_valve_tog", "Cargo Air Con AFT Isol Valve ON/OFF", A333_cargo_cond_bulk_isol_valve_posCMDhandler)
A333CMD_cargo_cond_hot_air_pos			= create_command("laminar/A333/buttons/cargo_cond/hot_air_tog", "Cargo Air Con Hot Air ON/OFF", A333_cargo_cond_hot_air_posCMDhandler)
A333CMD_cargo_cond_cooling_knob_left	= create_command("laminar/A333/buttons/cargo_cond/cooling_knob_left", "Cargo Air Con Cooling Knob Left", A333_cargo_cond_cooling_knob_leftCMDhandler)
A333CMD_cargo_cond_cooling_knob_right	= create_command("laminar/A333/buttons/cargo_cond/cooling_knob_right", "Cargo Air Con Cooling Knob Right", A333_cargo_cond_cooling_knob_rightCMDhandler)

A333CMD_armrest_capt_in_toggle			= create_command("laminar/A333/seats/armrest_capt_in_toggle", "Captain inboard armrest up/down", A333_armrest_capt_in_toggle_CMDhandler)
A333CMD_armrest_capt_out_toggle			= create_command("laminar/A333/seats/armrest_capt_out_toggle", "Captain outboard armrest up/down", A333_armrest_capt_out_toggle_CMDhandler)
A333CMD_armrest_fo_in_toggle			= create_command("laminar/A333/seats/armrest_fo_in_toggle", "F/O inboard armrest up/down", A333_armrest_fo_in_toggle_CMDhandler)
A333CMD_armrest_fo_out_toggle			= create_command("laminar/A333/seats/armrest_fo_out_toggle", "F/O outboard armrest up/down", A333_armrest_fo_out_toggle_CMDhandler)
A333CMD_pedals_disc_capt				= create_command("laminar/A333/buttons/pedals_disc_capt", "Captain PEDALS DISC (hold): pedals do not steer the nose wheel", A333_pedals_disc_capt_CMDhandler)
A333CMD_pedals_disc_fo					= create_command("laminar/A333/buttons/pedals_disc_fo", "F/O PEDALS DISC (hold): pedals do not steer the nose wheel", A333_pedals_disc_fo_CMDhandler)
-- not on the A320: the rudder / yaw axis (1) or the sidestick's roll (2) also works the tiller, for a joystick without
-- a spare tiller axis or the mouse as the sidestick; the choice is kept for the next flights (A333_tiller_option_save)
function A333_rudder_tiller_toggle_CMDhandler(phase, duration)
	if phase == 0 then
		A333_rudder_tiller = A333_rudder_tiller == 1 and 0 or 1
		A333_tiller_option_save()
	end
end
function A333_roll_tiller_toggle_CMDhandler(phase, duration)
	if phase == 0 then
		A333_rudder_tiller = A333_rudder_tiller == 2 and 0 or 2
		A333_tiller_option_save()
	end
end
A333CMD_rudder_tiller_toggle			= create_command("laminar/A333/controls/rudder_tiller_toggle", "Rudder / yaw axis also steers as the tiller (not on the A320; for joysticks without a tiller axis)", A333_rudder_tiller_toggle_CMDhandler)
A333CMD_roll_tiller_toggle				= create_command("laminar/A333/controls/roll_tiller_toggle", "Sidestick left / right also steers as the tiller on the ground (not on the A320; for the mouse as the sidestick)", A333_roll_tiller_toggle_CMDhandler)
-- tiller keys: held, the tiller turns (end to end in about 1.5 s); let go, it springs back to centre
A333_tiller_key = {dir = 0, deg = 0}
function A333_tiller_key_handler(dir)
	return function(phase, duration)
		if phase == 0 then A333_tiller_key.dir = dir elseif phase == 2 and A333_tiller_key.dir == dir then A333_tiller_key.dir = 0 end
	end
end
A333CMD_tiller_left						= create_command("laminar/A333/controls/tiller_left", "Tiller left (hold; springs back to centre)", A333_tiller_key_handler(-1))
A333CMD_tiller_right					= create_command("laminar/A333/controls/tiller_right", "Tiller right (hold; springs back to centre)", A333_tiller_key_handler(1))
A333CMD_cabin_fan_tog					= create_command("laminar/A333/buttons/cabin_fan_tog", "Cabin Fans ON/OFF", A333_cabin_fan_togCMDhandler)

A320CMD_door_video_sd				= create_command("laminar/A333/buttons/cockpit_door_video_toggle", "COCKPIT DOOR VIDEO on the lower ECAM", A320_door_video_sd_CMDhandler)
A320CMD_door_video_toggle			= create_command("laminar/A333/buttons/door_video_toggle", "COCKPIT DOOR VIDEO ON/OFF", A320_door_video_toggleCMDhandler)
A333CMD_ditching_guard_toggle			= create_command("laminar/A333/buttons/ditching_guard_toggle", "DITCHING guard open/close", A333_ditching_guard_toggleCMDhandler)
A333CMD_ditching_tog					= create_command("laminar/A333/buttons/ditching_tog", "DITCHING ON/OFF", A333_ditching_togCMDhandler)

A333CMD_ventilation_blower_ovrd_tog	= create_command("laminar/A333/buttons/ventilation_blower_ovrd_tog", "Ventilation Blower AUTO/OVRD", A333_ventilation_blower_ovrd_togCMDhandler)
A333CMD_ventilation_extract_ovrd_tog	= create_command("laminar/A333/buttons/ventilation_extract_ovrd_tog", "Ventilation Extract AUTO/OVRD", A333_ventilation_extract_ovrd_togCMDhandler)

A333CMD_cockpit_door_keypad				= create_command("laminar/A333/buttons/cockpit_door_keypad", "COCKPIT DOOR KEYPAD", A333_cockpit_door_keypadCMDhandler)

-- EVAC

A333CMD_evac_guard_toggle				= create_command("laminar/A333/buttons/evac_guard_toggle", "EVAC COMMAND guard open/close", A333_evac_guard_toggleCMDhandler)
A333CMD_evac_capt_purs_toggle			= create_command("laminar/A333/buttons/evac_capt_purs_toggle", "EVAC CAPT & PURS / CAPT", A333_evac_capt_purs_toggleCMDhandler)
A333CMD_evac_command_tog				= create_command("laminar/A333/buttons/evac_command_tog", "EVACUATION COMMAND", A333_evac_command_togCMDhandler)
A333CMD_evac_horn_off_push				= create_command("laminar/A333/buttons/evac_horn_off_push", "EVACUATION HORN OFF", A333_evac_horn_off_pushCMDhandler)
A333CMD_evac_capt_purs_up				= create_command("laminar/A333/buttons/evac_capt_purs_up", "EVAC Captain & Purser Priority", A333_evac_capt_purs_upCMDhandler)
A333CMD_evac_capt_purs_dn				= create_command("laminar/A333/buttons/evac_capt_purs_dn", "EVAC Captain Priority", A333_evac_capt_purs_dnCMDhandler)

-- GEAR

A320CMD_grav_handle_unfold			= create_command("laminar/A333/gear/grav_handle_unfold", "GRAVITY GEAR EXTN handle up", A320_grav_handle_unfold_CMDhandler)
A320CMD_grav_handle_fold				= create_command("laminar/A333/gear/grav_handle_fold", "GRAVITY GEAR EXTN handle down (at 0 turns)", A320_grav_handle_fold_CMDhandler)
A333CMD_ldg_grav_extn_dn				= create_command("laminar/A333/switches/gear/gravity_extension_down", "Landing Gear Gravity Extension Down", A333_ldg_grav_extn_dnCMDhandler)
A333CMD_ldg_grav_extn_up				= create_command("laminar/A333/switches/gear/gravity_extension_up", "Landing Gear Gravity Extension Up", A333_ldg_grav_extn_upCMDhandler)
A333CMD_gear_brake_fan_tog				= create_command("laminar/A333/buttons/gear/brake_fan_tog", "Brake Fan ON/OFF", A333_gear_brake_fan_togCMDhandler)

-- ADIRS

A333CMD_adirs_ir1_tog					= create_command("laminar/A333/buttons/adirs/ir1_toggle", "IR1 Toggle", A333_adirs_ir1_toggleCMDhandler)
A333CMD_adirs_ir3_tog					= create_command("laminar/A333/buttons/adirs/ir3_toggle", "IR3 Toggle", A333_adirs_ir3_toggleCMDhandler)
A333CMD_adirs_ir2_tog					= create_command("laminar/A333/buttons/adirs/ir2_toggle", "IR2 Toggle", A333_adirs_ir2_toggleCMDhandler)

A333CMD_adirs_adr1_tog					= create_command("laminar/A333/buttons/adirs/adr1_toggle", "ADR1 Toggle", A333_adirs_adr1_toggleCMDhandler)
A333CMD_adirs_adr3_tog					= create_command("laminar/A333/buttons/adirs/adr3_toggle", "ADR3 Toggle", A333_adirs_adr3_toggleCMDhandler)
A333CMD_adirs_adr2_tog					= create_command("laminar/A333/buttons/adirs/adr2_toggle", "ADR2 Toggle", A333_adirs_adr2_toggleCMDhandler)

A333CMD_ir1_knob_left					= create_command("laminar/A333/knobs/adirs/ir1_knob_left", "IR Knob 1 Left", A333_adirs_ir1_knob_leftCMDhandler)
A333CMD_ir3_knob_left					= create_command("laminar/A333/knobs/adirs/ir3_knob_left", "IR Knob 3 Left", A333_adirs_ir3_knob_leftCMDhandler)
A333CMD_ir2_knob_left					= create_command("laminar/A333/knobs/adirs/ir2_knob_left", "IR Knob 2 Left", A333_adirs_ir2_knob_leftCMDhandler)

A333CMD_ir1_knob_right					= create_command("laminar/A333/knobs/adirs/ir1_knob_right", "IR Knob 1 Right", A333_adirs_ir1_knob_rightCMDhandler)
A333CMD_ir3_knob_right					= create_command("laminar/A333/knobs/adirs/ir3_knob_right", "IR Knob 3 Right", A333_adirs_ir3_knob_rightCMDhandler)
A333CMD_ir2_knob_right					= create_command("laminar/A333/knobs/adirs/ir2_knob_right", "IR Knob 2 Right", A333_adirs_ir2_knob_rightCMDhandler)

-- FLIGHT CONTROL COMPUTERS

A333CMD_fcc_prim1_tog					= create_command("laminar/A333/buttons/fcc/prim1_toggle", "Primary 1 ON/OFF", A333_fcc_prim1_toggleCMDhandler)
A333CMD_fcc_prim2_tog					= create_command("laminar/A333/buttons/fcc/prim2_toggle", "Primary 2 ON/OFF", A333_fcc_prim2_toggleCMDhandler)
A333CMD_fcc_prim3_tog					= create_command("laminar/A333/buttons/fcc/prim3_toggle", "Primary 3 ON/OFF", A333_fcc_prim3_toggleCMDhandler)
A333CMD_fcc_sec1_tog					= create_command("laminar/A333/buttons/fcc/sec1_toggle", "Secondary 1 ON/OFF", A333_fcc_sec1_toggleCMDhandler)
A333CMD_fcc_sec2_tog					= create_command("laminar/A333/buttons/fcc/sec2_toggle", "Secondary 2 ON/OFF", A333_fcc_sec2_toggleCMDhandler)
A333CMD_fcc_sec3_tog					= create_command("laminar/A333/buttons/fcc/sec3_toggle", "Secondary 3 ON/OFF", A333_fcc_sec3_toggleCMDhandler)
A333CMD_fcc_elac1_tog					= create_command("laminar/A333/buttons/fcc/elac1_toggle", "ELAC 1 ON/OFF", A333_fcc_elac1_toggleCMDhandler)

-- ECAM MODE BUTTONS

A333CMD_ecam_button_eng					= create_command("laminar/A333/button/ecam/eng_mode", "ECAM Engine Screen", A333_ecam_button_eng_CMDhandler)
A333CMD_ecam_button_bleed				= create_command("laminar/A333/button/ecam/bleed_mode", "ECAM Bleed Air Screen", A333_ecam_button_bleed_CMDhandler)
A333CMD_ecam_button_press				= create_command("laminar/A333/button/ecam/press_mode", "ECAM Pressurization Screen", A333_ecam_button_press_CMDhandler)
A333CMD_ecam_button_el_ac				= create_command("laminar/A333/button/ecam/el_ac_mode", "ECAM Electrical AC Screen", A333_ecam_button_el_ac_CMDhandler)
A333CMD_ecam_button_el_dc				= create_command("laminar/A333/button/ecam/el_dc_mode", "ECAM Electrical DC Screen", A333_ecam_button_el_dc_CMDhandler)
A333CMD_ecam_button_elec				= create_command("laminar/A333/button/ecam/elec_mode", "ECAM Electrical Screen (AC, DC, auto)", A333_ecam_button_elec_CMDhandler)
A333CMD_ecam_button_hyd					= create_command("laminar/A333/button/ecam/hyd_mode", "ECAM Hydraulics Screen", A333_ecam_button_hyd_CMDhandler)
A333CMD_ecam_button_cbs					= create_command("laminar/A333/button/ecam/cbs_mode", "ECAM Circuit Breakers Screen", A333_ecam_button_cbs_CMDhandler)
A333CMD_ecam_button_apu					= create_command("laminar/A333/button/ecam/apu_mode", "ECAM APU Screen", A333_ecam_button_apu_CMDhandler)
A333CMD_ecam_button_cond				= create_command("laminar/A333/button/ecam/cond_mode", "ECAM Air Conditioning Screen", A333_ecam_button_cond_CMDhandler)
A333CMD_ecam_button_door				= create_command("laminar/A333/button/ecam/door_mode", "ECAM Doors Screen", A333_ecam_button_door_CMDhandler)
A333CMD_ecam_button_wheel				= create_command("laminar/A333/button/ecam/wheel_mode", "ECAM Wheels Screen", A333_ecam_button_wheel_CMDhandler)
A333CMD_ecam_button_f_ctl				= create_command("laminar/A333/button/ecam/f_ctl_mode", "ECAM Flight Controls Screen", A333_ecam_button_f_ctl_CMDhandler)
A333CMD_ecam_button_fuel				= create_command("laminar/A333/button/ecam/fuel_mode", "ECAM Fuel Screen", A333_ecam_button_fuel_CMDhandler)
A333CMD_ecam_button_all					= create_command("laminar/A333/button/ecam/all_mode", "ECAM Cycle ALL", A333_ecam_button_all_CMDhandler)

A333CMD_ecam_button_to_config			= create_command("laminar/A333/button/ecam/to_config_test", "ECAM Takeoff Config Test", A333_ecam_button_to_config_CMDhandler)
A333CMD_ecam_button_clr_capt			= create_command("laminar/A333/button/ecam/clr_capt", "ECAM Clear - Captain", A333_ecam_button_clr_capt_CMDhandler)
A333CMD_ecam_button_clr_fo				= create_command("laminar/A333/button/ecam/clr_fo", "ECAM Clear - F/O", A333_ecam_button_clr_fo_CMDhandler)
A333CMD_ecam_button_sts					= create_command("laminar/A333/button/ecam/sts_mode", "ECAM Status", A333_ecam_button_sts_CMDhandler)
A333CMD_ecam_button_rcl					= create_command("laminar/A333/button/ecam/rcl_mode", "ECAM Recall", A333_ecam_button_rcl_CMDhandler)
A333CMD_ecam_button_emer_cancel			= create_command("laminar/A333/button/ecam/emer_cancel", "ECAM Emergency Cancel", A333_ecam_button_emer_cancel_CMDhandler)

-- BAROMETERS

A333CMD_pull_std_capt_push				= create_command("laminar/A333/push/baro/capt_std", "Captain Baro STANDARD PUSH", A333_pull_std_capt_pushCMDhandler)
A333CMD_pull_std_fo_push				= create_command("laminar/A333/push/baro/fo_std", "F/O Baro STANDARD PUSH", A333_pull_std_fo_pushCMDhandler)
A333CMD_pull_std_capt_pull				= create_command("laminar/A333/pull/baro/capt_std", "Captain Baro STANDARD PULL", A333_pull_std_capt_pullCMDhandler)
A333CMD_pull_std_fo_pull				= create_command("laminar/A333/pull/baro/fo_std", "F/O Baro STANDARD PULL", A333_pull_std_fo_pullCMDhandler)
A333CMD_baro_std_capt_toggle			= create_command("laminar/A333/buttons/baro/capt_std_toggle", "Captain baro knob: pull for STD / push for QNH", A333_baro_std_capt_toggleCMDhandler)
A333CMD_baro_std_fo_toggle				= create_command("laminar/A333/buttons/baro/fo_std_toggle", "F/O baro knob: pull for STD / push for QNH", A333_baro_std_fo_toggleCMDhandler)


A333CMD_capt_inHg						= create_command("laminar/A333/knob/baro/capt_inHg", "Captain Baro in Hg", A333_capt_inHg_CMDhandler)
A333CMD_capt_hPa						= create_command("laminar/A333/knob/baro/capt_hPa", "Captain Baro hPa", A333_capt_hPa_CMDhandler)

A333CMD_fo_inHg							= create_command("laminar/A333/knob/baro/fo_inHg", "F/O Baro in Hg", A333_fo_inHg_CMDhandler)
A333CMD_fo_hPa							= create_command("laminar/A333/knob/baro/fo_hPa", "F/O Baro hPa", A333_fo_hPa_CMDhandler)

-- THREE POSITION LIGHT SWITCHES

A333CMD_capt_console_light_up			= create_command("laminar/A333/switch/lighting/capt_console_light_up", "Captain Console Light UP", A333_capt_console_light_up_CMDhandler)
A333CMD_capt_console_light_dn			= create_command("laminar/A333/switch/lighting/capt_console_light_dn", "Captain Console Light DOWN", A333_capt_console_light_dn_CMDhandler)
A333CMD_fo_console_light_up				= create_command("laminar/A333/switch/lighting/fo_console_light_up", "First Officer Console Light UP", A333_fo_console_light_up_CMDhandler)
A333CMD_fo_console_light_dn				= create_command("laminar/A333/switch/lighting/fo_console_light_dn", "First Officer Console Light DOWN", A333_fo_console_light_dn_CMDhandler)
A333CMD_taxi_light_up					= create_command("laminar/A333/switch/lighting/taxi_light_up", "Taxi Light UP", A333_taxi_light_up_CMDhandler)
A333CMD_taxi_light_dn					= create_command("laminar/A333/switch/lighting/taxi_light_dn", "Taxi Light DOWN", A333_taxi_light_dn_CMDhandler)
A333CMD_landing_light_L_toggle			= create_command("laminar/A333/switch/lighting/landing_light_L_toggle", "Landing Light L (LAND L) toggle", A333_landing_light_L_toggle_CMDhandler)
A333CMD_landing_light_R_toggle			= create_command("laminar/A333/switch/lighting/landing_light_R_toggle", "Landing Light R (LAND R) toggle", A333_landing_light_R_toggle_CMDhandler)

-- ENG MODE SELECTOR

A333CMD_eng_mode_left					= create_command("laminar/A333/switch/eng_mode_left", "Engine Mode Knob Left", A333_eng_mode_left_CMDhandler)
A333CMD_eng_mode_right					= create_command("laminar/A333/switch/eng_mode_right", "Engine Mode Knob Right", A333_eng_mode_right_CMDhandler)

-- PARKING BRAKE

A320CMD_eng_master1_on				= create_command("laminar/A333/switches/eng_master1_on", "ENG MASTER 1 ON", A320_eng_master1_on_CMDhandler)
A320CMD_eng_master1_off				= create_command("laminar/A333/switches/eng_master1_off", "ENG MASTER 1 OFF", A320_eng_master1_off_CMDhandler)
A320CMD_eng_master2_on				= create_command("laminar/A333/switches/eng_master2_on", "ENG MASTER 2 ON", A320_eng_master2_on_CMDhandler)
A320CMD_eng_master2_off				= create_command("laminar/A333/switches/eng_master2_off", "ENG MASTER 2 OFF", A320_eng_master2_off_CMDhandler)
A320CMD_eng_master1_toggle			= create_command("laminar/A333/switches/eng_master1_toggle", "ENG MASTER 1 ON / OFF (one key)", A320_eng_master1_toggle_CMDhandler)
A320CMD_eng_master2_toggle			= create_command("laminar/A333/switches/eng_master2_toggle", "ENG MASTER 2 ON / OFF (one key)", A320_eng_master2_toggle_CMDhandler)
A333CMD_parking_brake_left				= create_command("laminar/A333/switch/parking_brake_left", "Parking Brake OFF", A333_parking_brake_left_CMDhandler)
A333CMD_parking_brake_right				= create_command("laminar/A333/switch/parking_brake_right", "Parking Brake ON", A333_parking_brake_right_CMDhandler)


-- AI

A333CMD_ai_switches_quick_start		= create_command("laminar/A333/ai/switches_quick_start", "AI Switches", A333_ai_switches_quick_start_CMDhandler)

--*************************************************************************************--
--** 					            OBJECT CONSTRUCTORS         		    		 **--
--*************************************************************************************--


--*************************************************************************************--
--** 				               CREATE SYSTEM OBJECTS            				 **--
--*************************************************************************************--


--*************************************************************************************--
--** 				                  SYSTEM FUNCTIONS           	    			 **--
--*************************************************************************************--
-----| UTIL: TERNARY CONDITIONAL
function ternary(condition, ifTrue, ifFalse)
	if condition then return ifTrue else return ifFalse end
end


-----| UTIL:  BOOLEAN TO LOGIC NUMBER
function bool2logic(bool)
	return ternary(bool == true, 1, 0)
end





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

----- BUTTON SWITCH COVER POSITION ANIMATION --------------------------------------------
function A333_button_switch_cover_animation()

    for i = 0, NUM_BTN_SW_COVERS-1 do
        A333_button_switch_cover_position[i] = A333_set_animation_position(A333_button_switch_cover_position[i], A333_button_switch_cover_position_target[i], 0.0, 1.0, 20.0)
    end

end


function A333_guard_cover_animation()

	for i = 0, NUM_GUARD_COVERS-1 do
		-- the FIRE pushbutton guards (3 APU, 8 ENG 1, 9 ENG 2) swing open slower
		local cover_speed = (i == 3 or i == 8 or i == 9) and 4.0 or 20.0
		A333_guard_cover_pos[i] = A333_set_animation_position(A333_guard_cover_pos[i], A333_guard_cover_pos_target[i], 0.0, 1.0, cover_speed)
	end

end

function A333_knobs_switches()

---- GUARD COVER LOCKS ----

	if A333_guard_cover_pos[6] < 0.9 then
		A333_trim_tank_feed_mode_pos = 0
	end

	-- (the A330 gravity extension switch guard, [10], has no switch on the A320: the crank is in A320_gear_gravity_crank)




---- PARKING BRAKE ----

	if parking_brake_sentinel == 0 then
		if A333_switches_park_brake_pos == 1 and A333_switches_park_brake_lift == 0 then
			simDR_parking_brake = 1
			parking_brake_sentinel = 1
		elseif A333_switches_park_brake_pos ~= 1 then
		end
	end

	if parking_brake_sentinel == 1 then
		if A333_switches_park_brake_pos == 0 and A333_switches_park_brake_lift == 0 then
			simDR_parking_brake = 0
			parking_brake_sentinel = 0
		elseif A333_switches_park_brake_pos ~= 0 then
		end
	end

	-- A320: only the handle releases the parking brake. X-Plane's "regular brakes"
	-- hold command drives parking_brake_ratio and lets it fall to 0 on release,
	-- which released the brake while the handle stayed at ON.
	if parking_brake_sentinel == 1 and simDR_parking_brake < 1 then
		simDR_parking_brake = 1
	end

	-- A320 handle: pulled up (0-0.25), turned 90° (0.25-0.75) and let down into the detent (0.75-1), about 0.6 s
	local pb_step = SIM_PERIOD / 0.6
	if A333_switches_park_brake_pos < A333_switches_park_brake_pos_tar then
		A333_switches_park_brake_pos = math.min(A333_switches_park_brake_pos_tar, A333_switches_park_brake_pos + pb_step)
	else
		A333_switches_park_brake_pos = math.max(A333_switches_park_brake_pos_tar, A333_switches_park_brake_pos - pb_step)
	end
	A333_switches_park_brake_lift = 0.01 * math.max(0, math.min(1, A333_switches_park_brake_pos / 0.25, (1 - A333_switches_park_brake_pos) / 0.25))

---- SMOKING / SEATBELTS ----

	-- A320: NO SMOKING AUTO = landing gear extended (the flaps play no part)
	seatbelt_smoking_auto_status = (simDR_gear_status1 > 0 or simDR_gear_status2 > 0 or simDR_gear_status3 > 0) and 1 or 0

	-- SEAT BELTS ON / OFF, NO SMOKING ON / AUTO / OFF; both signs come on above 11 300 ft cabin
	-- altitude whatever the switches
	local cabin_high = simDR_signs_cabin_alt > 11300
	simDR_seatbelt_signs = (A333_switches_seatbelts >= 1 or cabin_high) and 1 or 0
	simDR_smoking_signs = (A333_switches_no_smoking == 2 or (A333_switches_no_smoking == 1 and seatbelt_smoking_auto_status == 1)
		or cabin_high) and 1 or 0

	-- EMER EXIT LT: ON, or ARM with the normal supply lost (AC BUS 1 or DC SHED ESS): the overhead
	-- emergency lights, EXIT signs and the escape path marking come on. In ARM the EXIT signs also
	-- come on with the NO SMOKING signs.
	local normal_lost = A333DR_signs_ac1 < 0.5 or A333DR_signs_dc_ess < 0.5 or A333DR_signs_dc_ess_shed > 0.5
	local emer = A333DR_emer_exit_lt_switch_pos == 2 or (A333DR_emer_exit_lt_switch_pos == 1 and normal_lost)
	A333_signs_emer_lights = emer and 1 or 0
	A333_signs_exit_signs = (emer or (A333DR_emer_exit_lt_switch_pos == 1 and simDR_smoking_signs == 1)) and 1 or 0

-- PROBE / WINDOW HEAT (AUTO / ON): A333.antiice

end

-- RUD TRIM knob with the mouse: while it is turned (drag or wheel steps), rudder trim runs
-- in that direction at a rate proportional to the turn (full turn = the acf trim speed,
-- as the trim commands). It is spring-loaded: left alone for 0.3 s it returns to centre.
A333_rudder_trim_knob = {last = 0, touched = 0, active = 0}

function A333_rudder_trim_knob_input()
	local k = A333_rudder_trim_knob
	local input = A333DR_rudder_trim_knob_input
	if input ~= k.last then
		k.touched = simDR_running_time
	end
	if simDR_running_time - k.touched > 0.3 then
		local step = 4 * SIM_PERIOD
		if input > step then input = input - step elseif input < -step then input = input + step else input = 0 end
	end
	input = math.max(-1, math.min(1, input))
	A333DR_rudder_trim_knob_input = input
	k.last = input
	if input ~= 0 and (A333_prim1_pos ~= 0 or A333_prim3_pos ~= 0) then		-- rudder trim needs a FAC (PRIM 1/3 = FAC 1/2)
		local rate = 2 / math.max(1, simDR_rudder_trim_time)
		simDR_rudder_trim_ratio = math.max(-1, math.min(1, simDR_rudder_trim_ratio + input * rate * SIM_PERIOD))
		A333_rudder_trim_sel_dial_position_target = input
		k.active = 1
	elseif k.active == 1 then
		A333_rudder_trim_sel_dial_position_target = 0
		k.active = 0
	end
	-- RESET: back to zero at the trim rate; turning the knob or losing both FACs stops it
	if input ~= 0 or (A333_prim1_pos == 0 and A333_prim3_pos == 0) then
		A333_rudder_trim_resetting = 0
	elseif A333_rudder_trim_resetting == 1 then
		local step = 2 / math.max(1, simDR_rudder_trim_time) * SIM_PERIOD
		if math.abs(simDR_rudder_trim_ratio) <= step then
			simDR_rudder_trim_ratio = 0
			A333_rudder_trim_resetting = 0
		else
			simDR_rudder_trim_ratio = simDR_rudder_trim_ratio - step * (simDR_rudder_trim_ratio > 0 and 1 or -1)
		end
	end
end

function A333_rudder_trim_dial_animation()

	A333_rudder_trim_knob_input()
    A333DR_rudder_trim_sel_dial_pos = A333_set_animation_position(A333DR_rudder_trim_sel_dial_pos, A333_rudder_trim_sel_dial_position_target, -1.0, 1.0, 10.0)

end

function A333_window_heat_ramp()

-- captain window

	if simDR_window_heat1 == 0 then
		window_heat1_target = 0
	elseif simDR_window_heat1 == 1 then
		if simDR_window_heat1_fail ~= 6 then
			if simDR_bus1_volts > 10 or simDR_bus2_volts > 10 then
				if simDR_gear_on_ground == 1 then
					window_heat1_target = 8
				elseif simDR_gear_on_ground == 0 then
					window_heat1_target = 13
				end
			elseif simDR_bus1_volts < 10 and simDR_bus2_volts < 10 then
				window_heat1_target = 0
			end
		elseif simDR_window_heat1_fail == 6 then
			window_heat1_target = 0
		end
	end

-- f/o window

	if simDR_window_heat2 == 0 then
		window_heat2_target = 0
	elseif simDR_window_heat2 == 1 then
		if simDR_window_heat2_fail ~= 6 then
			if simDR_bus1_volts > 10 or simDR_bus2_volts > 10 then
				if simDR_gear_on_ground == 1 then
					window_heat2_target = 8
				elseif simDR_gear_on_ground == 0 then
					window_heat2_target = 13
				end
			elseif simDR_bus1_volts < 10 and simDR_bus2_volts < 10 then
				window_heat2_target = 0
			end
		elseif simDR_window_heat2_fail == 6 then
			window_heat2_target = 0
		end
	end

-- left side windows

	if simDR_window_heat3 == 0 then
		window_heat3_target = 0
	elseif simDR_window_heat3 == 1 then
		if simDR_window_heat3_fail ~= 6 then
			if simDR_bus1_volts > 10 or simDR_bus2_volts > 10 then
				window_heat3_target = 8
			elseif simDR_bus1_volts < 10 and simDR_bus2_volts < 10 then
				window_heat3_target = 0
			end
		elseif simDR_window_heat3_fail == 6 then
			window_heat3_target = 0
		end
	end

-- right side windows

	if simDR_window_heat4 == 0 then
		window_heat4_target = 0
	elseif simDR_window_heat4 == 1 then
		if simDR_window_heat4_fail ~= 6 then
			if simDR_bus1_volts > 10 or simDR_bus2_volts > 10 then
				window_heat4_target = 8
			elseif simDR_bus1_volts < 10 and simDR_bus2_volts < 10 then
				window_heat4_target = 0
			end
		elseif simDR_window_heat4_fail == 6 then
			window_heat4_target = 0
		end
	end

	A333_window1_temp = A333_set_animation_position(A333_window1_temp, window_heat1_target, 0, 13, 0.04)
	A333_window2_temp = A333_set_animation_position(A333_window2_temp, window_heat2_target, 0, 13, 0.04)
	A333_window3_temp = A333_set_animation_position(A333_window3_temp, window_heat3_target, 0, 8, 0.06)
	A333_window4_temp = A333_set_animation_position(A333_window4_temp, window_heat4_target, 0, 8, 0.06)

end

-- ENG MASTER levers: pull out (0.12 s), move (0.25 s), let into the detent (0.12 s). In the detent the
-- start position is set and the sentinel below switches X-Plane's master. A master switched by
-- X-Plane (keyboard, autostart, start-up state) is followed by the lever without a second command.
local A320_EM_LIFT, A320_EM_T_LIFT, A320_EM_T_MOVE = 0.006, 0.12, 0.25
A320_eng_master = {tar = {}, pos = {}, lift = {0, 0}, phase = {0, 0}, last = {}, ext = {false, false}}

local function A320_eng_master_commit(e, v)
	if e == 1 then
		A333_switches_engine1_start_pos = v
		if A320_eng_master.ext[e] then engine1_starter_cutoff_sentinel = v end
	else
		A333_switches_engine2_start_pos = v
		if A320_eng_master.ext[e] then engine2_starter_cutoff_sentinel = v end
	end
end

function A320_eng_master_levers()
	local m = A320_eng_master
	for e = 1, 2 do
		local xp = simDR_eng_master_sw[e - 1] >= 0.5 and 1 or 0
		if m.pos[e] == nil then m.pos[e], m.tar[e], m.last[e] = xp, xp, xp end
		-- X-Plane's master changed (also by the command at the detent): the lever goes there
		if xp ~= m.last[e] then
			m.last[e] = xp
			if m.phase[e] == 0 and xp ~= m.tar[e] then
				m.tar[e] = xp
				m.ext[e] = true
			end
		end
		if m.phase[e] == 0 and m.pos[e] ~= m.tar[e] then m.phase[e] = 1 end
		if m.phase[e] == 1 then
			m.lift[e] = math.min(A320_EM_LIFT, m.lift[e] + A320_EM_LIFT * SIM_PERIOD / A320_EM_T_LIFT)
			if m.lift[e] >= A320_EM_LIFT then m.phase[e] = 2 end
		elseif m.phase[e] == 2 then
			local step = SIM_PERIOD / A320_EM_T_MOVE
			if m.tar[e] > m.pos[e] then m.pos[e] = math.min(m.tar[e], m.pos[e] + step)
			else m.pos[e] = math.max(m.tar[e], m.pos[e] - step) end
			if m.pos[e] == m.tar[e] then m.phase[e] = 3 end
		elseif m.phase[e] == 3 then
			if m.pos[e] ~= m.tar[e] then
				m.phase[e] = 1
			else
				m.lift[e] = math.max(0, m.lift[e] - A320_EM_LIFT * SIM_PERIOD / A320_EM_T_LIFT)
				if m.lift[e] <= 0 then
					m.phase[e] = 0
					if xp == m.tar[e] then m.ext[e] = true end
					A320_eng_master_commit(e, m.tar[e])
					m.ext[e] = false
				end
			end
		end
	end
	A320_eng1_master_anim = m.pos[1]
	A320_eng2_master_anim = m.pos[2]
	A320_eng1_master_lift = m.lift[1]
	A320_eng2_master_lift = m.lift[2]
end

function A333_engine_starter_cutoff_sentinel()

	if engine1_starter_cutoff_sentinel == 0 then
		if A333_switches_engine1_start_pos == 1 and A333_switches_engine1_start_lift == 0 then
			simCMD_engine1_start:once()
			simDR_eng1_fuel_pump_tog = 1
			engine1_starter_cutoff_sentinel = 1
		elseif A333_switches_engine1_start_pos ~= 1 and A333_switches_engine1_start_lift ~= 0 then
		end
	end

	if engine1_starter_cutoff_sentinel == 1 then
		if A333_switches_engine1_start_pos == 0 and A333_switches_engine1_start_lift == 0 then
			simCMD_engine1_cutoff:once()
			simDR_eng1_fuel_pump_tog = 0
			engine1_starter_cutoff_sentinel = 0
		elseif A333_switches_engine1_start_pos ~= 0 and A333_switches_engine1_start_lift ~= 0 then
		end
	end

	if engine2_starter_cutoff_sentinel == 0 then
		if A333_switches_engine2_start_pos == 1 and A333_switches_engine2_start_lift == 0 then
			simCMD_engine2_start:once()
			simDR_eng2_fuel_pump_tog = 1
			engine2_starter_cutoff_sentinel = 1
		elseif A333_switches_engine2_start_pos ~= 1 and A333_switches_engine2_start_lift ~= 0 then
		end
	end

	if engine2_starter_cutoff_sentinel == 1 then
		if A333_switches_engine2_start_pos == 0 and A333_switches_engine2_start_lift == 0 then
			simCMD_engine2_cutoff:once()
			simDR_eng2_fuel_pump_tog = 0
			engine2_starter_cutoff_sentinel = 0
		elseif A333_switches_engine2_start_pos ~= 0 and A333_switches_engine2_start_lift ~= 0 then
		end
	end


	if engine1_starter_lift_flag == 0 then
		if A333_switches_engine1_start_lift < 0.0035 then
			if A333_switches_engine1_start_pos ~= 0 and A333_switches_engine1_start_pos ~= 1 then
				if A333_switches_engine1_start_pos < 0.5 then
					A333_switches_engine1_start_pos = 0
					A333_switches_engine1_start_lift = 0
				elseif A333_switches_engine1_start_pos >= 0.5 then
					A333_switches_engine1_start_pos = 1
					A333_switches_engine1_start_lift = 0
				end
			end
		end
	elseif engine1_starter_lift_flag == 1 then
		engine1_starter_lift_flag = 0
	end


	if engine2_starter_lift_flag == 0 then
		if A333_switches_engine2_start_pos ~= 0 and A333_switches_engine2_start_pos ~= 1 then
			if A333_switches_engine2_start_lift < 0.0035 then
				if A333_switches_engine2_start_pos < 0.5 then
					A333_switches_engine2_start_pos = 0
					A333_switches_engine2_start_lift = 0
				elseif A333_switches_engine2_start_pos >= 0.5 then
					A333_switches_engine2_start_pos = 1
					A333_switches_engine2_start_lift = 0
				end
			end
		end
	elseif engine2_starter_lift_flag == 1 then
		engine2_starter_lift_flag = 0
	end


end


function A333_ESS_BUS_manager()
	--[[

	AC ESS FEED PUSHBUTTON SWITCH, FCOM1, PDF PAGE 466:

	NORMAL: The AC ESS BUS is normally supplied from AC BUS1.
	It is automatically supplied by AC BUS 2 when AC BUS 1 is lost.

	ALTN: The AC ESS BUS is supplied from AC BUS2.

	FAULT: It Comes on amber,and ECAM caution comes on when the AC ESS BUS is
	not electrically supplied.

	Note : In case of total loss of main generators, the AC ESS BUS is
	automatically supplied by the emergency generator or by the static
	inverter if the emergency generator is not available.

	--]]



	--[[
	if simDR_bus_tie == 0 then
		if AC_ESS_feed_pos == 0 then
			simDR_ESS_bus_assign = 1
		elseif AC_ESS_feed_pos == 1 then
			simDR_ESS_bus_assign = 2
		end
	elseif simDR_bus_tie == 1 then
		simDR_ESS_bus_assign = 3
	end
	--]]

	-- NORM
	if AC_ESS_feed_pos == 0 then
		simDR_ESS_bus_assign = 1
		if simDR_fail_bus0 == 6 or simDR_fail_elec1 == 6 then
			simDR_ESS_bus_assign = 2
		end

	-- ALTN
	elseif AC_ESS_feed_pos == 1 then
		simDR_ESS_bus_assign = 2
		if simDR_fail_bus1 == 6 or simDR_fail_elec2 == 6 then
			simDR_ESS_bus_assign = 1
		end
	end

end

function A333_bus_tie_manager()
	--[[
	FCOM1, PDF Page 468, BUS TIE PUSHBUTTON SWITCH...

	AUTO:
	The three BUS TIE contactors open or close automatically according to
	the priority logic in order to maintain power supply to all AC busses.
	The three contactors close when:
	- only one engine generator supplies the aircraft, or
	- only the APU generator or single ground power unit supplies the aircraft.

	OFF:
	The three BUS TIE contactors open.
	--]]

	-- AUTO (A320): each AC bus has its own engine generator first, then EXT PWR, then the APU generator, then the
	-- other engine generator. The bus tie closes when a side has no engine generator supplying it and another
	-- source can feed it (one engine generator, the APU or the GPU alone), and stays open with both engine
	-- generators supplying. "Supplying" is the generator working (pushbutton ON / line contactor closed, IDG
	-- connected, engine running), not the pushbutton: before, the GEN pushbuttons ON (their normal position) with
	-- the engines stopped kept the bus tie open, so on the GPU or the APU alone AC 2 stayed unpowered (FAC 2 FAULT,
	-- the AC 2 equipment off) until engine 2's generator came on line.
	if bus_tie_pos == 1 then
		local gen1 = simDR_generator1 == 1 and simDR_IDG1_disconnect < 6 and simDR_idg_N2[0] >= 57
		local gen2 = simDR_generator2 == 1 and simDR_IDG2_disconnect < 6 and simDR_idg_N2[1] >= 57
		local apu = simDR_APU_generator == 1 and simDR_APU_running == 1 and simDR_fail_apu < 6
		local ext = simDR_ext_a_status == 1 and simDR_gpu_volts > 100
		simDR_bus_tie = ((not gen1 or not gen2) and (gen1 or gen2 or apu or ext)) and 1 or 0

	-- OFF:
	elseif bus_tie_pos == 0 then
		simDR_bus_tie = 0
	end

end

-- A320: DITCHING closes the pack valves without switching the PACK pushbuttons OFF; when it is
-- released the valves follow the pushbuttons again
A333_ditching_prev = 0
function A333_ditching_mode()

	if A333_ditching_status == 1 then
		simDR_pack1 = 0
		simDR_pack2 = 0
	elseif A333_ditching_prev == 1 then
		simDR_pack1 = A333_switches_pack1_pos >= 0.5 and 1 or 0
		simDR_pack2 = A333_switches_pack2_pos >= 0.5 and 1 or 0
	end
	A333_ditching_prev = A333_ditching_status

end

-- BAROMETERS

function A333_baro_memory()

	if A333_capt_baro_mode == 0 then
		simDR_captain_barometer = A333_capt_baro_knob_pos
	elseif A333_capt_baro_mode == 1 then
		simDR_captain_barometer = 29.92
	end

	if A333_fo_baro_mode == 0 then
		simDR_first_officer_barometer = A333_fo_baro_knob_pos
	elseif A333_fo_baro_mode == 1 then
		simDR_first_officer_barometer = 29.92
	end

end










--[[

-----------------------------------------------------------------------------------------------------------
XPD-12981:

Austin: as per reality, a330 needs to be able to turn OFF the wxr radar to turn ON the terrain-warning-map!

drgluck07@gmail.com: In a real A330, the TERR_ON_ND button turns off the weather radar on the given ND and
turns on the terrain (and vice versa)

Austin: this guy makes a PLUGIN to draw the terrain, so we do NOT need to go to the trouble to draw the
terrain if we dont have time… but we SHOULD support the 'TERR_ON_ND' to at least turn OFF the radar!

that MINISCULE amount of work from US will add realism and let the plugin author do his terrain
collision plugin as well.

and, of course, with that switch functioning, we can drop in our own terrain collision later,
if we feel like it.

-----------------------------------------------------------------------------------------------------------
SIX DIFFERENT DISPLAYS ARE AVAILABLE (FIVE MODES TO DISPLAY NAVIGATION INFORMATION AND ONE TO
DISPLAY ENGINE PRIMARY PARAMETERS).
-----------------------------------------------------------------------------------------------------------
THE NAVIGATION DISPLAY (ND) CAN SHOW A WEATHER RADAR IMAGE IN ALL MODES EXCEPT PLAN.

WHEN THE RADAR IS OPERATING, AND WHEN THE ND IS NOT IN PLAN MODE, THE ND DISPLAYS THE WEATHER RADAR
PICTURE.
-----------------------------------------------------------------------------------------------------------
• EGPWS TERRAIN PICTURE:
THE ND PRESENTS THE EGPWS TERRAIN PICTURE, WHEN THE TERR-ON-ND SWITCH IS SET TO ON, AND THE ND IS NOT
IN PLAN OR ENG (ENGINE: STANDBY PAGE) MODE.

THE TERRAIN PICTURE REPLACES THE WEATHER RADAR IMAGE. TERRAIN DATA IS DISPLAYED INDEPENDENTLY OF THE
AIRCRAFT RELATIVE ALTITUDE. THE TERRAIN APPEARS IN DIFFERENT COLORS AND DENSITIES, DEPENDING ON THE
AIRCRAFT'S ALTITUDE RELATIVE TO THE TERRAIN.
-----------------------------------------------------------------------------------------------------------
In case all ECAM DMC channels fail, each pilot may display the engine standby page on their respective ND.

In case of all DMC ECAM channel failure the engine primary parameters can be displayed on each ND using
the ND selector on the EFIS control panel.
_______________________________________________________________________________________________________________________________________________________________________________________________________________________________________
--|AIRBUS|---------------						sim/cockpit2/EFIS/map_mode(_copilot)		sim/cockpit2/EFIS/map_mode_is_HSI(_copilot)		sim/cockpit2/EFIS/EFIS_terrain_on(_copilot)		sim/cockpit2/EFIS/EFIS_weather_on(_copilot)
laminar/A333/knobs/EFIS_mode_pos_capt(_fo)
_______________________________________________________________________________________________________________________________________________________________________________________________________________________________________
- (1) ROSE LS									0=approach									1												1												1 (0 WHEN TERR-ON-ND)
- (2) ROSE VOR									1=vor										1												1												1 (0 WHEN TERR-ON-ND)
- (3) ROSE NAV									3=nav										1												1												1 (0 WHEN TERR-ON-ND)
- (4) ARC										2=map										0												1												1 (0 WHEN TERR-ON-ND)
- (5) PLAN										4=plan										0												0												0
- (6) ENG (standby page)						---								   			---												0												0
_______________________________________________________________________________________________________________________________________________________________________________________________________________________________________


-----------------------------------------------------------------------------------------------------------
TERR PB SW  (laminar/A333/buttons/gpws/terrain_status (OVERHEAD) / CMD = laminar/A333/buttons/gpws/terr_toggle")
-----------
OFF: INHIBITS THE TERRAIN AWARENESS DISPLAY (TAD) MODE AND TERRAIN CLEARANCE FLOOR (TCF) MODE, BUT DOES NOT
AFFECT THE BASIC GPWS MODE 1 TO 5.
FAULT LIGHT: THIS AMBER LIGHT COMES ON, ALONG WITH AN ECAM CAUTION, IF THE TAD OR TCF MODE FAILS. THE
BASIC GPWS MODE 1 TO MODE 5 ARE STILL OPERATIVE IF THE SYS PUSH BUTTON SWITCH LIGHTS OFF OR FAULT ARE NOT ILLUMINATED.
-----------------------------------------------------------------------------------------------------------



--]]


function A333_EFIS_mode()

	if A333_EFIS_mode_knob_captain > 4 then A333_EFIS_mode_knob_captain = 4 end		-- no ENG position on the A320
	if A333_EFIS_mode_knob_fo > 4 then A333_EFIS_mode_knob_fo = 4 end

	if A333_EFIS_mode_knob_captain == 0 then					-- ROSE LS
		simDR_EFIS_map_mode = 0
		simDR_EFIS_map_HSI_mode = 1
		A333_ECAM_on_EFIS_captain = 0
	elseif A333_EFIS_mode_knob_captain == 1 then				-- ROSE VOR
		simDR_EFIS_map_mode = 1
		simDR_EFIS_map_HSI_mode = 1
		A333_ECAM_on_EFIS_captain = 0
	elseif A333_EFIS_mode_knob_captain == 2 then				-- ROSE NAV
		simDR_EFIS_map_mode = 3
		simDR_EFIS_map_HSI_mode = 1
		A333_ECAM_on_EFIS_captain = 0
	elseif A333_EFIS_mode_knob_captain == 3 then				-- ARC (NAV)
		simDR_EFIS_map_mode = 2
		simDR_EFIS_map_HSI_mode = 0
		A333_ECAM_on_EFIS_captain = 0
	elseif A333_EFIS_mode_knob_captain == 4 then				-- PLAN
		simDR_EFIS_map_mode = 4
		simDR_EFIS_map_HSI_mode = 0
		A333_ECAM_on_EFIS_captain = 0
	elseif A333_EFIS_mode_knob_captain == 5 then				-- ENG
		A333_ECAM_on_EFIS_captain = 1
	end


	if A333_EFIS_mode_knob_fo == 0 then							-- ROSE LS
		simDR_EFIS_map_mode_fo = 0
		simDR_EFIS_map_HSI_mode_fo = 1
		A333_ECAM_on_EFIS_fo = 0
	elseif A333_EFIS_mode_knob_fo == 1 then						-- ROSE VOR
		simDR_EFIS_map_mode_fo = 1
		simDR_EFIS_map_HSI_mode_fo = 1
		A333_ECAM_on_EFIS_fo = 0
	elseif A333_EFIS_mode_knob_fo == 2 then						-- ROSE NAV
		simDR_EFIS_map_mode_fo = 3
		simDR_EFIS_map_HSI_mode_fo = 1
		A333_ECAM_on_EFIS_fo = 0
	elseif A333_EFIS_mode_knob_fo == 3 then						-- ARC (NAV)
		simDR_EFIS_map_mode_fo = 2
		simDR_EFIS_map_HSI_mode_fo = 0
		A333_ECAM_on_EFIS_fo = 0
	elseif A333_EFIS_mode_knob_fo == 4 then						-- PLAN
		simDR_EFIS_map_mode_fo = 4
		simDR_EFIS_map_HSI_mode_fo = 0
		A333_ECAM_on_EFIS_fo = 0
	elseif A333_EFIS_mode_knob_fo == 5 then						-- ENG
		A333_ECAM_on_EFIS_fo = 1
	end

end

function A333_terr_on_nd()

	--[[
	if A333_gpws_terr_status == 0 then			-- laminar/A333/buttons/gpws/terrain_status (OVERHEAD) / CMD = laminar/A333/buttons/gpws/terr_toggle (TERR PB SWITCH)
		simDR_terr_on_nd_capt = 0				-- sim/cockpit2/EFIS/EFIS_terrain_on
		simDR_terr_on_nd_fo = 0					-- sim/cockpit2/EFIS/EFIS_terrain_on_copilot

	elseif A333_gpws_terr_status == 1 then

		if A333_terr_on_nd_capt >= 1 then		-- laminar/A333/buttons/EFIS_terr_on_nd_capt (MAIN PANEL)   /  CMD = sim/instruments/EFIS_terr (TERR-ON-ND SWITCH)
			simDR_terr_on_nd_capt = 1
		elseif A333_terr_on_nd_capt == 0 then
			simDR_terr_on_nd_capt = 0
		end

		if A333_terr_on_nd_fo >= 1 then
			simDR_terr_on_nd_fo = 1
		elseif A333_terr_on_nd_fo == 0 then
			simDR_terr_on_nd_fo = 0
		end

	end
	--]]


	-- REVISION FOR XPD-12981
	-- THE 'GPWS TERR' BUTTON ONLY INHIBITS THE TAD MODE AND TCF MODE.
	-- IT DOES NOT AFFECT BASIC GPWS MODES 1 THRU 5.
	-- IT DOES NOT CONTROL THE TERRAIN 'PICTURE' ON THE ND
	-- THE TERRAIN "PICTURE" ON THE ND IS ONLY CONTROLLED BY THE 'TERR ON ND' BUTTON

	simDR_terr_on_nd_capt = A333_terr_on_nd_capt * ternary(simDR_EFIS_map_mode <= 3, 1, 0)
	simDR_terr_on_nd_fo = A333_terr_on_nd_fo * ternary(simDR_EFIS_map_mode_fo <= 3, 1, 0)

end


function A333_EFIS_wxr_radar()

	--[[
	if A333_weather_radar_switch_pos == 0 then		-- laminar/A333/switches/weather_radar_pos
		simDR_weather_on_capt = 0					-- sim/cockpit2/EFIS/EFIS_weather_on
		simDR_weather_on_fo = 0						-- sim/cockpit2/EFIS/EFIS_weather_on_copilot
	elseif A333_weather_radar_switch_pos ~= 0 then
		if simDR_EFIS_map_mode ~= 4 then			-- sim/cockpit2/EFIS/map_mode  0=approach, 1=vor, 2=map, 3=nav, 4=plan
			simDR_weather_on_capt = 1
		elseif simDR_EFIS_map_mode == 4 then
			simDR_weather_on_capt = 0
		end
		if simDR_EFIS_map_mode_fo ~= 4 then			-- sim/cockpit2/EFIS/map_mode_copilot
			simDR_weather_on_fo = 1
		elseif simDR_EFIS_map_mode_fo == 4 then
			simDR_weather_on_fo = 0
		end
	end
	--]]

	-- REVISION FOR XPD-12981
	-- THE WEATHER RADAR CAN ONLY DISPLAYED WHEN THE 'TERR ON ND' BUTTON IS 'OFF'

	local terr_on_nd_capt_off = 1 - simDR_terr_on_nd_capt
	simDR_weather_on_capt = math.abs(A333_weather_radar_switch_pos) * terr_on_nd_capt_off * ternary(simDR_EFIS_map_mode <= 3, 1, 0)

	local terr_on_nd_fo_off = 1 - simDR_terr_on_nd_fo
	simDR_weather_on_fo = math.abs(A333_weather_radar_switch_pos) * terr_on_nd_fo_off * ternary(simDR_EFIS_map_mode_fo <= 3, 1, 0)

end












-- FLIGHT RECORDERS GROUND ON

-- A320: with GND CTL in AUTO the CVR and DFDR run in flight, with an engine running, for the first
-- 5 minutes after the aircraft is powered and for 5 minutes after the last engine shutdown.
-- active_mode: 1 GND CTL ON, 2 running in AUTO, 0 off.
-- RAM AIR: the ram air inlet opens with the pushbutton ON unless DITCHING is on; with less than
-- 1 psi differential pressure the outflow valve opens too (X-Plane dump to altitude while it lasts)
simDR_ram_dp				= find_dataref("sim/cockpit2/pressurization/indicators/pressure_diffential_psi")
simDR_ram_dump				= find_dataref("sim/cockpit2/pressurization/actuators/dump_to_altitude_on")
A333_ram_outflow_open = nil	-- nil: the first frame sets the dump (also after a script reload)
A333_ram_air_pb = false
function A333_ram_air()
	local valve = A333_switches_ram_air_pos >= 1 and A333_ditching_status == 0
	A333_status_ram_air_valve = valve and 1 or 0
	local outflow = valve and simDR_ram_dp < 1
	if outflow ~= A333_ram_outflow_open then
		simDR_ram_dump = outflow and 1 or 0
		A333_ram_outflow_open = outflow
	end
end

-- OXYGEN: MASK MAN ON in AUTO (guard closed) drops the passenger masks by itself above 14000 ft
-- cabin altitude; PASSENGER SYS ON follows the passenger oxygen (sim/operation/failures/rel_pass_o2_on)
function A333_pax_oxy_auto()
	if simDR_oxy_cabin_alt > 14000 and simDR_pax_oxy_fail ~= 6 then
		simCMD_pax_oxy_drop:once()
	end
end

function A333_flight_recorders()

	local r = A333_rcdr
	local powered = simDR_rcdr_bus_volts[0] > 20 or simDR_rcdr_bus_volts[1] > 20 or simDR_rcdr_bus_volts[2] > 20 or simDR_rcdr_bus_volts[3] > 20
	r.power_time = powered and r.power_time + SIM_PERIOD or 0
	local engines = simDR_engine1_running == 1 or simDR_engine2_running == 1
	r.shutdown_time = engines and 0 or r.shutdown_time + SIM_PERIOD
	local auto = simDR_gear_on_ground == 0 or engines or r.power_time < 300 or r.shutdown_time < 300
	local energized = powered and (r.gnd_ctl or auto)
	A333DR_rcdr_energized = energized and 1 or 0
	A333_flight_recorder_mode_on = r.gnd_ctl and 1 or ((powered and auto) and 2 or 0)
	if simDR_gear_on_ground == 0 then A333DR_rcdr_cvr_erased = 0 end	-- recording again in flight
	A333DR_rcdr_cvr_test_tone = (r.test_held and A333_rcdr_ground_test_ok()) and 1 or 0

end

-- A320 HYDRAULIC PUMPS (acf: ENG 1 pump green, ENG 2 pump yellow, PTU green <-> yellow)
-- There is no green elec pump. The BLUE elec pump runs in AUTO when an engine
-- runs and AC power is available, or with the maintenance panel's BLUE PUMP OVRD ON (on the
-- ground with no engine running); the YELLOW elec pump runs when its P/B is ON.
function A333_hyd_elec_pumps()
	local ac_power = simDR_bus1_volts > 20 or simDR_bus2_volts > 20
	local engine_running = simDR_eng1_burning_fuel == 1 or simDR_eng2_burning_fuel == 1

	simDR_elec_hyd_green = 0
	simDR_elec_hyd_blue = ternary(A333_elec_pump_blue_tog_pos >= 1 and ac_power and (engine_running or A333DR_maint_blue_ovrd == 1), 1, 0)
	simDR_elec_hyd_yellow = ternary(A333_elec_pump_yellow_tog_pos >= 1 and ac_power, 1, 0)

	-- PTU P/B (the A330 green electric pump pushbutton): AUTO arms the PTU (X-Plane sets 2 while
	-- it runs), OFF switches it off. As on the A320 it is inhibited during the first engine
	-- start: on the ground with the parking brake set and one engine running.
	local one_engine = (simDR_eng1_burning_fuel == 1) ~= (simDR_eng2_burning_fuel == 1)
	local ptu_inhibit = simDR_hyd_on_ground == 1 and simDR_parking_brake > 0.5 and one_engine
	if A333_elec_pump_green_tog_pos >= 1 and not ptu_inhibit then
		if simDR_hyd_PTU == 0 then
			simDR_hyd_PTU = 1
		end
	else
		simDR_hyd_PTU = 0
	end

	-- RAT: the guard moves, and the RAT deploys by itself with AC BUS 1 and 2 lost in flight
	-- above 100 kt
	local g = A333DR_rat_guard_pos
	local step = 4 * SIM_PERIOD
	if A333DR_rat_guard > g then g = math.min(1, g + step) elseif A333DR_rat_guard < g then g = math.max(0, g - step) end
	A333DR_rat_guard_pos = g
	g = A333DR_blue_pump_guard_pos
	if A333DR_blue_pump_guard > g then g = math.min(1, g + step) elseif A333DR_blue_pump_guard < g then g = math.max(0, g - step) end
	A333DR_blue_pump_guard_pos = g
	g = A333DR_idg1_guard_pos
	if A333DR_idg1_guard > g then g = math.min(1, g + step) elseif A333DR_idg1_guard < g then g = math.max(0, g - step) end
	A333DR_idg1_guard_pos = g
	g = A333DR_idg2_guard_pos
	if A333DR_idg2_guard > g then g = math.min(1, g + step) elseif A333DR_idg2_guard < g then g = math.max(0, g - step) end
	A333DR_idg2_guard_pos = g
	if A333_emer_page_pulse == 2 then
		A333_ecam_button_elec_CMDhandler(0, 0)
	elseif A333_emer_page_pulse == 1 then
		A333_ecam_button_elec_CMDhandler(2, 0)
	end
	A333_emer_page_pulse = math.max(0, A333_emer_page_pulse - 1)
	g = A333DR_ram_air_guard_pos
	if A333DR_ram_air_guard > g then g = math.min(1, g + step) elseif A333DR_ram_air_guard < g then g = math.max(0, g - step) end
	A333DR_ram_air_guard_pos = g
	g = A333DR_call_emer_guard_pos
	if A333DR_call_emer_guard > g then g = math.min(1, g + step) elseif A333DR_call_emer_guard < g then g = math.max(0, g - step) end
	A333DR_call_emer_guard_pos = g
	g = A333DR_oxy_mask_guard_pos
	if A333DR_oxy_mask_guard > g then g = math.min(1, g + step) elseif A333DR_oxy_mask_guard < g then g = math.max(0, g - step) end
	A333DR_oxy_mask_guard_pos = g
	g = A333DR_evac_guard_pos
	if A333DR_evac_guard > g then g = math.min(1, g + step) elseif A333DR_evac_guard < g then g = math.max(0, g - step) end
	A333DR_evac_guard_pos = g
	g = A333_evac_capt_purs_anim											-- the lever snaps over in 0.1 s
	if A333_evac_capt_purs_pos > g then g = math.min(1, g + 10 * SIM_PERIOD) elseif A333_evac_capt_purs_pos < g then g = math.max(0, g - 10 * SIM_PERIOD) end
	A333_evac_capt_purs_anim = g
	g = A333DR_emer_gen_test_guard_pos
	if A333DR_emer_gen_test_guard > g then g = math.min(1, g + step) elseif A333DR_emer_gen_test_guard < g then g = math.max(0, g - step) end
	A333DR_emer_gen_test_guard_pos = g
	g = A333DR_emer_man_on_guard_pos
	if A333DR_emer_man_on_guard > g then g = math.min(1, g + step) elseif A333DR_emer_man_on_guard < g then g = math.max(0, g - step) end
	A333DR_emer_man_on_guard_pos = g
	if simDR_hyd_on_ground == 0 and simDR_hyd_ias > 100 and simDR_bus1_volts < 20 and simDR_bus2_volts < 20 then
		A333_rat_commanded = true
		simDR_ram_air_turbine = 1
	end
	if not A333_rat_commanded and (simDR_ram_air_turbine == 1 or simDR_rat_switch == 1 or simDR_rat_fail_on == 1) then
		simDR_ram_air_turbine = 0
		simDR_rat_switch = 0
		simDR_rat_fail_on = 0
	end
end

-- Keeps roll trim at zero whatever sets it (trim axis, other plugins).
function A333_no_roll_trim()
	if simDR_aileron_trim ~= 0 then
		simDR_aileron_trim = 0
	end
end

-- NOSE WHEEL STEERING, as on the A320. The nose wheel is steered here through
-- override_wheel_steer when it is available: A/SKID & N/W STRG on, on the ground, yellow
-- hydraulics and at least one engine running (the towing lever is not modelled):
--   tillers: the two are not linked; their inputs add up, up to 75 deg up to 20 kt,
--     fading out to 0 at 150 kt (the A320's fade out ends at 70 kt; longer here at the user's request, so the
--     tiller still helps, ever weaker, on a fast taxi / the take-off roll). Spring-loaded: a tiller left alone for 0.3 s returns to
--     centre (so a turn needs a held drag or steady wheel steps, as on the real tiller)
--   pedals: up to 6 deg up to 40 kt, fading out to 0 at 130 kt; disconnected while either
--     PEDALS DISC pushbutton (one on each tiller) is held
--   the nose wheel follows at up to 20 deg/s (hydraulic actuator)
--   a hardware tiller: X-Plane's joystick axis "Nosewheel tiller" (mapped axis 37), -1 .. 1 = 75 deg left .. right,
--     added to the cockpit tillers (it is not seen by X-Plane's own steering, which this script overrides)
--   laminar/A333/controls/rudder_tiller (not on the A320; off by default, the choice kept for the next flights in
--     Output/preferences/a320 tiller.txt): 1 (command rudder_tiller_toggle) the rudder / yaw axis also works the
--     tiller, for a joystick without a spare tiller axis; 2 (command roll_tiller_toggle) the sidestick's roll works it on
--     the ground, for the mouse as the sidestick: as the tiller fully up to 20 kt and fading out at 40 kt, and as the
--     pedals (6 deg) from there
--   laminar/A333/controls/tiller_left / tiller_right: keys, the tiller turns while held and springs back when let go
-- Otherwise X-Plane has the nose wheel (free castor with N/W STRG off; towing / pushback
-- with the engines off; the autopilot during roll-out). The switch also switches the
-- anti-skid (acf_has_abs); autobrake cannot be armed while it is off.
A333_nws_overriding = 0
A333_nws_angle = 0
A333_nws_rate = 20		-- deg/s, hydraulic steering actuator
A333_rudder_tiller = create_dataref("laminar/A333/controls/rudder_tiller", "number")
-- the rudder / roll as tiller choice, kept in X-Plane's Output/preferences (XLua runs in the X-Plane folder)
local TILLER_OPTION_FILE = "Output/preferences/a320 tiller.txt"
function A333_tiller_option_save()
	local f = io.open(TILLER_OPTION_FILE, "w")
	if f then
		f:write(string.format("rudder_tiller=%d\n", A333_rudder_tiller))
		f:close()
	end
end
do
	local f = io.open(TILLER_OPTION_FILE, "r")
	if f then
		local v = tonumber(string.match(f:read("*a") or "", "rudder_tiller=(%d)"))
		f:close()
		if v == 1 or v == 2 then A333_rudder_tiller = v end
	end
end
A333_tiller_hw_deg = create_dataref("laminar/A333/controls/tiller_hw_deg", "number")	-- the hardware tiller axis (deg)
A333_tiller_capt_anim = create_dataref("laminar/A333/controls/tiller_capt_anim", "number")	-- the captain's hand wheel drawn: mouse + hardware

-- tiller = {deg, last (value written here), touched (time of the last turn)}
A333_tiller_capt = {last = 0, touched = 0}
A333_tiller_fo = {last = 0, touched = 0}

function A333_tiller_spring(deg, tiller)
	if deg ~= tiller.last then
		tiller.touched = simDR_running_time
	end
	if simDR_gear_on_ground == 0 or simDR_running_time - tiller.touched > 0.3 then
		local step = 150 * SIM_PERIOD
		if deg > step then deg = deg - step elseif deg < -step then deg = deg + step else deg = 0 end
	end
	deg = math.max(-75, math.min(75, deg))
	tiller.last = deg
	return deg
end

function A333_nose_wheel_steering()
	if simDR_has_antiskid ~= simDR_nosewheel_steer_on then
		simDR_has_antiskid = simDR_nosewheel_steer_on
	end
	A333_tiller_capt_deg = A333_tiller_spring(A333_tiller_capt_deg, A333_tiller_capt)
	A333_tiller_fo_deg = A333_tiller_spring(A333_tiller_fo_deg, A333_tiller_fo)
	local hw = 0
	-- the axis value is used whatever joy_mapped_axis_avail says: it dropped to 0 now and then with a tiller axis
	-- assigned and moved (the nose wheel ran back to centre); without a tiller axis the value stays 0
	hw = simDR_joy_axis_value[37] * 75
	-- the rudder as a tiller is a pedal input: PEDALS DISC (either tiller) disconnects it too
	local pedals_disc = math.max(A333_pedals_disc_capt_pos, A333_pedals_disc_fo_pos)
	if A333_rudder_tiller == 1 then
		hw = hw + simDR_rudder_pedals * 75 * (1 - pedals_disc)
	end
	-- the sidestick's roll as the tiller, on the ground only: full up to 20 kt, none from 40 kt (so a crosswind roll
	-- input on the take-off roll does not swing the nose wheel); above that it steers as the pedals do (below)
	local roll_pedal = 0
	if A333_rudder_tiller == 2 and simDR_gear_on_ground == 1 then
		local kts = simDR_aircraft_groundspeed * 1.94384
		hw = hw + simDR_yoke_roll * 75 * math.max(0, math.min(1, (40 - kts) / 20))
		roll_pedal = simDR_yoke_roll				-- PEDALS DISC applies below, with the pedals
	end
	-- the tiller keys: turned while held, back to centre when let go
	local k = A333_tiller_key
	if k.dir ~= 0 then
		k.deg = math.max(-75, math.min(75, k.deg + k.dir * 50 * SIM_PERIOD))
	else
		local step = 150 * SIM_PERIOD
		if k.deg > step then k.deg = k.deg - step elseif k.deg < -step then k.deg = k.deg + step else k.deg = 0 end
	end
	hw = hw + k.deg
	A333_tiller_hw_deg = math.max(-75, math.min(75, hw))
	A333_tiller_capt_anim = math.max(-75, math.min(75, A333_tiller_capt_deg + A333_tiller_hw_deg))
	A333_tiller_deg = math.max(-75, math.min(75, A333_tiller_capt_deg + A333_tiller_fo_deg + A333_tiller_hw_deg))

	local engine_running = simDR_eng1_burning_fuel == 1 or simDR_eng2_burning_fuel == 1
	local available = simDR_nosewheel_steer_on == 1 and simDR_gear_on_ground == 1
		and simDR_yellow_hyd_press >= 1500 and engine_running and simDR_ap_servos_on == 0
	if available then
		local kts = simDR_aircraft_groundspeed * 1.94384
		local tiller_authority = math.max(0, math.min(1, (150 - kts) / 130))
		local pedal_authority = math.max(0, math.min(1, (130 - kts) / 90)) * (1 - pedals_disc)
		local pedal_in = math.max(-1, math.min(1, simDR_rudder_pedals + roll_pedal))
		local target = math.max(-75, math.min(75, A333_tiller_deg * tiller_authority + pedal_in * 6 * pedal_authority))
		if A333_nws_overriding == 0 then
			A333_nws_angle = simDR_nose_tire_steer	-- take over from where X-Plane left the wheel
		end
		local step = A333_nws_rate * SIM_PERIOD
		A333_nws_angle = A333_nws_angle + math.max(-step, math.min(step, target - A333_nws_angle))
		simDR_override_wheel_steer = 1
		A333_nws_overriding = 1
		simDR_nose_tire_steer = A333_nws_angle
	elseif A333_nws_overriding == 1 then
		simDR_override_wheel_steer = 0
		A333_nws_overriding = 0
	end
end

-- Seat armrests fold up / down at about one second end to end.
function A333_armrests()
	local step = SIM_PERIOD
	local function move(pos, target)
		if pos < target then return math.min(target, pos + step) elseif pos > target then return math.max(target, pos - step) end
		return pos
	end
	A333_armrest_capt_in_pos = move(A333_armrest_capt_in_pos, A333_armrest_target.capt_in)
	A333_armrest_capt_out_pos = move(A333_armrest_capt_out_pos, A333_armrest_target.capt_out)
	A333_armrest_fo_in_pos = move(A333_armrest_fo_in_pos, A333_armrest_target.fo_in)
	A333_armrest_fo_out_pos = move(A333_armrest_fo_out_pos, A333_armrest_target.fo_out)
end

-- SPEEDBRAKE INHIBITION, as on the A320: the speedbrakes retract and cannot be extended with
-- flaps FULL, a thrust lever above MCT (FADEC in the TOGA range), alpha floor / alpha
-- protection (X-Plane's Airbus low-speed condition), an elevator fault or SEC 1 and SEC 3 both
-- off (SEC 1 + 3 fault). On the aircraft the lever stays out while the surfaces retract; in
-- X-Plane lever and surfaces are one, so the lever goes back to RET. ARMED (-0.5, ground
-- spoilers) is left alone. There is no speed limit on the A320 speedbrakes (up to VMO / MMO).
A333_speedbrake_inhibited = 0

function A333_speedbrake_inhibit()
	local inhibit = simDR_sb_flap_handle > 0.99
		or simDR_sb_fadec_mode[0] == 3 or simDR_sb_fadec_mode[1] == 3
		or simDR_sb_alpha_warn_1 == 1 or simDR_sb_alpha_warn_2 == 1
		or simDR_sb_elev_fail_up == 6 or simDR_sb_elev_fail_dn == 6
		or (A333_sec1_pos == 0 and A333_sec3_pos == 0)
	A333_speedbrake_inhibited = inhibit and 1 or 0
	if inhibit and simDR_sb_speedbrake_ratio > 0 then
		simDR_sb_speedbrake_ratio = 0
	end
end

-- A320 ND range is 10-320 NM: stops the range knobs at 320 (step 5). The A330's
-- 640 NM step stays in map_range_steps, but the knob animation has no position for it.
function A333_map_range_limit()
	if simDR_EFIS_map_range_capt > 5 then
		simDR_EFIS_map_range_capt = 5
	end
	if simDR_EFIS_map_range_fo > 5 then
		simDR_EFIS_map_range_fo = 5
	end
end

-- Catches a gear lever moved up on the ground by anything other than the
-- replaced commands (hardware lever, other plugins): only a lever that was down. A lever already up at the
-- touchdown (left up after a gravity extension) stays up, as on the A320, until the crew sets it down.
A333_gear_lever_prev = 1
function A333_gear_lever_lock()
	if simDR_gear_handle_down == 0 and A333_gear_lever_prev == 1 and A333_gear_lever_locked_down() then
		simDR_gear_handle_down = 1
	end
	A333_gear_lever_prev = simDR_gear_handle_down
end

function A333_aircraft_is_parked()
	return simDR_gear_on_ground == 1 and simDR_aircraft_groundspeed < 0.05
end

-- GPU connect / disconnect (tablet GPU key, laminar/A333/ground/GPU_connect_toggle, the autostart): asks X-Plane's
-- ground services for its ground power unit (only while parked) or sends it away. Only X-Plane's unit supplies the
-- buses (before, this only set EXT PWR AVAIL: with EXT PWR on, the buses stayed on the batteries).
function A333_GPU_connect_toggle()
	if A333_gpu_requested or A333_aircraft_is_parked() then
		simCMD_gpu_request:once()			-- sim_gpu_request_afterCMDhandler keeps A333_gpu_requested
	end
end

-- The GPU is connected (EXT PWR AVAIL) while X-Plane's ground power unit supplies, the aircraft parked.
function A333_GPU_avail()

	if A333_gpu_requested == nil then A333_gpu_requested = simDR_gpu_volts > 100 end
	-- X-Plane took its unit away by itself (e.g. the aircraft moved): not asked for any more
	if simDR_gpu_volts > 100 then A333_gpu_seen = true
	elseif A333_gpu_seen then A333_gpu_seen, A333_gpu_requested, A333_gpu_on_pending = false, false, false end
	A333_status_GPU_connected = (simDR_gpu_volts > 100 and A333_aircraft_is_parked()) and 1 or 0

	A333_status_GPU_avail = A333_status_GPU_connected
	if A333_status_GPU_avail == 1 and A333_gpu_on_pending then
		A333_gpu_on_pending = false
		if simDR_ext_a_status == 0 then simCMD_gpu_on:once() end
	end

	if A333_status_GPU_avail == 0 then
		simDR_ext_a_status = 0
	end

--[[

 	Disabled for now. Without a more comprehensive electrical system,
	there isn't a way to manage the automatic handoff / bus bars / connectors etc.

	if simDR_gen1_amps > 5 or simDR_gen2_amps > 5 then
		simDR_ext_a_status = 0
	elseif simDR_gen1_amps <= 5 and simDR_gen2_amps <= 5 then
	end

]]--

end

A320_CDLS_DENY_TIME = 300
A320_CDLS_EMER_DELAY = 30
A320_CDLS_EMER_OPEN = 5
A320_cdls = {now = 0, deny = 0, emergency = 0, emer_open = 0, chime = 0, chime_t = 0, last_key = -10}

-- CDLS: door latches locked in NORM; unlocked with UNLOCK held, after an emergency request that was not
-- rejected, or without power (DC 1; the latches fail unlocked, FAULT). OPEN: door open or unlocked.
-- laminar/A333/status/cockpit_door_locked 0 unlocked, 1 locked, 2 locked with access denied.
function A333_cockpit_door_lock()
	local st = A320_cdls
	local dt = SIM_PERIOD
	st.now = st.now + dt
	local powered = A320DR_cdss_dc > 0.5
	st.deny = math.max(0, st.deny - dt)
	if st.emergency > 0 then
		st.emergency = math.max(0, st.emergency - dt)
		st.chime_t = st.chime_t - dt
		if st.chime_t <= 0 then st.chime = 1; st.chime_t = 2 end
		if st.emergency == 0 then st.emer_open = A320_CDLS_EMER_OPEN end
	end
	st.emer_open = math.max(0, st.emer_open - dt)
	local unlocked = not powered or A333_cockpit_door_lock_pos == 1 or st.emer_open > 0
	if unlocked then A333_door_locked_status = 0 elseif st.deny > 0 then A333_door_locked_status = 2 else A333_door_locked_status = 1 end
	A320_cdls_fault = powered and 0 or 1
	A320_cdls_open = (unlocked or simDR_cockpit_door > 0 or A320DR_ckd_leaf_sw > 0) and 1 or 0
	A320_cdls_chime = st.chime
	st.chime = 0
	A333_manipulator_show_hide_sts = (unlocked or simDR_cockpit_door > 0 or A320DR_ckd_leaf_sw > 0) and 0 or 1
end

function A333_audio_sel_volume()

	if A333DR_audio_panel_capt_voice_status == 0 then

		simDR_capt_com1_volume = A333DR_audio_panel_capt_volume_0
		simDR_capt_com2_volume = A333DR_audio_panel_capt_volume_1
		simDR_capt_LS_volume = A333DR_audio_panel_capt_volume_7
		simDR_capt_nav1_volume = A333DR_audio_panel_capt_volume_9
		simDR_capt_nav2_volume = A333DR_audio_panel_capt_volume_10
		simDR_capt_adf1_volume = A333DR_audio_panel_capt_volume_11
		simDR_capt_adf2_volume = A333DR_audio_panel_capt_volume_12
		simDR_capt_marker_volume = A333DR_audio_panel_capt_volume_8

	elseif A333DR_audio_panel_capt_voice_status == 1 then

		simDR_capt_com1_volume = A333DR_audio_panel_capt_volume_0
		simDR_capt_com2_volume = A333DR_audio_panel_capt_volume_1
		simDR_capt_LS_volume = 0
		simDR_capt_nav1_volume = 0
		simDR_capt_nav2_volume = 0
		simDR_capt_adf1_volume = 0
		simDR_capt_adf2_volume = 0
		simDR_capt_marker_volume = A333DR_audio_panel_capt_volume_8

	end

	if A333DR_audio_panel_fo_voice_status == 0 then

		simDR_fo_com1_volume = A333DR_audio_panel_fo_volume_0
		simDR_fo_com2_volume = A333DR_audio_panel_fo_volume_1
		simDR_fo_LS_volume = A333DR_audio_panel_fo_volume_7
		simDR_fo_nav1_volume = A333DR_audio_panel_fo_volume_9
		simDR_fo_nav2_volume = A333DR_audio_panel_fo_volume_10
		simDR_fo_adf1_volume = A333DR_audio_panel_fo_volume_11
		simDR_fo_adf2_volume = A333DR_audio_panel_fo_volume_12
		simDR_fo_marker_volume = A333DR_audio_panel_fo_volume_8

	elseif A333DR_audio_panel_fo_voice_status == 1 then

		simDR_fo_com1_volume = A333DR_audio_panel_fo_volume_0
		simDR_fo_com2_volume = A333DR_audio_panel_fo_volume_1
		simDR_fo_LS_volume = 0
		simDR_fo_nav1_volume = 0
		simDR_fo_nav2_volume = 0
		simDR_fo_adf1_volume = 0
		simDR_fo_adf2_volume = 0
		simDR_fo_marker_volume = A333DR_audio_panel_fo_volume_8

	end

	-- the radios are heard on the loudspeakers: each pilot's LOUD SPEAKER knob (OFF .. MAX) sets his side's volumes
	-- (the aural alerts and voice messages are not on these)
	local lc, lf = A320DR_ilcp_capt_loud, A320DR_ilcp_fo_loud
	simDR_capt_com1_volume, simDR_capt_com2_volume = simDR_capt_com1_volume * lc, simDR_capt_com2_volume * lc
	simDR_capt_LS_volume, simDR_capt_nav1_volume, simDR_capt_nav2_volume = simDR_capt_LS_volume * lc, simDR_capt_nav1_volume * lc, simDR_capt_nav2_volume * lc
	simDR_capt_adf1_volume, simDR_capt_adf2_volume, simDR_capt_marker_volume = simDR_capt_adf1_volume * lc, simDR_capt_adf2_volume * lc, simDR_capt_marker_volume * lc
	simDR_fo_com1_volume, simDR_fo_com2_volume = simDR_fo_com1_volume * lf, simDR_fo_com2_volume * lf
	simDR_fo_LS_volume, simDR_fo_nav1_volume, simDR_fo_nav2_volume = simDR_fo_LS_volume * lf, simDR_fo_nav1_volume * lf, simDR_fo_nav2_volume * lf
	simDR_fo_adf1_volume, simDR_fo_adf2_volume, simDR_fo_marker_volume = simDR_fo_adf1_volume * lf, simDR_fo_adf2_volume * lf, simDR_fo_marker_volume * lf

end

-- AUTO BLEED MANAGEMENT

local eng1_bleed_target = 0
local eng2_bleed_target = 0

function A333_bleed_switching_mgmt()


A333_test = apu_bleed_sentinel

	if A333_eng1_bleed_memory == 0 then
		eng1_bleed_target = 0
	elseif A333_eng1_bleed_memory == 1 then
		if simDR_apu_bleed == 0 then
			if simDR_engine1_starter_running == 0 then
				eng1_bleed_target = 1
			elseif simDR_engine1_starter_running == 1 then
				eng1_bleed_target = 0
			end
		elseif simDR_apu_bleed == 1 then
			eng1_bleed_target = 0
		end
	end

	if A333_eng2_bleed_memory == 0 then
		eng2_bleed_target = 0

	elseif A333_eng2_bleed_memory == 1 then

		if simDR_isol_valve_right == 0 then
			if simDR_engine2_starter_running == 0 then
				eng2_bleed_target = 1
			elseif simDR_engine2_starter_running == 1 then
				eng2_bleed_target = 0
			end
		elseif simDR_isol_valve_right == 1 then
			if simDR_apu_bleed == 0 then
				if simDR_engine2_starter_running == 0 then
					eng2_bleed_target = 1
				elseif simDR_engine2_starter_running == 1 then
					eng2_bleed_target = 0
				end
			elseif simDR_apu_bleed == 1 then
				eng2_bleed_target = 0
			end
		end

	end

	if eng1_bleed_target ~= simDR_eng1_bleed then
		simDR_eng1_bleed = eng1_bleed_target
	end

	if eng2_bleed_target ~= simDR_eng2_bleed then
		simDR_eng2_bleed = eng2_bleed_target
	end


end

function A333_apu_bleed()

	if simDR_apu_N1 >= 95 then
		simDR_apu_bleed	= 1
		apu_bleed_sentinel = 0
	elseif simDR_apu_N1 < 95 then
		simDR_apu_bleed	= 0
	end

end


function A333_brake_fan_mgmt()

		if simDR_gear_status2 ~= 1 and simDR_gear_status3 ~= 1 then
			if simDR_brake_fan == 1 then
				simDR_brake_fan = 0
			elseif simDR_brake_fan == 0 then
			end
		elseif simDR_gear_status2 == 1 or simDR_gear_status3 == 1 then
			if simDR_brake_fan == brake_fan_request then
			elseif simDR_brake_fan ~= brake_fan_request then
				simDR_brake_fan = brake_fan_request
			end
		end

end

function A333_annunciator_brightness_set()

	if annun_flag == 1 then
		if simDR_sun_pitch > -1.5 then
			A333_ann_light_switch_pos = 1
		elseif simDR_sun_pitch <= -1.5 then
			A333_ann_light_switch_pos = 0
		end
		annun_flag = 0
	end

end


----- MONITOR AI FOR AUTO-BOARD CALL ----------------------------------------------------
function A333_switches_monitor_AI()

    if A333DR_init_switches_CD == 1 then
        A333_set_switches_all_modes()
        A333_set_switches_CD()
        A333DR_init_switches_CD = 2
    end

end


----- SET STATE FOR ALL MODES -----------------------------------------------------------
function A333_set_switches_all_modes()

	A333_night_mode_timer = function()
		annun_flag = 1
	end

	A333_guard_cover_pos_target[3] = 0
	A333_guard_cover_pos_target[8] = 0
	A333_guard_cover_pos_target[9] = 0

	A333DR_init_switches_CD = 0

	A333_door_locked_status = 1

	A333_capt_baro_knob_pos = simDR_captain_barometer
	A333_fo_baro_knob_pos = simDR_first_officer_barometer

	simDR_EFIS_airport_on_capt = 0
	simDR_EFIS_fix_on_capt = 0
	simDR_EFIS_vor_on_capt = 0
	simDR_EFIS_ndb_on_capt = 0
	simDR_EFIS_cstr_on_capt = 0

	simDR_EFIS_airport_on_fo = 0
	simDR_EFIS_fix_on_fo = 0
	simDR_EFIS_vor_on_fo = 0
	simDR_EFIS_ndb_on_fo = 0
	simDR_EFIS_cstr_on_fo = 0

	simDR_apu_switch = 0
	simDR_apu_bleed = 0
	A333_buttons_APU_master = 0
	A333_switches_apu_bleed_pos	= 0

	simDR_terr_on_nd_capt = 0
	simDR_terr_on_nd_fo = 0
	A333_switches_park_brake_pos_tar = 1
	simDR_parking_brake = 1
	A333_switches_park_brake_pos = 1

	simDR_elec_hyd_green = 0
	simDR_elec_hyd_blue = 0
	simDR_elec_hyd_yellow = 0

	simDR_engine1_hyd_yellow = 0
	simDR_engine2_hyd_blue = 0

	flight_rcdr_mode_store = 0
	flight_rcdr_mode_timer = 0
	A333_rcdr.gnd_ctl = false
	A333_flight_recorder_ground_pos = 0

	A333_IDG1_status = 1
	A333_IDG2_status = 1
	A333DR_gen1_line = 1

	A333DR_audio_panel_capt_volume_0 = 0.5 + (0.25 * audio_panel_capt_volume_0_init)
	A333DR_audio_panel_capt_volume_1 = 0.5 + (0.25 * audio_panel_capt_volume_1_init)
	A333DR_audio_panel_capt_volume_7 = 0.5 + (0.25 * audio_panel_capt_volume_7_init)
	A333DR_audio_panel_capt_volume_8 = 0.5 + (0.25 * audio_panel_capt_volume_8_init)
	A333DR_audio_panel_capt_volume_9 = 0.5 + (0.25 * audio_panel_capt_volume_9_init)
	A333DR_audio_panel_capt_volume_10 = 0.5 + (0.25 * audio_panel_capt_volume_10_init)
	A333DR_audio_panel_capt_volume_11 = 0.5 + (0.25 * audio_panel_capt_volume_11_init)
	A333DR_audio_panel_capt_volume_12 = 0.5 + (0.25 * audio_panel_capt_volume_12_init)

	A333DR_audio_panel_fo_volume_0 = 0.5 + (0.25 * audio_panel_fo_volume_0_init)
	A333DR_audio_panel_fo_volume_1 = 0.5 + (0.25 * audio_panel_fo_volume_1_init)
	A333DR_audio_panel_fo_volume_7 = 0.5 + (0.25 * audio_panel_fo_volume_7_init)
	A333DR_audio_panel_fo_volume_8 = 0.5 + (0.25 * audio_panel_fo_volume_8_init)
	A333DR_audio_panel_fo_volume_9 = 0.5 + (0.25 * audio_panel_fo_volume_9_init)
	A333DR_audio_panel_fo_volume_10 = 0.5 + (0.25 * audio_panel_fo_volume_10_init)
	A333DR_audio_panel_fo_volume_11	= 0.5 + (0.25 * audio_panel_fo_volume_11_init)
	A333DR_audio_panel_fo_volume_12 = 0.5 + (0.25 * audio_panel_fo_volume_12_init)

	A333DR_forward_flood_rheo = 0
	simDR_generic_brightness[15] = 0
	simDR_ext_a_status = 0

	simDR_instrument_brightness[0] = 1
	simDR_instrument_brightness[1] = 1
	simDR_instrument_brightness[2] = 1
	simDR_instrument_brightness[3] = 1
	simDR_instrument_brightness[4] = 1
	simDR_instrument_brightness[5] = 1
	simDR_instrument_brightness[6] = 1
	simDR_instrument_brightness[7] = 1
	simDR_instrument_brightness[9] = 1
	simDR_instrument_brightness[10] = 1
	simDR_instrument_brightness[11] = 1

	run_after_time(A333_night_mode_timer, 0.25)

end


----- SET STATE TO COLD & DARK ----------------------------------------------------------
function A333_set_switches_CD()

	simDR_APU_generator = 0
	-- APU GEN ON: its normal position (it supplies only with the APU AVAIL; A333.apu)
	A333_buttons_gen_apu_pos = 1
	A333_apu_gen_sel = 1

	A333_switches_engine1_start_pos = 0
	A333_switches_engine2_start_pos = 0
	A333_buttons_battery1_pos = 0
	A333_buttons_battery2_pos = 0
	A333_buttons_batteryAPU_pos = 0

	simDR_battery1 = 0
	simDR_battery2 = 0
	simDR_battery_apu = 0

	-- GEN 1 / 2 ON and BUS TIE AUTO: their normal positions, left so on the A320 (the generators supply only with
	-- the engines running; the bus tie closes for the APU or the GPU)
	simDR_generator1 = 1
	simDR_generator2 = 1
	A333_gen_pb_target[1], A333_gen_pb_target[2] = true, true
	A333_buttons_gen1_pos = 1
	A333_buttons_gen2_pos = 1
	simDR_bus_tie = 0
	A333_buttons_bus_tie_pos = 1
	bus_tie_pos = 1


	A333_switches_eng1_bleed_pos = 0
	A333_eng1_bleed_memory = 0
	simDR_eng1_bleed = 0
	A333_switches_eng2_bleed_pos = 0
	A333_eng2_bleed_memory = 0
	simDR_eng2_bleed = 0

	simDR_engine1_hyd_green = 0
	simDR_engine1_hyd_blue = 0
	simDR_engine2_hyd_yellow = 0
	simDR_engine2_hyd_green = 0

	A333_engine1_pump_green_pos = 0
	A333_engine1_pump_blue_pos = 0
	A333_engine2_pump_yellow_pos = 0
	A333_engine2_pump_green_pos = 0

	A333_elec_pump_green_tog_pos = 0
	A333_elec_pump_blue_tog_pos = 0
	A333_elec_pump_yellow_tog_pos = 0
	A333_flight_recorder_mode_on = 0

	A333_adirs_adr1_pos = 0
	A333_adirs_adr3_pos = 0
	A333_adirs_adr2_pos = 0

	A333_adirs_ir1_pos = 0
	A333_adirs_ir3_pos = 0
	A333_adirs_ir2_pos = 0

	A333_adirs_ir1_mode = 0
	A333_adirs_adr1_mode = 0
	A333_adirs_ir3_mode = 0
	A333_adirs_adr3_mode = 0
	A333_adirs_ir2_mode = 0
	A333_adirs_adr2_mode = 0

	A333_adirs_ir1_knob = 0
	A333_adirs_ir3_knob = 0
	A333_adirs_ir2_knob = 0

	simDR_yaw_damper = 0
	A333_turb_damp_pos = 0

	A333_prim1_pos = 0
	A333_prim2_pos = 0
	A333_prim3_pos = 0
	A333_sec1_pos = 0
	A333_sec2_pos = 0
	A333_sec3_pos = 0
	A333_elac1_pos = 0

	simDR_instrument_brightness[13] = 0
	simDR_instrument_brightness[14] = 0

	A333_pax_sys_pos = 0
	A333_buttons_galley_pos = 0
	A333_buttons_commercial_pos = 0
	A333_pax_satcom_pos = 0
	A333_pax_IFEC_pos = 0

	A333_crew_oxy_pos = 0
	simDR_crew_oxy = 0

	A333_gpws_terr_tog_pos = 0
	A333_gpws_sys_tog_pos = 0
	A333_gpws_GS_tog_pos = 0
	A333_gpws_flap_tog_pos = 0

	A333_gpws_terr_status = 0
	A333_gpws_sys_status = 0
	A333_gpws_GS_status = 0
	A333_gpws_flap_status = 0

	A333_switches_seatbelts	= 0
	A333_switches_no_smoking = 0
	A333_call_emergency_tog_pos = 0

	A333_left_pump1_pos	= 0
	A333_left_pump2_pos	= 0
	A333_left_standby_pump_pos = 0

	A333_right_pump1_pos = 0
	A333_right_pump2_pos = 0
	A333_right_standby_pump_pos = 0

	A333_center_left_pump_pos = 0
	A333_center_right_pump_pos = 0

	A333_switches_hot_air1_pos = 0
	hot_air1_pos = 0
	A333_switches_pack1_pos = 0
	A333_switch_mem_pack1_on_off = 0
	simDR_pack1 = 0

	A333_switches_hot_air2_pos = 0
	hot_air2_pos = 0
	A333_switches_pack2_pos = 0
	A333_switch_mem_pack2_on_off = 0
	simDR_pack2 = 0

	A333_buttons_galley_pos = 0
	Galley_PWR_pos = 0
	A333_buttons_commercial_pos = 0
	Comm_PWR_pos = 0

	A333_pax_sys_pos = 0
	A333_pax_satcom_pos = 0
	A333_pax_IFEC_pos = 0

	pax_sys_pos = 0
	pax_satcom_pos = 0
	pax_IFEC_pos = 0

	A333_cabin_fan_pos = 0
	simDR_cabin_fan_mode = 0
	A333_ventilation_extract_ovrd_pos = 0
	A333_ventilation_extract_status = 0
	A333_ventilation_blower_ovrd_pos = 0
	A333_vent_blower_auto = false

	A333DR_emer_exit_lt_switch_pos = 0
	A333DR_strobe_switch_pos = 0
	A333DR_nav_light_switch_pos = 0

	A333_cargo_cond_fwd_isol_valve_pos = 0
	A333_cargo_cond_bulk_isol_valve_pos = 0
	A333_cargo_cond_hot_air_pos = 0
	A333_cargo_cond_cooling_knob_pos = 0
	cargo_fwd_isol_valve_pos = 0
	cargo_bulk_isol_valve_pos = 0
	cargo_hot_air_pos = 0

end


----- SET STATE TO ENGINES RUNNING ------------------------------------------------------
function A333_set_switches_ER()

	simDR_APU_generator = 1
	A333_buttons_gen_apu_pos = 1

	A333_switches_engine1_start_pos = 1
	A333_switches_engine2_start_pos = 1
	A333_buttons_battery1_pos = 1
	A333_buttons_battery2_pos = 1
	A333_buttons_batteryAPU_pos = 1
	simDR_generator1 = 1
	simDR_generator2 = 1
	A333_buttons_gen1_pos = 1
	A333_buttons_gen2_pos = 1
	simDR_bus_tie = 1
	A333_buttons_bus_tie_pos = 1
	bus_tie_pos = 1
	A333_switches_eng1_bleed_pos = 1
	A333_eng1_bleed_memory = 1
	simDR_eng1_bleed = 1
	A333_switches_eng2_bleed_pos = 1
	A333_eng2_bleed_memory = 1
	simDR_eng2_bleed = 1

	simDR_engine1_hyd_green = 1
	simDR_engine1_hyd_blue = 1
	simDR_engine2_hyd_yellow = 1
	simDR_engine2_hyd_green = 1

	A333_engine1_pump_green_pos = 1
	A333_engine1_pump_blue_pos = 1
	A333_engine2_pump_yellow_pos = 1
	A333_engine2_pump_green_pos = 1

	A333_elec_pump_green_tog_pos = 1
	A333_elec_pump_blue_tog_pos = 1
	A333_elec_pump_yellow_tog_pos = 0	-- A320: yellow elec pump is normally off

	A333_left_pump1_pos = 1
	A333_left_pump2_pos = 1
	A333_left_standby_pump_pos = 1

	A333_right_pump1_pos = 1
	A333_right_pump2_pos = 1
	A333_right_standby_pump_pos = 1

	A333_center_left_pump_pos = 1
	A333_center_right_pump_pos = 1
	A333_flight_recorder_mode_on = 2

	A333_adirs_adr1_pos = 1
	A333_adirs_adr3_pos = 1
	A333_adirs_adr2_pos = 1

	A333_adirs_ir1_pos = 1
	A333_adirs_ir3_pos = 1
	A333_adirs_ir2_pos = 1

	A333_adirs_ir1_mode = 1
	A333_adirs_adr1_mode = 1
	A333_adirs_ir3_mode = 1
	A333_adirs_adr3_mode = 1
	A333_adirs_ir2_mode = 1
	A333_adirs_adr2_mode = 1

	A333_adirs_ir1_knob = 1
	A333_adirs_ir3_knob = 1
	A333_adirs_ir2_knob = 1

	simDR_yaw_damper = 1
	A333_turb_damp_pos = 1

	A333_prim1_pos = 1
	A333_prim2_pos = 1
	A333_prim3_pos = 1
	A333_sec1_pos = 1
	A333_sec2_pos = 1
	A333_sec3_pos = 1
	A333_elac1_pos = 1

	simDR_instrument_brightness[13] = 0.008
	simDR_instrument_brightness[14] = 0.008

	A333_crew_oxy_pos = 1
	simDR_crew_oxy = 1

	A333_gpws_terr_tog_pos = 1
	A333_gpws_sys_tog_pos = 1
	A333_gpws_GS_tog_pos = 1
	A333_gpws_flap_tog_pos = 1

	A333_gpws_terr_status = 1
	A333_gpws_sys_status = 1
	A333_gpws_GS_status = 1
	A333_gpws_flap_status = 1

	A333_switches_seatbelts	= 1
	A333_switches_no_smoking = 1
	A333_call_emergency_tog_pos = 0

	A333_left_pump1_pos	= 1
	A333_left_pump2_pos	= 1
	A333_left_standby_pump_pos = 1

	A333_right_pump1_pos = 1
	A333_right_pump2_pos = 1
	A333_right_standby_pump_pos = 1

	A333_center_left_pump_pos = 1
	A333_center_right_pump_pos = 1

	A333_switches_hot_air1_pos = 1
	hot_air1_pos = 1
	A333_switches_pack1_pos = 1
	A333_switch_mem_pack1_on_off = 1
	simDR_pack1 = 1

	A333_switches_hot_air2_pos = 1
	hot_air2_pos = 1
	A333_switches_pack2_pos = 1
	A333_switch_mem_pack2_on_off = 1
	simDR_pack2 = 1

	A333_buttons_galley_pos = 1
	Galley_PWR_pos = 1
	A333_buttons_commercial_pos = 1
	Comm_PWR_pos = 1

	A333_pax_sys_pos = 1
	A333_pax_satcom_pos = 1
	A333_pax_IFEC_pos = 1

	pax_sys_pos = 1
	pax_satcom_pos = 1
	pax_IFEC_pos = 1

	A333_cabin_fan_pos = 1
	simDR_cabin_fan_mode = 2
	A333_ventilation_extract_ovrd_pos = 1
	A333_ventilation_extract_status = 1
	A333_ventilation_blower_ovrd_pos = 1
	A333_vent_blower_auto = true

	A333DR_emer_exit_lt_switch_pos = 1
	A333DR_strobe_switch_pos = 1
	A333DR_nav_light_switch_pos = 1

	A333_cargo_cond_fwd_isol_valve_pos = 1
	A333_cargo_cond_bulk_isol_valve_pos = 1
	A333_cargo_cond_hot_air_pos = 1
	A333_cargo_cond_cooling_knob_pos = 1
	cargo_fwd_isol_valve_pos = 1
	cargo_bulk_isol_valve_pos = 1
	cargo_hot_air_pos = 1


end


----- FLIGHT START ---------------------------------------------------------------------
function A333_flight_start_switches()

    -- ALL MODES ------------------------------------------------------------------------
    A333_set_switches_all_modes()


    -- COLD & DARK ----------------------------------------------------------------------
    if simDR_startup_running == 0 then

        A333_set_switches_CD()


    -- ENGINES RUNNING ------------------------------------------------------------------
    elseif simDR_startup_running == 1 then

		A333_set_switches_ER()

    end

end


--*************************************************************************************--
--** 				                  EVENT CALLBACKS           	    			 **--
--*************************************************************************************--

function A333_ALL_switches()

	A333_button_switch_cover_animation()
	A333_guard_cover_animation()
	A333_knobs_switches()
	A333_rudder_trim_dial_animation()
	A320_gear_gravity_crank()
	A320_eng_master_levers()
	A333_engine_starter_cutoff_sentinel()
	A333_window_heat_ramp()
	A333_switches_monitor_AI()
	A333_ESS_BUS_manager()
	A333_bus_tie_manager()
	A333_ditching_mode()
	A333_baro_memory()
	A333_EFIS_mode()
	A333_terr_on_nd()
	A333_EFIS_wxr_radar()
	A333_flight_recorders()
	A333_pax_oxy_auto()
	A333_ram_air()
	A320_aft_ovhd_lights()
	local gstep = SIM_PERIOD / 0.4
	A333DR_ditching_guard_pos = math.max(math.min(A333DR_ditching_guard, A333DR_ditching_guard_pos + gstep), A333DR_ditching_guard_pos - gstep)
	A333_rain_rplnt()
	A333_GPU_avail()
	A333_gear_lever_lock()
	A333_no_roll_trim()
	A333_map_range_limit()
	A333_nose_wheel_steering()
	A333_speedbrake_inhibit()
	A333_armrests()
	A333_hyd_elec_pumps()
	A333_cockpit_door_lock()
	A333_audio_sel_volume()
	A333_bleed_switching_mgmt()
	A333_brake_fan_mgmt()
	A333_annunciator_brightness_set()

end

--function aircraft_load() end

--function aircraft_unload() end

function flight_start()

	A333_flight_start_switches()

end

--function flight_crash() end

--function before_physics()

function after_physics()

	A333_ALL_switches()

end

function after_replay()

	A333_ALL_switches()

end
