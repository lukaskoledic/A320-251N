--[[
*****************************************************************************************
* A320 FMGC: managed vertical modes on top of X-Plane's autopilot
*
* SRS (take-off): with the FD on and the V2 inserted (MCDU, X-Plane's airspeed bug 2), setting the thrust
*   levers to FLX / TOGA on the ground engages X-Plane's TO/GA mode (altitude_mode 10: the FMA shows SRS).
*   X-Plane's TO/GA only holds a pitch (TOGA_pitch_deg); here that pitch is flown to hold V2 + 10 kt after
*   lift-off (speed on pitch, 18 deg at most, 15 deg until lift-off), as the A320's SRS.
* At the acceleration altitude (the FMS's, else 1 500 ft above the take-off field) SRS gives way to the
*   climb: CLB (X-Plane's FMS VNAV: managed speed and the flight plan's altitude constraints) with a
*   flight plan, OP CLB (level change) at 250 kt without one.
* Go-around: TO/GA engaged in flight holds the speed it had (VLS at least) the same way, until the pilot
*   selects another vertical mode.
*****************************************************************************************
--]]

simDR_f_alt_mode		= find_dataref("sim/cockpit2/autopilot/altitude_mode")
simDR_f_toga_pitch		= find_dataref("sim/cockpit2/autopilot/TOGA_pitch_deg")
simDR_f_fd1				= find_dataref("sim/cockpit2/autopilot/flight_director_mode")
simDR_f_fd2				= find_dataref("sim/cockpit2/autopilot/flight_director2_mode")
simDR_f_ias				= find_dataref("sim/cockpit2/gauges/indicators/airspeed_kts_pilot")
simDR_f_accel			= find_dataref("sim/cockpit2/gauges/indicators/airspeed_acceleration_kts_sec_pilot")
simDR_f_pitch			= find_dataref("sim/flightmodel/position/theta")
simDR_f_on_ground		= find_dataref("sim/flightmodel/failures/onground_any")
simDR_f_radio_alt		= find_dataref("sim/cockpit2/gauges/indicators/radio_altimeter_height_ft_pilot")
simDR_f_elev			= find_dataref("sim/flightmodel/position/elevation")
simDR_f_throttle		= find_dataref("sim/cockpit2/engine/actuators/throttle_ratio")	-- detents CL .53, FLX/MCT .76, TOGA 1
simDR_f_bugs			= find_dataref("sim/cockpit2/gauges/actuators/airspeed_bugs")
simDR_f_accel_alt		= find_dataref("sim/cockpit2/radios/indicators/fms_acceleration_alt")
simDR_f_route			= find_dataref("sim/cockpit/gps/destination_index")
simDR_f_fms_vnav		= find_dataref("sim/cockpit2/autopilot/fms_vnav")
simDR_f_spd_dial		= find_dataref("sim/cockpit2/autopilot/airspeed_dial_kts_mach")
simDR_f_is_mach			= find_dataref("sim/cockpit/autopilot/airspeed_is_mach")

simCMD_f_toga			= find_command("sim/autopilot/take_off_go_around")
simCMD_f_level_change	= find_command("sim/autopilot/level_change")

A320_srs_target			= create_dataref("laminar/A333/fmgc/srs_target_kts", "number")	-- 0 when SRS is off
A320_accel_alt			= create_dataref("laminar/A333/fmgc/accel_alt_ft", "number")

local srs = 0				-- 0 off, 1 take-off, 2 go-around
local srs_field_ft = 0
local srs_cmd = 15
local srs_ga_target = 0
local exit_pending = false	-- climb mode asked for: X-Plane leaves TO/GA a frame or two later (not a go-around)
local levers_prev = false
local managed_base = 250		-- the managed climb speed (A320_managed_speed, below)
local spd_window_prev = 1

simDR_f_ovr_fd_pitch	= find_dataref("sim/operation/override/override_flightdir_ptch")
simDR_f_fd_pitch		= find_dataref("sim/cockpit/autopilot/flight_director_pitch")

local function fd_on()
	return simDR_f_fd1 > 0 or simDR_f_fd2 > 0
end

local function levers_flx_toga()
	return simDR_f_throttle[0] >= 0.74 and simDR_f_throttle[1] >= 0.74
end

local function srs_off()
	srs = 0
	A320_srs_target = 0
	simDR_f_ovr_fd_pitch = 0						-- the FD pitch back to X-Plane
end

local function srs_engage_takeoff(field_ft)
	srs = 1
	srs_field_ft = field_ft
	srs_cmd = 15
	if simDR_f_alt_mode ~= 10 then simCMD_f_toga:once() end
end

local function accel_alt_ft()
	if simDR_f_accel_alt > 0 then return simDR_f_accel_alt end
	return srs_field_ft + 1500
end

local function srs_exit_to_climb()
	srs_off()
	exit_pending = true
	if simDR_f_route >= 0 then
		simDR_f_fms_vnav = 1						-- CLB: the FMS flies the climb (managed speed, constraints)
	else
		simDR_f_is_mach = 0
		simDR_f_spd_dial = 250
		simCMD_f_level_change:once()
		managed_base = 250				-- OP CLB
	end
end

-- TO/GA in flight (X-Plane engages it with the levers in TOGA, and itself as a speed protection):
--  - with the slats / flaps in (FLAPS 0) there is no go-around on the A320: the vertical and lateral modes go back to
--    the ones before (ALT, CLB / DES; V/S, FPA and the rest as OP CLB / OP DES, which hold the speed), the thrust
--    stays the levers' (TOGA). If X-Plane engages TO/GA again within 5 s (its speed protection), that is accepted and
--    flown as SRS: the speed held on pitch.
--  - with them out: the go-around, SRS (the speed it had, 130 kt at least), with or without a V2 in the MCDU (without
--    one X-Plane's TO/GA held a fixed pitch with no speed control: the speed fell to the stall).
simCMD_f_alt_hold		= find_command("sim/autopilot/altitude_hold")
simCMD_f_gpss			= find_command("sim/autopilot/gpss")
simCMD_f_heading		= find_command("sim/autopilot/heading")
simDR_f_hdg_mode		= find_dataref("sim/cockpit2/autopilot/heading_mode")
simDR_f_gpss_status		= find_dataref("sim/cockpit2/autopilot/gpss_status")
simDR_f_ga_flap_req		= find_dataref("sim/cockpit2/controls/flap_handle_request_ratio")
A320_toga_reverted		= create_dataref("laminar/A333/fmgc/toga_clean_reverted", "number")	-- counts the reverts
local prev_alt_mode = 0
local prev_hdg_mode = 0
local prev_gpss = 0
local revert_time = -100
local sim_time = 0

local function toga_clean_revert()
	A320_toga_reverted = A320_toga_reverted + 1
	revert_time = sim_time
	local m = prev_alt_mode
	if m == 6 then
		simCMD_f_alt_hold:once()
	elseif m == 20 or m == 9 then
		simDR_f_fms_vnav = 1
	else
		simCMD_f_level_change:once()
	end
	if prev_gpss >= 1 then
		if simDR_f_gpss_status == 0 then simCMD_f_gpss:once() end
	elseif prev_hdg_mode == 1 then
		simCMD_f_heading:once()
	end
end

function A320_srs()
	local levers = levers_flx_toga()
	sim_time = sim_time + SIM_PERIOD
	if exit_pending and simDR_f_alt_mode ~= 10 then exit_pending = false end

	if srs == 0 and not exit_pending then
		if simDR_f_on_ground == 1 then
			-- take-off: levers to FLX / TOGA with the FD on, or a TO/GA already on (levers short of the detent)
			if simDR_f_bugs[2] > 0 and ((levers and not levers_prev and fd_on()) or simDR_f_alt_mode == 10) then
				srs_engage_takeoff(simDR_f_elev * 3.28084)
			end
		elseif simDR_f_alt_mode == 10 then
			srs_cmd = math.max(5, math.min(18, simDR_f_pitch))
			if simDR_f_bugs[2] > 0 and simDR_f_radio_alt < 1500 and simDR_f_ias < simDR_f_bugs[2] + 40 then
				srs_engage_takeoff(simDR_f_elev * 3.28084 - simDR_f_radio_alt)	-- a take-off going on (script reloaded)
				srs_cmd = math.max(5, math.min(18, simDR_f_pitch))
			elseif simDR_f_ga_flap_req < 0.05 and sim_time - revert_time > 5 and prev_alt_mode ~= 10 then
				toga_clean_revert()						-- FLAPS 0: no go-around
			else
				srs = 2									-- go-around (or X-Plane's speed protection): the speed it had
				srs_ga_target = math.max(simDR_f_ias, 130)
				srs_cmd = math.max(0, math.min(18, simDR_f_pitch))
			end
		end
	end
	levers_prev = levers
	if simDR_f_alt_mode ~= 10 then
		prev_alt_mode = simDR_f_alt_mode
		prev_hdg_mode = simDR_f_hdg_mode
		prev_gpss = simDR_f_gpss_status
	end

	if srs == 0 then return end
	if simDR_f_alt_mode ~= 10 then					-- another vertical mode taken by the pilot / the AP
		srs_off()
		return
	end

	if srs == 1 then
		A320_srs_target = simDR_f_bugs[2] + 10
		A320_accel_alt = accel_alt_ft()
		if simDR_f_on_ground == 1 and simDR_f_throttle[0] < 0.5 and simDR_f_throttle[1] < 0.5 then	-- take-off abandoned
			srs_off()
			return
		end
		if simDR_f_on_ground == 0 and simDR_f_elev * 3.28084 >= A320_accel_alt then
			srs_exit_to_climb()
			return
		end
	else
		A320_srs_target = srs_ga_target
	end

	-- speed on pitch: the aircraft's own pitch, + 0.5 deg per kt over the target, + 3 deg per kt/s of acceleration
	-- (the speed trend: damps it), 5 .. 18 deg; the command moves 1.5 deg/s at most. It is written straight into the
	-- FD pitch (X-Plane's own TO/GA pitch logic did not follow TOGA_pitch_deg): the bars and the AP fly it.
	if simDR_f_on_ground == 0 and simDR_f_radio_alt > 5 then
		local want = simDR_f_pitch + 0.5 * (simDR_f_ias - A320_srs_target) + 3.0 * simDR_f_accel
		want = math.max(srs == 2 and 0 or 5, math.min(18, want))		-- a go-around may lower the nose to 0 deg
		local d = math.max(-1.5 * SIM_PERIOD, math.min(1.5 * SIM_PERIOD, want - srs_cmd))
		srs_cmd = srs_cmd + d
	end
	simDR_f_toga_pitch = srs_cmd
	simDR_f_ovr_fd_pitch = 1
	simDR_f_fd_pitch = srs_cmd
end

-- THR RED / LVR CLB and A/THR (A320): above the thrust reduction altitude (= the acceleration altitude) with the
-- A/THR armed and the levers still beyond CL, the FMA flashes LVR CLB (A333.systems shows it on lvr_clb); levers back
-- to CL in flight with the A/THR armed make it active (THR CLB).
simDR_f_at				= find_dataref("sim/cockpit2/autopilot/autothrottle_enabled")	-- -1 off, 0 armed, >= 1 active
simDR_f_pow_req			= find_dataref("sim/flightmodel/engine/ENGN_fadec_pow_req")		-- detent: 1 CL, 2 FLX/MCT, 3 TOGA
A320_lvr_clb			= create_dataref("laminar/A333/fmgc/lvr_clb", "number")
local thr_red_passed = false

local function A320_thr_red()
	if simDR_f_on_ground == 1 then
		thr_red_passed = false
		A320_lvr_clb = 0
		return
	end
	if A320_accel_alt > 0 and simDR_f_elev * 3.28084 >= A320_accel_alt then thr_red_passed = true end
	local beyond_cl = simDR_f_pow_req[0] >= 2 and simDR_f_pow_req[1] >= 2
	A320_lvr_clb = (thr_red_passed and beyond_cl and simDR_f_at == 0) and 1 or 0
	-- A/THR active with both levers in its active range (above idle, up to CL; below CL the lever caps the thrust),
	-- not only with them exactly in CL (a lever a little short of CL left it armed and the thrust at the lever's)
	if simDR_f_at == 0
		and simDR_f_throttle[0] > 0.05 and simDR_f_throttle[0] <= 0.56
		and simDR_f_throttle[1] > 0.05 and simDR_f_throttle[1] <= 0.56 then
		simDR_f_at = 1
	end
end

-- Managed speed under the flap limit (A320): with the speed managed (the SPD window shut) in flight, the target is
-- at most VFE - 5 kt of the slats / flaps out (1 230, 1+F 215, 2 200, 3 185, FULL 177); with them in, the managed
-- climb speed (250 kt, the climb after the acceleration altitude) again.
simDR_f_spd_window		= find_dataref("sim/cockpit2/autopilot/vnav_speed_window_open")
simDR_f_flap_req		= find_dataref("sim/cockpit2/controls/flap_handle_request_ratio")
simDR_f_flap_deg		= find_dataref("sim/flightmodel2/wing/flap1_deg")

local function vfe()
	local h = simDR_f_flap_req
	if h < 0.05 then return nil end
	if h < 0.375 then return simDR_f_flap_deg[0] > 0.5 and 215 or 230 end
	if h < 0.625 then return 200 end
	if h < 0.875 then return 185 end
	return 177
end

local function A320_managed_speed()
	if simDR_f_spd_window == 0 and spd_window_prev == 1 then
		managed_base = math.max(250, simDR_f_spd_dial)		-- the speed just made managed: the climb speed at least
	end
	spd_window_prev = simDR_f_spd_window
	if simDR_f_on_ground == 1 or simDR_f_spd_window == 1 or srs ~= 0 or simDR_f_is_mach == 1 then return end
	local cap = vfe()
	local want = cap and math.min(managed_base, cap - 5) or managed_base
	if math.abs(simDR_f_spd_dial - want) > 0.5 then simDR_f_spd_dial = want end
end

-- THS reset (A320 flight controls, ground mode): after touchdown the trimmable horizontal stabiliser runs back to 0
-- at the trim rate (the acf's 20 s for the full travel), so the next take-off does not start from the landing's
-- trim; also on a new flight on the ground. A trim set on the ground before take-off is left alone.
simDR_f_elev_trim		= find_dataref("sim/cockpit2/controls/elevator_trim")
local ths_reset = false
local was_airborne = false

local function A320_ths_reset()
	if simDR_f_on_ground == 0 then
		was_airborne = true
		ths_reset = false
		return
	end
	if was_airborne then
		was_airborne = false
		ths_reset = true
	end
	if ths_reset then
		local step = 0.1 * SIM_PERIOD
		if math.abs(simDR_f_elev_trim) <= step then
			simDR_f_elev_trim = 0
			ths_reset = false
		else
			simDR_f_elev_trim = simDR_f_elev_trim - step * (simDR_f_elev_trim > 0 and 1 or -1)
		end
	end
end

local toga_pitch_orig = simDR_f_toga_pitch

function aircraft_unload()
	simDR_f_ovr_fd_pitch = 0
	simDR_f_toga_pitch = toga_pitch_orig				-- X-Plane asks for it back
end

function flight_start()
	srs = 0
	A320_srs_target = 0
	exit_pending = false
	simDR_f_ovr_fd_pitch = 0
	levers_prev = levers_flx_toga()
	was_airborne = false
	ths_reset = simDR_f_on_ground == 1			-- a new flight on the ground: the stabiliser to 0
end

function after_physics()
	A320_srs()
	A320_ths_reset()
	A320_thr_red()
	A320_managed_speed()
end
