--[[
*****************************************************************************************
* Program Script Name	:	A333.levers320
*
* FLAPS lever, as on the A320: it only rests in its detents 0, 1, 2, 3, FULL (0 / 0.25 / 0.5 /
* 0.75 / 1), whatever moves it. The mouse drag / wheel (cockpit_3d/a320_cockpit.obj drag axis on
* laminar/A333/levers320/flap_lever) lands on the nearest detent; a hardware axis (throttle
* quadrant) writes X-Plane's flap handle request continuously, so the request is put on the
* nearest detent every frame before the physics, and the flaps only ever run to a detent
* (with hysteresis: the axis must be 0.04 past the half-way point to change detent).
* flap_lever_anim swings the lever to the new detent (0.1 s per detent) and flap_detent
* (0..4) clicks it (a320.snd), only when a detent is reached.
* Thrust levers (A320): the lever angle (laminar/A333/levers320/thr_lever1_deg / thr_lever2_deg, deg forward of IDLE;
* writable: the mouse drag / wheel in cockpit_3d/a320_cockpit.obj) runs from MAX REV (22.7 deg aft) through REV
* IDLE (5.7 deg aft) and IDLE (0) to CL (24.7), FLX/MCT (34.5) and TOGA (44.8). Aft of IDLE is the
* reverse range: X-Plane's reverse (prop_mode 3) with the thrust from REV IDLE to MAX REV; back
* forward of it, forward thrust again (the reverser stows; A333.systems locks it out in flight).
* X-Plane's reverse commands / a hardware throttle work as before: the lever follows them
* (thr_lever_anim, the OBJ's keys: 0..1 forward = the throttle, -1 = MAX REV; it swings at
* 60 deg/s, so selecting reverse moves it back to REV IDLE). The reverse latching lever on the
* front of each thrust lever (rev_latch, 0 down .. 1 lifted 65 deg about its hub) is lifted while
* the lever is aft of IDLE, as the pilot's fingers hold it to pull the lever into reverse, and
* drops at IDLE (0.15 s).
* (The speedbrake lever drags X-Plane's own dataref directly.)
*****************************************************************************************
--]]

simDR_lev_flap_req		= find_dataref("sim/cockpit2/controls/flap_handle_request_ratio")
simDR_lev_frame_time	= find_dataref("sim/operation/misc/frame_rate_period")
simDR_lev_axis_avail	= find_dataref("sim/joystick/joy_mapped_axis_avail")
simDR_lev_axis_value	= find_dataref("sim/joystick/joy_mapped_axis_value")
simDR_lev_flap_disagree	= find_dataref("sim/cockpit2/controls/flap_disagree")
simDR_lev_flap_config	= find_dataref("sim/cockpit2/controls/flap_config")
local LEV_FLAP_AXIS = 11		-- X-Plane's mapped axis type for the flaps

local function lev_detent(v)
	return math.max(0, math.min(1, math.floor(v * 4 + 0.5) / 4))
end

function A320_lev_flap_DRhandler()
	local v = lev_detent(LEV_flap_lever)
	LEV_flap_lever = v
	simDR_lev_flap_req = v
end

LEV_flap_lever			= create_dataref("laminar/A333/levers320/flap_lever", "number", A320_lev_flap_DRhandler)
LEV_flap_lever_anim		= create_dataref("laminar/A333/levers320/flap_lever_anim", "number")
LEV_flap_detent			= create_dataref("laminar/A333/levers320/flap_detent", "number")
-- X-Plane's flap disagree / configuration with one-frame flips filtered out (E/WD): on the frames a
-- hardware axis changes (even by its noise) X-Plane applies the raw axis inside the physics, so
-- for that frame the flaps "disagree"; a change only passes once it has lasted 0.25 s
LEV_flap_disagree		= create_dataref("laminar/A333/levers320/flap_disagree", "number")
LEV_flap_config			= create_dataref("laminar/A333/levers320/flap_config", "number")
local lev_deb = {dis = {v = 0, t = 0}, cfg = {v = 0, t = 0}}
local LEV_DEBOUNCE = 0.25

local function lev_debounce(d, raw, dt)
	if raw == d.v then d.t = 0 else
		d.t = d.t + dt
		if d.t >= LEV_DEBOUNCE then d.v = raw; d.t = 0 end
	end
	return d.v
end

-- the detent the lever is in; an axis value between two detents only takes the lever to the
-- other one once it is clearly past the half-way point (hysteresis), so a hand resting near the
-- boundary (axis noise) does not flick it between the two
local lev_flap_cur = -1
local LEV_HYST = 0.04

local lev_axis_last = -1

local function A320_lev_flap_snap()
	local r = simDR_lev_flap_req
	-- a hardware flap axis: its own value (the request is the snapped one between its changes)
	if simDR_lev_axis_avail[LEV_FLAP_AXIS] == 1 then
		local ax = simDR_lev_axis_value[LEV_FLAP_AXIS]
		if math.abs(ax - lev_axis_last) > 0.0005 then
			lev_axis_last = ax
			r = ax
		end
	end
	local nearest = lev_detent(r)
	if lev_flap_cur < 0 or math.abs(r - nearest) < 0.0001 or math.abs(r - lev_flap_cur) > 0.125 + LEV_HYST then
		lev_flap_cur = nearest			-- a detent written (mouse, keys) or clearly in the next one
	end
	local v = lev_flap_cur
	if simDR_lev_flap_req ~= v then simDR_lev_flap_req = v end
	LEV_flap_lever = v
	LEV_flap_detent = v * 4
end

-- thrust lever detents (A320): CL, FLX/MCT, TOGA (the acf FADEC notches 0.53, 0.76, 1.0). A lever (a hardware axis
-- included) within 0.05 of a notch rests in it, so CL / FLX / TOGA can be found on a throttle without a detent
-- (with the lever a little short of CL the A/THR stayed armed, the thrust low: near the stall, alpha floor).
simDR_lev_throttle		= find_dataref("sim/cockpit2/engine/actuators/throttle_ratio")
simDR_lev_prop_mode		= find_dataref("sim/cockpit2/engine/actuators/prop_mode")	-- 3 reverse
simDR_lev_running		= find_dataref("sim/flightmodel/engine/ENGN_running")
local LEV_THR_NOTCH = {0.53, 0.76, 1.0}

-- "Throttle up / down a bit" (sim/engines/throttle_up / _down, both levers; _up_1 / _down_1, _up_2 / _down_2, one
-- lever) held: X-Plane moves the lever(s); with an engine running a lever stops at the next detent (CL, FLX/MCT, TOGA)
-- and is held there until the key is let go; pressed again (also a short tap) it leaves the detent and runs on to the
-- next one. With no engine running the levers run straight from IDLE to TOGA and back, as on the Laminar A330. A lever
-- the keys took out of a detent is not caught by that detent's snap (below) again until it is LEV_SNAP away from it.
-- (Before, the snap caught a lever every frame as X-Plane's command moves it only a little per frame: stuck at CL.)
local LEV_SNAP = 0.05
local lev_cmd = {}
for e = 0, 1 do lev_cmd[e] = {dir = 0, stopped = false, prev = 0, hold = 0, free = -1} end

local function A320_lev_thr_cmd(engines, dir, phase)
	for _, e in ipairs(engines) do
		local c = lev_cmd[e]
		if phase == 0 then
			local v = simDR_lev_throttle[e]
			c.dir, c.stopped, c.prev, c.free = dir, false, v, -1
			for _, n in ipairs(LEV_THR_NOTCH) do
				if math.abs(v - n) < LEV_SNAP then c.free = n end		-- leaving this detent
			end
		elseif phase == 2 and c.dir == dir then
			c.dir = 0
		end
	end
end
local LEV_KEYS = {{"sim/engines/throttle_up", {0, 1}, 1}, {"sim/engines/throttle_down", {0, 1}, -1},
	{"sim/engines/throttle_up_1", {0}, 1}, {"sim/engines/throttle_down_1", {0}, -1},
	{"sim/engines/throttle_up_2", {1}, 1}, {"sim/engines/throttle_down_2", {1}, -1}}
simCMD_lev_keys = {}
for k, def in ipairs(LEV_KEYS) do
	simCMD_lev_keys[k] = wrap_command(def[1], function(phase) A320_lev_thr_cmd(def[2], def[3], phase) end, function() end)
end

local function A320_lev_thr_cmd_run()
	local stops = simDR_lev_running[0] == 1 or simDR_lev_running[1] == 1
	for e = 0, 1 do
		local c = lev_cmd[e]
		local v = simDR_lev_throttle[e]
		if c.free >= 0 and math.abs(v - c.free) >= LEV_SNAP then c.free = -1 end	-- clear of the detent it left
		if c.dir ~= 0 and simDR_lev_prop_mode[e] ~= 3 then
			if c.stopped then
				simDR_lev_throttle[e] = c.hold
			elseif stops then
				for _, n in ipairs(LEV_THR_NOTCH) do
					if (c.dir > 0 and c.prev < n - 1e-4 and v >= n) or (c.dir < 0 and c.prev > n + 1e-4 and v <= n) then
						c.stopped, c.hold, c.free = true, n, -1
						simDR_lev_throttle[e] = n
					end
				end
			end
			c.prev = simDR_lev_throttle[e]
		end
	end
end

local function A320_lev_thrust_snap()
	for e = 0, 1 do
		local v = simDR_lev_throttle[e]
		local c = lev_cmd[e]
		local notches = (simDR_lev_prop_mode[e] == 3 or c.dir ~= 0) and {} or LEV_THR_NOTCH	-- not in reverse, not while a key moves it
		for _, n in ipairs(notches) do
			if math.abs(v - n) < LEV_SNAP and v ~= n and n ~= c.free then
				simDR_lev_throttle[e] = n
			end
		end
	end
end

-- thrust lever angle (deg forward of IDLE) against the throttle: CL / FLX-MCT / TOGA notches as the OBJ's keys
local THR_KEYS = {{0, 0}, {0.53, 24.700211}, {0.76, 34.541906}, {1, 44.772641}}
local REV_IDLE_DEG, MAX_REV_DEG = 5.7, 22.686263

local function thr_to_deg(t)
	for k = 2, #THR_KEYS do
		local a, b = THR_KEYS[k - 1], THR_KEYS[k]
		if t <= b[1] then return a[2] + (b[2] - a[2]) * (t - a[1]) / (b[1] - a[1]) end
	end
	return THR_KEYS[#THR_KEYS][2]
end

local function deg_to_thr(d)
	for k = 2, #THR_KEYS do
		local a, b = THR_KEYS[k - 1], THR_KEYS[k]
		if d <= b[2] then return a[1] + (b[1] - a[1]) * (d - a[2]) / (b[2] - a[2]) end
	end
	return 1
end

-- the lever's angle from X-Plane's state (forward: the throttle; reverse: REV IDLE .. MAX REV)
local function sim_lever_deg(e)
	local t = math.max(0, math.min(1, simDR_lev_throttle[e]))
	if simDR_lev_prop_mode[e] == 3 then return -(REV_IDLE_DEG + t * (MAX_REV_DEG - REV_IDLE_DEG)) end
	return thr_to_deg(t)
end

-- the mouse moved a lever: forward of half-way to REV IDLE forward thrust, aft of it reverse
local function lev_deg_get(e) if e == 0 then return LEV_thr_lever1_deg end return LEV_thr_lever2_deg end
local function lev_deg_set(e, v) if e == 0 then LEV_thr_lever1_deg = v else LEV_thr_lever2_deg = v end end

function A320_lev_thr_DRhandler()
	for e = 0, 1 do
		local d = math.max(-MAX_REV_DEG, math.min(THR_KEYS[#THR_KEYS][2], lev_deg_get(e)))
		if math.abs(d - sim_lever_deg(e)) > 0.01 then
			if d < -REV_IDLE_DEG / 2 then
				simDR_lev_prop_mode[e] = 3
				simDR_lev_throttle[e] = math.max(0, math.min(1, (-d - REV_IDLE_DEG) / (MAX_REV_DEG - REV_IDLE_DEG)))
			else
				if simDR_lev_prop_mode[e] == 3 then simDR_lev_prop_mode[e] = 1 end
				simDR_lev_throttle[e] = deg_to_thr(math.max(0, d))
			end
		end
	end
end

LEV_thr_lever1_deg		= create_dataref("laminar/A333/levers320/thr_lever1_deg", "number", A320_lev_thr_DRhandler)
LEV_thr_lever2_deg		= create_dataref("laminar/A333/levers320/thr_lever2_deg", "number", A320_lev_thr_DRhandler)
LEV_thr_lever_anim		= create_dataref("laminar/A333/levers320/thr_lever_anim", "array[2]")
LEV_rev_latch			= create_dataref("laminar/A333/levers320/rev_latch", "array[2]")

local function A320_lev_thr_lever()
	local step = 60 * simDR_lev_frame_time
	for e = 0, 1 do
		local d = sim_lever_deg(e)
		lev_deg_set(e, d)
		-- the drawn lever swings to it (OBJ keys: forward the throttle ratio, aft -deg / MAX REV)
		local cur = LEV_thr_lever_anim[e]
		local cur_deg = cur >= 0 and thr_to_deg(cur) or cur * MAX_REV_DEG
		if math.abs(d - cur_deg) <= step then cur_deg = d elseif d > cur_deg then cur_deg = cur_deg + step else cur_deg = cur_deg - step end
		LEV_thr_lever_anim[e] = cur_deg >= 0 and deg_to_thr(cur_deg) or cur_deg / MAX_REV_DEG
		-- reverse latching lever: lifted while the lever is in the reverse range
		local lt = cur_deg < -0.3 and 1 or 0
		local l = LEV_rev_latch[e]
		local ls = simDR_lev_frame_time / 0.15
		if math.abs(lt - l) <= ls then l = lt elseif lt > l then l = l + ls else l = l - ls end
		LEV_rev_latch[e] = l
	end
end

function before_physics()
	A320_lev_flap_snap()
	A320_lev_thr_cmd_run()
	A320_lev_thrust_snap()
end

function after_physics()
	A320_lev_flap_snap()
	-- the lever swings to its detent: 2.5 ratio / s = 0.1 s per detent
	local target, step = LEV_flap_lever, 2.5 * simDR_lev_frame_time
	local a = LEV_flap_lever_anim
	if math.abs(target - a) <= step then a = target elseif target > a then a = a + step else a = a - step end
	LEV_flap_lever_anim = a
	local dt = simDR_lev_frame_time
	LEV_flap_disagree = lev_debounce(lev_deb.dis, simDR_lev_flap_disagree, dt)
	LEV_flap_config = lev_debounce(lev_deb.cfg, simDR_lev_flap_config, dt)
	A320_lev_thr_lever()
end

function flight_start()
	lev_flap_cur = -1
	lev_axis_last = -1
	A320_lev_flap_snap()
	lev_deb.dis.v, lev_deb.cfg.v = simDR_lev_flap_disagree, simDR_lev_flap_config
	LEV_flap_disagree, LEV_flap_config = lev_deb.dis.v, lev_deb.cfg.v
	LEV_flap_lever_anim = LEV_flap_lever
end
