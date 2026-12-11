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
local spd_window_prev = 1

simDR_f_ovr_fd_pitch	= find_dataref("sim/operation/override/override_flightdir_ptch")
simDR_f_fd_pitch		= find_dataref("sim/cockpit/autopilot/flight_director_pitch")

local function fd_on()
	return simDR_f_fd1 > 0 or simDR_f_fd2 > 0
end

-- X-Plane's AP 2 flies its flight director 2, whose pitch cannot be overridden, and while the FD pitch is overridden
-- (override_flightdir_ptch) X-Plane stops computing FD 2: it froze at the pitch it had (OP CLB with AP 2 only, 250 kt
-- selected: FD 2 1.96 deg, the aircraft at 1.6 .. 2 deg pitch, 300 .. 1 100 ft/min and 303 kt). With AP 2 engaged
-- alone the SRS / OP laws leave the FD pitch to X-Plane, which then flies its own TO/GA and level change.
simDR_f_servos2			= find_dataref("sim/cockpit2/autopilot/servos2_on")
local function ap2_only()
	return simDR_f_servos2 > 0 and simDR_f_servos == 0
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
	end
end

-- TO/GA in flight (X-Plane engages it with the levers in TOGA, and itself as a speed protection):
--  - with the slats / flaps in (FLAPS 0) there is no go-around on the A320: the vertical and lateral modes go back to
--    the ones before (ALT, CLB / DES; V/S, FPA and the rest as OP CLB / OP DES, which hold the speed), the thrust
--    stays the levers' (TOGA). X-Plane engages TO/GA again and again with the levers in TOGA: every time it is put
--    back (before, one within 5 s was taken for X-Plane's speed protection and flown as SRS, so a clean TOGA ended in
--    SRS after a few reverts). Only near VLS (2 kt above at most, the A320's own protections act there) it is
--    accepted and flown as SRS: the speed held on pitch.
--  - with them out: the go-around, SRS (the speed it had, 130 kt at least), with or without a V2 in the MCDU (without
--    one X-Plane's TO/GA held a fixed pitch with no speed control: the speed fell to the stall).
simCMD_f_alt_hold		= find_command("sim/autopilot/altitude_hold")
simCMD_f_gpss			= find_command("sim/autopilot/gpss")
simCMD_f_heading		= find_command("sim/autopilot/heading")
simDR_f_hdg_mode		= find_dataref("sim/cockpit2/autopilot/heading_mode")
simDR_f_gpss_status		= find_dataref("sim/cockpit2/autopilot/gpss_status")
simDR_f_ga_flap_req		= find_dataref("sim/cockpit2/controls/flap_handle_request_ratio")
A320_toga_reverted		= create_dataref("laminar/A333/fmgc/toga_clean_reverted", "number")	-- counts the reverts
simDR_f_pfd_spd			= find_dataref("laminar/A333/PFD/a320/spd")				-- [7] VLS
local prev_alt_mode = 0
local prev_hdg_mode = 0
local prev_gpss = 0
local sim_time = 0

local function toga_clean_revert()
	A320_toga_reverted = A320_toga_reverted + 1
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
			elseif simDR_f_ga_flap_req < 0.05 and prev_alt_mode ~= 10
				and not (simDR_f_pfd_spd[7] > 0 and simDR_f_ias < simDR_f_pfd_spd[7] + 2) then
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
	if ap2_only() then
		simDR_f_ovr_fd_pitch = 0
		return
	end
	simDR_f_ovr_fd_pitch = 1
	simDR_f_fd_pitch = srs_cmd
end

-- OP CLB / OP DES / EXPED (X-Plane's level change, altitude_mode 5) flown as on the A320 (op_enable 1, on by default): X-Plane's own
-- level change pitched up past the climb attitude and let it down again (FL262: 3.1 -> 7.4 -> 5.3 deg, 2 700 then
-- 1 500 ft/min). Like SRS this writes the FD pitch, which the AP flies; X-Plane keeps the thrust (THR CLB / IDLE) and
-- the altitude capture.
--  - the pitch target from the energy: the acceleration the thrust gives at the engagement pitch (the smoothed
--    acceleration + op_ka kt/s per deg of the pitch since) less the acceleration wanted (op_kv kt/s per kt of speed
--    error, op_amax kt/s at most), over op_ka: the pitch that holds the speed, -12 .. 20 deg;
--  - the pitch command goes there smoothly, as the A320's soft mode changes: its rate from the load factor limit
--    (op_g, 0.1 g at the true airspeed: about 0.4 deg/s), sped up and slowed down at op_jmax deg/s2, braking in time
--    so it never passes the target; an OP CLB never descends, an OP DES never climbs.
-- Designed on a model fitted to recorded climbs (the AP follows the FD pitch overdamped, about 5 s; 1 deg of pitch =
-- 0.28 kt/s), checked over its uncertainty: about 0.5 deg over the final pitch at most (1 deg worst), the speed some
-- kt fast while the thrust comes before the pitch, then back on target. Gains writable (laminar/A333/fmgc/op_*).
simDR_f_vvi				= find_dataref("sim/cockpit2/gauges/indicators/vvi_fpm_pilot")
simDR_f_mach			= find_dataref("sim/flightmodel/misc/machno")
simDR_f_tas				= find_dataref("sim/flightmodel/position/true_airspeed")
simDR_f_alt_dial		= find_dataref("sim/cockpit2/autopilot/altitude_dial_ft")
simDR_f_press_alt		= find_dataref("sim/flightmodel2/position/pressure_altitude")
simDR_f_servos			= find_dataref("sim/cockpit2/autopilot/servos_on")
function A320_op_gain_written() end
A320_op_enable			= create_dataref("laminar/A333/fmgc/op_enable", "number", A320_op_gain_written)	-- 0: X-Plane's own pitch
A320_op_ka				= create_dataref("laminar/A333/fmgc/op_ka", "number", A320_op_gain_written)
A320_op_kv				= create_dataref("laminar/A333/fmgc/op_kv", "number", A320_op_gain_written)
A320_op_amax			= create_dataref("laminar/A333/fmgc/op_amax", "number", A320_op_gain_written)
A320_op_g				= create_dataref("laminar/A333/fmgc/op_g", "number", A320_op_gain_written)
A320_op_jmax			= create_dataref("laminar/A333/fmgc/op_jmax", "number", A320_op_gain_written)
A320_op_tg				= create_dataref("laminar/A333/fmgc/op_tg", "number", A320_op_gain_written)
A320_op_cmd				= create_dataref("laminar/A333/fmgc/op_pitch_cmd", "number")		-- 0 when not flying it
A320_op_tgt				= create_dataref("laminar/A333/fmgc/op_pitch_target", "number")
-- The pitch reaches the airspeed trend through a chain of lags: the flight path follows the pitch (about 2 .. 3 s), the
-- trend is X-Plane's smoothed acceleration (0.6 s) and op_acc smooths it again (1 s). The pitch in the thrust estimate
-- goes through the same chain (op_tg s, 0.6 s, 1 s), so the estimate does not move when only the pitch moves. Before, it
-- was the pitch 1.8 s late with ka 0.22 kt/s per deg; an OP CLB at 10 000 ft, 230 kt (2026-12-01) pitched 2.9 -> 8.4
-- -> 5.9 -> 6.7 deg (V/S 2 900 / 1 600 / 1 900 ft/min) as the reviewers reported. Fitted on that climb: 1 deg of pitch
-- is about 0.36 kt/s (as g sin 1 deg), the AP follows the FD pitch about 1 s late with a 1.7 s lag, the flight path
-- follows the pitch with 2.1 s. On that model, also with the AP, path and thrust 30 % off, the pitch now settles without
-- swinging (0.4 deg at most, from 4 deg) on OP CLB / OP DES entry and on speed changes; op_kv 0.06 (from 0.10) and the
-- faster pitch change (op_g 0.15 g) are part of it.
A320_op_enable, A320_op_ka, A320_op_kv, A320_op_amax, A320_op_g, A320_op_jmax, A320_op_tg = 1, 0.33, 0.06, 0.6, 0.15, 0.5, 3.0
-- op_amax 0.6 kt/s (it was 0.3: a 250 -> 300 kt change in OP CLB took about 3 min, the speed crept up; the A320
-- trades more of the climb to accelerate)
-- EXP DES accelerates harder toward its 340 kt / M .80 (op_amax_exp kt/s, about 1 kt/s as on the A320): with 0.3 kt/s
-- a 2 000 ft EXP DES gained only 10 kt (225 -> 235 kt).
A320_op_amax_exp		= create_dataref("laminar/A333/fmgc/op_amax_exp", "number", A320_op_gain_written)
A320_op_amax_exp		= 1.0
-- Integral (op_ki per s): X-Plane's AP holds the pitch some tenths of a degree off the FD pitch, and the target is
-- taken from the pitch flown, so the law settled short of its acceleration: an OP DES 300 -> 250 kt slowed at
-- 0.45 kt/s instead of 0.6 and crossed FL100 at 280 kt. The acceleration error is integrated into the target
-- (+-4 deg at most, only while the command is near its target, not while it is still turning there).
A320_op_ki				= create_dataref("laminar/A333/fmgc/op_ki", "number", A320_op_gain_written)
A320_op_ki				= 0.10
simDR_f_exped			= find_dataref("laminar/A333/autopilot/exped_on")
local op_active = false
local op_cmd, op_rate, op_ref, op_acc = 0, 0, 0, 0
local op_f1, op_f2 = 0, 0		-- the pitch through the flight path lag (op_tg) and X-Plane's trend smoothing (0.6 s)
local op_thf = 0				-- and smoothed as op_acc is
local op_climb = true
local op_spd_prev, op_spd_rate = 0, 0	-- the speed target's own rate (M .78 as an IAS rises in a descent)
local op_int = 0						-- deg, the integral term

local function A320_op_pitch()
	local on = A320_op_enable == 1 and srs == 0 and simDR_f_alt_mode == 5 and simDR_f_on_ground == 0 and (fd_on() or simDR_f_servos > 0)
		and not ap2_only()
	if not on then
		if op_active then
			op_active = false
			A320_op_cmd, A320_op_tgt = 0, 0
			if srs == 0 then simDR_f_ovr_fd_pitch = 0 end		-- the FD pitch back to X-Plane
		end
		return
	end
	if not op_active then
		op_active = true
		op_cmd, op_rate, op_ref, op_acc = simDR_f_pitch, 0, simDR_f_pitch, simDR_f_accel
		op_f1, op_f2, op_thf = simDR_f_pitch, simDR_f_pitch, simDR_f_pitch
		op_climb = simDR_f_alt_dial > simDR_f_press_alt
		op_spd_prev, op_spd_rate = -1, 0
		op_int = 0
	end
	local dt = SIM_PERIOD
	if dt <= 0 then return end
	local spd = simDR_f_spd_dial
	if simDR_f_is_mach == 1 and simDR_f_mach > 0.1 then spd = simDR_f_ias * simDR_f_spd_dial / simDR_f_mach end
	-- feed-forward: a Mach target as an IAS runs away in a descent (about 0.5 kt/s at 5 000 ft/min); on the error
	-- alone the law lagged it by 5 .. 10 kt and pitched down further to catch up. Steps of the target are left out.
	local r = 0
	if op_spd_prev >= 0 and math.abs(spd - op_spd_prev) < 2 then r = (spd - op_spd_prev) / dt end
	op_spd_prev = spd
	op_spd_rate = op_spd_rate + (math.max(-1, math.min(1, r)) - op_spd_rate) * math.min(1, dt / 3.0)
	op_acc = op_acc + (simDR_f_accel - op_acc) * math.min(1, dt / 1.0)
	op_f1 = op_f1 + (simDR_f_pitch - op_f1) * math.min(1, dt / math.max(0.1, A320_op_tg))
	op_f2 = op_f2 + (op_f1 - op_f2) * math.min(1, dt / 0.6)
	op_thf = op_thf + (op_f2 - op_thf) * math.min(1, dt / 1.0)
	local ka = math.max(0.05, A320_op_ka)
	local a_thrust = op_acc + ka * (op_thf - op_ref)				-- what the thrust gives at the engagement pitch
	local amax = A320_op_amax
	if simDR_f_exped == 1 and not op_climb then amax = math.max(amax, A320_op_amax_exp) end
	local a_want = math.max(-amax, math.min(amax, A320_op_kv * (spd - simDR_f_ias) + op_spd_rate))
	local tgt = op_ref + (a_thrust - a_want) / ka
	if math.abs(tgt + op_int - op_cmd) < 1.0 then
		op_int = math.max(-4, math.min(4, op_int + A320_op_ki * (op_acc - a_want) / ka * dt))
	end
	tgt = tgt + op_int
	if op_climb then tgt = math.max(tgt, simDR_f_pitch + (simDR_f_vvi < 200 and 0.5 or -99)) end		-- OP CLB: no descent
	if not op_climb then tgt = math.min(tgt, simDR_f_pitch - (simDR_f_vvi > -200 and 0.5 or -99)) end	-- OP DES: no climb
	tgt = math.max(-12, math.min(20, tgt))
	-- soft: the rate from the load factor limit, sped up / slowed down at jmax, braking so it does not pass the target
	local tas = math.max(50, simDR_f_tas)
	local rmax = A320_op_g * 9.81 / tas * 57.3
	local jmax = math.max(0.05, A320_op_jmax)
	local e = tgt - op_cmd
	local rdes = (e >= 0 and 1 or -1) * math.min(rmax, math.sqrt(2 * jmax * math.abs(e)))
	op_rate = op_rate + math.max(-jmax * dt, math.min(jmax * dt, rdes - op_rate))
	op_cmd = op_cmd + op_rate * dt
	A320_op_cmd, A320_op_tgt = op_cmd, tgt
	simDR_f_ovr_fd_pitch = 1
	simDR_f_fd_pitch = op_cmd
end

-- THR RED / LVR CLB and A/THR (A320): above the thrust reduction altitude (the MCDU PERF TAKE OFF THR RED, its own
-- value apart from ACC; without one the acceleration altitude) with the
-- A/THR armed and the levers still beyond CL, the FMA flashes LVR CLB (A333.systems shows it on lvr_clb); levers back
-- to CL in flight with the A/THR armed make it active (THR CLB).
simDR_f_at				= find_dataref("sim/cockpit2/autopilot/autothrottle_enabled")	-- -1 off, 0 armed, >= 1 active
simDR_f_pow_req			= find_dataref("sim/flightmodel/engine/ENGN_fadec_pow_req")		-- detent: 1 CL, 2 FLX/MCT, 3 TOGA
A320_lvr_clb			= create_dataref("laminar/A333/fmgc/lvr_clb", "number")
simDR_f_thr_red_alt		= find_dataref("sim/cockpit2/radios/indicators/fms_thrust_reduction_alt")
A320_thr_red_alt		= create_dataref("laminar/A333/fmgc/thr_red_alt_ft", "number")
local thr_red_passed = false

local function A320_thr_red()
	if simDR_f_on_ground == 1 then
		thr_red_passed = false
		A320_lvr_clb = 0
		return
	end
	A320_thr_red_alt = simDR_f_thr_red_alt > 0 and simDR_f_thr_red_alt or A320_accel_alt
	if A320_thr_red_alt > 0 and simDR_f_elev * 3.28084 >= A320_thr_red_alt then thr_red_passed = true end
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
-- speed of the flight phase (below).
-- Approach phase (ended by TO/GA and on the ground): the managed target follows the configuration as on the A320:
-- CONF 0 green dot, 1 S, 2 and 3 F, FULL VAPP (CONF 3 too with the LDG FLAP 3 pushbutton ON);
-- laminar/A333/fmgc/appr_phase. Activated as on the A320 by ACTIVATE / CONFIRM APPR PHASE on either MCDU's PERF page
-- (its left key 6 pressed with CONFIRM ... APPR PHASE on that line), and when either MCDU's PROG page shows the
-- APPROACH phase (X-Plane's FMS sequenced it itself at the DECEL point); X-Plane gives no phase dataref, so as a
-- fallback the G/S capture activates it too (the DECEL point is before it on an ILS).
simDR_f_spd_window		= find_dataref("sim/cockpit2/autopilot/vnav_speed_window_open")
simDR_f_flap_req		= find_dataref("sim/cockpit2/controls/flap_handle_request_ratio")
simDR_f_flap_deg		= find_dataref("sim/flightmodel2/wing/flap1_deg")
A333DR_f_spd320			= find_dataref("laminar/A333/PFD/a320/spd")			-- 3 F, 4 S, 5 green dot (A333.speeds320)
A333DR_f_vapp			= find_dataref("laminar/A333/fmgc/vapp")
A333DR_f_ldg3			= find_dataref("laminar/A333/buttons/gpws/ldg_flap3_status")
A320_appr_phase			= create_dataref("laminar/A333/fmgc/appr_phase", "number")
local appr = {confirm = false}
A320_cdu_txt = {}
for c = 1, 2 do
	for l = 0, 12, 1 do
		A320_cdu_txt["c" .. c .. "l" .. l] = find_dataref("sim/cockpit2/radios/indicators/fms_cdu" .. c .. "_text_line" .. l)
	end
end
local function cdu_line(c, l) return A320_cdu_txt["c" .. c .. "l" .. l] or "" end

-- left key 6 (A333.lighting wraps the MCDU keys: their press datarefs): pressed with CONFIRM ... APPR PHASE on that
-- line in the frame before (X-Plane has already changed the page when the press is seen) activates the approach phase
A333DR_f_lsk6 = {c1 = find_dataref("laminar/A333/buttons/mcdu1/ls_6l"), c2 = find_dataref("laminar/A333/buttons/mcdu2/ls_6l")}
local lsk6_prev = {0, 0}
local lsk6_txt = {"", ""}
local function appr_lsk6()
	for c = 1, 2 do
		local pos = A333DR_f_lsk6["c" .. c]
		if pos >= 1 and lsk6_prev[c] < 1 and string.find(lsk6_txt[c], "CONFIRM", 1, true)
			and string.find(lsk6_txt[c], "APPR PHASE", 1, true) then
			appr.confirm = true
		end
		lsk6_prev[c] = pos
		lsk6_txt[c] = cdu_line(c, 11) .. "|" .. cdu_line(c, 12)
	end
end
simDR_f_gs_status		= find_dataref("sim/cockpit2/autopilot/glideslope_status")

local function appr_target()
	local h = simDR_f_flap_req
	if h < 0.05 then return A333DR_f_spd320[5] end
	if h < 0.375 then return A333DR_f_spd320[4] end
	if h < 0.625 or (h < 0.875 and A333DR_f_ldg3 ~= 1) then return A333DR_f_spd320[3] end
	return A333DR_f_vapp
end

local function vfe()
	local h = simDR_f_flap_req
	if h < 0.05 then return nil end
	if h < 0.375 then return simDR_f_flap_deg[0] > 0.5 and 215 or 230 end
	if h < 0.625 then return 200 end
	if h < 0.875 then return 185 end
	return 177
end

-- SPD LIM: in a descent the 250 kt below FL100 is planned, as the FMGC does: the target becomes 250 kt at
-- 10 000 ft + 500 ft + SPDLIM_FT_PER_KT ft per kt above it (the deceleration at about 0.5 kt/s in an idle descent
-- of about 1 500 ft/min), and stays until the aircraft climbs again or is well above that altitude. It changed at
-- 11 000 ft: at -4 800 ft/min the aircraft was still at 285 kt at 9 000 ft.
local SPDLIM_FT_PER_KT = 55
local spdlim_dec = false
-- Near the deceleration point the descent speed is held instead of accelerating to 300 kt (the FMGC would not
-- accelerate just to slow down again): an OP DES from 13 000 ft at 290 kt pitched down to -8.5 deg / -4 500 ft/min
-- towards 300 kt, met the 250 kt target while still accelerating (287 kt) and crossed FL100 at 263 kt. Within
-- SPDLIM_HOLD_FT above the deceleration altitude the target is the speed it had when it got there (250 .. 300 kt).
local SPDLIM_HOLD_FT = 2500
local spdlim_hold = nil
-- Mach: above the crossover the managed target is M .78 (the FCU in MACH, the A/THR and the OP laws hold the Mach);
-- below it the IAS again. Only the managed target; a selected Mach is the crew's.
local mgd_mach = false

local function A320_managed_speed()
	-- approach phase
	appr_lsk6()
	if simDR_f_on_ground == 1 or srs ~= 0 then
		A320_appr_phase, appr.confirm = 0, false
	else
		local prog = false
		for c = 1, 2 do
			if string.find(cdu_line(c, 0), "APPROACH", 1, true) then prog = true end
		end
		if appr.confirm or prog or simDR_f_gs_status >= 2 then A320_appr_phase = 1 end
		appr.confirm = false
	end
	spd_window_prev = simDR_f_spd_window
	if simDR_f_on_ground == 1 or simDR_f_spd_window == 1 or srs ~= 0 then mgd_mach = false return end
	local cap = vfe()
	-- the managed target: X-Plane's FMS speed in VNAV (managed CLB / DES: its climb / descent speeds, the 250 kt
	-- limit, constraints), otherwise the A320's profile (OP CLB / OP DES / V/S with the speed managed): 250 kt below
	-- FL100 (in a descent from the planned SPD LIM deceleration), above it climb 290 kt / M .78, descent 300 kt / M .78, the lower
	-- of the two (M .78 as an IAS from the present Mach). It used a fixed value (the speed when made managed, 250 kt
	-- at least), so above FL100 a managed climb never went beyond 250 kt and X-Plane's FMS speeds were overwritten.
	local base
	local want_mach = false
	if simDR_f_fms_vnav == 1 then
		mgd_mach = false									-- VNAV: X-Plane's FMS chooses Mach / IAS
		base = simDR_f_spd_dial
		if simDR_f_is_mach == 1 then return end
	else
		if simDR_f_is_mach == 1 then mgd_mach = true end	-- managed: the Mach / IAS choice is the FMGC's (also after EXPED)
		local alt = simDR_f_press_alt
		local desc = simDR_f_alt_dial < alt - 300
		local m78 = simDR_f_mach > 0.1 and simDR_f_ias * 0.78 / simDR_f_mach or 999
		local dec_alt = 10500 + SPDLIM_FT_PER_KT * math.max(0, simDR_f_ias - 250)
		if desc and alt < dec_alt then spdlim_dec = true end
		if simDR_f_alt_dial > alt + 300 or alt > dec_alt + 1500 then spdlim_dec = false end
		local vmo_ias = desc and 300 or 290
		if desc and not spdlim_dec and alt >= 10000 and alt < dec_alt + SPDLIM_HOLD_FT then
			if not spdlim_hold then spdlim_hold = math.max(250, math.min(vmo_ias, simDR_f_ias)) end
		else
			spdlim_hold = nil
		end
		if alt < 10000 or spdlim_dec then
			base = 250
		elseif spdlim_hold then
			base = math.min(spdlim_hold, m78)
		else
			base = math.min(vmo_ias, m78)
			-- crossover with a little hysteresis: Mach once M .78 is the lower, IAS again 1 kt above it
			want_mach = m78 < vmo_ias - (mgd_mach and -1 or 0.5)
		end
	end
	if want_mach then
		if not mgd_mach then
			mgd_mach = true
			XLuaSetNumber(simDR_f_is_mach, 1)	-- switch to MACH mode first
		elseif simDR_f_is_mach == 1 then		-- mode is now MACH: set the Mach value
			if math.abs(simDR_f_spd_dial - 0.78) > 0.001 then
				XLuaSetNumber(simDR_f_spd_dial, 0.78)
			end
		end
		return
	elseif mgd_mach then
		mgd_mach = false
		XLuaSetNumber(simDR_f_is_mach, 0)		-- switch back to IAS mode first
		return									-- next frame: restore the IAS value
	end
	if A320_appr_phase == 1 then
		local t = appr_target()
		if t and t > 0 then base = t end
	end
	local want = cap and math.min(base, cap - 5) or base
	if math.abs(simDR_f_spd_dial - want) > 0.5 then XLuaSetNumber(simDR_f_spd_dial, want) end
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

-- Transition altitude / level (the MCDU's TRANS ALT on PERF TAKE OFF / CLB, TRANS LVL on PERF APPR): climbing through
-- the transition altitude with QNH still set, the PFD's QNH setting flashes until STD is selected; descending through
-- the transition level with STD still set, STD flashes until QNH is selected. Per side (each PFD its own baro
-- setting); laminar/A333/barometer/capt_baro_vis / fo_baro_vis 0 in the flash's off half (a320.acf).
simDR_f_trans_alt		= find_dataref("sim/cockpit2/radios/indicators/fms_transition_alt")
simDR_f_trans_lvl		= find_dataref("sim/cockpit2/radios/indicators/fms_transition_level")
simDR_f_baro_alt		= find_dataref("sim/cockpit2/gauges/indicators/altitude_ft_pilot")
A333DR_f_capt_baro_mode	= find_dataref("laminar/A333/barometer/capt_mode")		-- 0 QNH, 1 STD
A333DR_f_fo_baro_mode	= find_dataref("laminar/A333/barometer/fo_mode")
A320_capt_baro_vis		= create_dataref("laminar/A333/barometer/capt_baro_vis", "number")
A320_fo_baro_vis		= create_dataref("laminar/A333/barometer/fo_baro_vis", "number")
local baro = {prev_alt = nil, climbed = false, descended = false, time = 0}

local function A320_baro_reminder()
	local alt = simDR_f_baro_alt
	local ta = simDR_f_trans_alt > 0 and simDR_f_trans_alt or 18000
	local tl = simDR_f_trans_lvl > 0 and simDR_f_trans_lvl or ta
	baro.time = baro.time + SIM_PERIOD
	if simDR_f_on_ground == 1 then
		baro.climbed, baro.descended = false, false
	elseif baro.prev_alt then
		if baro.prev_alt < ta and alt >= ta then baro.climbed, baro.descended = true, false end
		if baro.prev_alt > tl and alt <= tl then baro.descended, baro.climbed = true, false end
	end
	if alt < ta - 300 then baro.climbed = false end			-- back below: no reminder
	if alt > tl + 300 then baro.descended = false end
	baro.prev_alt = alt
	local on = (baro.time % 1.0) < 0.5
	local function vis(mode)
		local flash = (baro.climbed and mode == 0) or (baro.descended and mode == 1)
		return (not flash or on) and 1 or 0
	end
	A320_capt_baro_vis = vis(A333DR_f_capt_baro_mode)
	A320_fo_baro_vis = vis(A333DR_f_fo_baro_mode)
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
	A320_op_pitch()
	A320_ths_reset()
	A320_thr_red()
	A320_managed_speed()
	A320_baro_reminder()
end
