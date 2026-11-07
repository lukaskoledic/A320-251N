--[[
*****************************************************************************************
* Program Script Name	:	A333.levers320
*
* FLAPS lever, as on the A320: it only rests in its detents 0, 1, 2, 3, FULL (0 / 0.25 / 0.5 /
* 0.75 / 1), whatever moves it. The mouse drag / wheel (Cockpit.obj drag axis on
* laminar/A333/levers320/flap_lever) lands on the nearest detent; a hardware axis (throttle
* quadrant) writes X-Plane's flap handle request continuously, so the request is put on the
* nearest detent every frame before the physics, and the flaps only ever run to a detent
* (with hysteresis: the axis must be 0.04 past the half-way point to change detent).
* flap_lever_anim swings the lever to the new detent (0.1 s per detent) and flap_detent
* (0..4) clicks it (A320.snd), only when a detent is reached.
* (The speedbrake and thrust levers drag X-Plane's own datarefs directly.)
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
local LEV_THR_NOTCH = {0.53, 0.76, 1.0}

local function A320_lev_thrust_snap()
	for e = 0, 1 do
		local v = simDR_lev_throttle[e]
		for _, n in ipairs(LEV_THR_NOTCH) do
			if math.abs(v - n) < 0.05 and v ~= n then
				simDR_lev_throttle[e] = n
			end
		end
	end
end

function before_physics()
	A320_lev_flap_snap()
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
end

function flight_start()
	lev_flap_cur = -1
	lev_axis_last = -1
	A320_lev_flap_snap()
	lev_deb.dis.v, lev_deb.cfg.v = simDR_lev_flap_disagree, simDR_lev_flap_config
	LEV_flap_disagree, LEV_flap_config = lev_deb.dis.v, lev_deb.cfg.v
	LEV_flap_lever_anim = LEV_flap_lever
end
