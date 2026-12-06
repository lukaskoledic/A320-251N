--[[
*****************************************************************************************
* Program Script Name	:	A333.autobrk320
*
* A320 autobrake. X-Plane's own autobrake has fixed levels (they braked about 20 % / 27 % harder
* than LO / MED and from the touchdown), so it is kept off (auto_brake_level 1) and this script
* brakes instead, through X-Plane's additional brake force (l_brake_add / r_brake_add: the
* pilot's pedals / keys still brake on top):
*   laminar/A333/autobrake/level: the selected mode, X-Plane's numbering: 1 off, 4 LO, 5 MED,
*     0 MAX (the LO / MED / MAX pushbuttons, A333.switches; the lights, ECAM and WHEEL page
*     read it).
*   Braking starts when the ground spoilers extend: LO 4 s after, MED 2 s after, MAX at once.
*   LO and MED hold a deceleration of 1.7 / 3.0 m/s2 (the brake force from the measured
*   deceleration, rising in about 1 s); MAX brakes fully.
*   Disarmed (level 1): brake pedal / key input above 30 % while braking or armed on the ground
*   after touchdown, the ground spoilers retracted after braking started, A/SKID & N/W STRG off.
*   MAX is for takeoff only: it disarms 1 s after liftoff, and it cannot be armed in flight (the MAX button only
*   moves, A333.switches; if MAX gets set in flight anyway, it disarms the same way). LO and MED stay armed in flight (armed for landing).
* laminar/A333/autobrake/active (1 braking), decel (m/s2, measured), cmd (brake force 0..1).
*****************************************************************************************
--]]

simDR_ab_xp_level		= find_dataref("sim/cockpit2/switches/auto_brake_level")
simDR_ab_l_add			= find_dataref("sim/flightmodel/controls/l_brake_add")
simDR_ab_r_add			= find_dataref("sim/flightmodel/controls/r_brake_add")
simDR_ab_l_pedal		= find_dataref("sim/cockpit2/controls/left_brake_ratio")
simDR_ab_r_pedal		= find_dataref("sim/cockpit2/controls/right_brake_ratio")
simDR_ab_spoilers		= find_dataref("sim/flightmodel2/controls/speedbrake_ratio")
simDR_ab_ground			= find_dataref("sim/flightmodel/failures/onground_any")
simDR_ab_gs				= find_dataref("sim/flightmodel/position/groundspeed")			-- m/s
simDR_ab_nws			= find_dataref("sim/cockpit2/controls/nosewheel_steer_on")		-- A/SKID & N/W STRG

function AB_level_written() end
AB_level				= create_dataref("laminar/A333/autobrake/level", "number", AB_level_written)
AB_active				= create_dataref("laminar/A333/autobrake/active", "number")
AB_decel				= create_dataref("laminar/A333/autobrake/decel", "number")
AB_cmd					= create_dataref("laminar/A333/autobrake/cmd", "number")

AB_level = 1

local TARGET = {[4] = 1.7, [5] = 3.0}		-- m/s2
local DELAY = {[4] = 4.0, [5] = 2.0, [0] = 0.0}
local MAX_AIR_TIME = 1.0			-- s airborne before MAX disarms (not on a bounce)
local ab = {air_time = 0, spoiler_time = 0, gs_prev = nil, decel = 0, started = false, wrote = false}

function after_physics()
	local dt = SIM_PERIOD
	if dt <= 0 then return end
	if simDR_ab_xp_level ~= 1 then simDR_ab_xp_level = 1 end		-- X-Plane's own autobrake stays off

	-- measured deceleration (groundspeed), smoothed over about 0.3 s
	local gs = simDR_ab_gs
	if ab.gs_prev then
		local a = -(gs - ab.gs_prev) / dt
		ab.decel = ab.decel + (a - ab.decel) * math.min(1, dt / 0.3)
	end
	ab.gs_prev = gs
	AB_decel = ab.decel

	local lvl = AB_level
	if simDR_ab_nws == 0 then lvl = 1 end								-- A/SKID & N/W STRG off
	local ground = simDR_ab_ground == 1
	local spoilers = ground and simDR_ab_spoilers > 0.5
	ab.spoiler_time = spoilers and (ab.spoiler_time + dt) or 0
	local pedals = math.max(simDR_ab_l_pedal, simDR_ab_r_pedal)

	-- disarm: pedals while braking (or armed on the ground after the spoilers came out), spoilers stowed after braking
	if lvl ~= 1 and ground and pedals > 0.3 and (ab.started or spoilers) then lvl = 1 end
	if lvl ~= 1 and ab.started and not spoilers then lvl = 1 end
	if not ground then ab.started = false end
	ab.air_time = ground and 0 or (ab.air_time + dt)
	if lvl == 0 and ab.air_time > MAX_AIR_TIME then lvl = 1 end			-- MAX: takeoff only
	AB_level = lvl

	local braking = lvl ~= 1 and spoilers and ab.spoiler_time >= (DELAY[lvl] or 0) and gs > 0.5
	if braking then
		if not ab.started then
			ab.started = true
			AB_cmd = 0
		end
		local cmd = AB_cmd
		if lvl == 0 then
			cmd = math.min(1, cmd + dt / 0.5)								-- MAX: full braking (0.5 s to apply)
		else
			local t = TARGET[lvl]
			-- integral on the deceleration error, rate limited (about 1 s from 0 to the first hold)
			local d = 0.35 * (t - ab.decel) * dt
			cmd = math.max(0, math.min(1, cmd + math.max(-dt, math.min(dt, d))))
		end
		AB_cmd = cmd
		AB_active = 1
		simDR_ab_l_add, simDR_ab_r_add = cmd, cmd
		ab.wrote = true
	else
		AB_active = 0
		AB_cmd = 0
		if ab.wrote then
			simDR_ab_l_add, simDR_ab_r_add = 0, 0
			ab.wrote = false
		end
	end
end

function flight_start()
	AB_level = 1
	ab.started, ab.gs_prev, ab.decel, ab.air_time = false, nil, 0, 0
end
