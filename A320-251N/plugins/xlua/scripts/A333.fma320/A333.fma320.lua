--[[
*****************************************************************************************
* Program Script Name	:	A333.fma320
*
* FMA mode-change boxes (A320): a newly engaged mode is boxed in white for 10 s, in each of the first three
* columns of both PFDs: 1 the A/THR mode, 2 the vertical mode, 3 the lateral mode
* (laminar/A333/fma/box_col1 .. 3, a320.acf). The MAN TOGA / MAN FLX / MAN MCT legends carry their own box.
* A column's mode is taken from what the FMA shows (X-Plane's autopilot and A/THR modes, the A333.systems FMA
* status datarefs); a change to nothing shown does not box.
*****************************************************************************************
--]]

simDR_fma_athr			= find_dataref("sim/cockpit2/autopilot/autothrottle_enabled")
simDR_fma_is_mach		= find_dataref("sim/cockpit/autopilot/airspeed_is_mach")
simDR_fma_floor			= find_dataref("sim/flightmodel2/controls/airbus_speed_warn_thro_1")
simDR_fma_alt_mode		= find_dataref("sim/cockpit2/autopilot/altitude_mode")
simDR_fma_alts_capt		= find_dataref("sim/cockpit2/autopilot/alts_captured")
simDR_fma_altv_capt		= find_dataref("sim/cockpit2/autopilot/altv_captured")
simDR_fma_hdg_mode		= find_dataref("sim/cockpit2/autopilot/heading_mode")
simDR_fma_gpss			= find_dataref("sim/cockpit2/autopilot/gpss_status")
simDR_fma_nav			= find_dataref("sim/cockpit2/autopilot/nav_status")
simDR_fma_gs			= find_dataref("sim/cockpit2/autopilot/glideslope_status")
simDR_fma_thr_clb		= find_dataref("laminar/A333/PFD/FMAs/thr_clb_status")
simDR_fma_thr_mct		= find_dataref("laminar/A333/PFD/FMAs/thr_mct_status")
simDR_fma_thr_lvr		= find_dataref("laminar/A333/PFD/FMAs/thr_lvr_status")
simDR_fma_man_toga		= find_dataref("laminar/A333/PFD/FMAs/man_toga_status")
simDR_fma_man_flex		= find_dataref("laminar/A333/PFD/FMAs/man_flex_status")
simDR_fma_man_mct		= find_dataref("laminar/A333/PFD/FMAs/man_mct_status")
simDR_fma_alt_star		= find_dataref("laminar/A333/PFD/FMAs/alt_star_status")
simDR_fma_clb_des		= find_dataref("laminar/A333/PFD/FMAs/climb_descend")
simDR_fma_exped			= find_dataref("laminar/A333/autopilot/exped_on")

FMA_box1				= create_dataref("laminar/A333/fma/box_col1", "number")
FMA_box2				= create_dataref("laminar/A333/fma/box_col2", "number")
FMA_box3				= create_dataref("laminar/A333/fma/box_col3", "number")

local BOX_SEC = 10
local SETTLE = 0.3				-- a mode must last this long to count (X-Plane passes some for a frame or two)
local col = {
	{key = nil, pend = nil, pend_t = 0, t = 0},
	{key = nil, pend = nil, pend_t = 0, t = 0},
	{key = nil, pend = nil, pend_t = 0, t = 0},
}
local start_t = 0

local function key1()
	if simDR_fma_man_toga == 1 or simDR_fma_man_flex == 1 or simDR_fma_man_mct == 1 then return nil end	-- boxed legends
	if simDR_fma_floor >= 1 then return "floor" .. simDR_fma_floor end
	if simDR_fma_athr < 1 then return nil end
	return string.format("%d/%d/%d/%d/%d", simDR_fma_athr, simDR_fma_is_mach, simDR_fma_thr_clb, simDR_fma_thr_mct, simDR_fma_thr_lvr)
end

local SHOWN2 = {[4] = true, [5] = true, [6] = true, [8] = true, [9] = true, [10] = true, [19] = true, [20] = true}
local function key2()
	local m = simDR_fma_alt_mode
	if not SHOWN2[m] then return nil end
	return string.format("%d/%d/%d/%d/%d/%d/%d", m, simDR_fma_alts_capt, simDR_fma_altv_capt, simDR_fma_alt_star,
		(m == 5 or m == 20) and simDR_fma_clb_des or 0, simDR_fma_exped, m == 8 and simDR_fma_gs or 0)
end

local function key3()
	local h = simDR_fma_hdg_mode
	if h == 0 and simDR_fma_gpss < 2 and simDR_fma_nav < 2 then return nil end
	return string.format("%d/%d/%d", h, simDR_fma_gpss >= 2 and 1 or 0, simDR_fma_nav >= 2 and 1 or 0)
end

local KEYS = {key1, key2, key3}

local function update(c, k)
	if k ~= c.pend then
		c.pend = k
		c.pend_t = 0
	else
		c.pend_t = c.pend_t + SIM_PERIOD
	end
	if c.pend_t >= SETTLE and c.pend ~= c.key then
		local first = c.key == nil and start_t < 2
		c.key = c.pend
		if c.key ~= nil and not first then c.t = BOX_SEC + SETTLE - c.pend_t else c.t = 0 end
	end
	if c.key == nil then c.t = 0 end
	if c.t > 0 then c.t = c.t - SIM_PERIOD end
	return c.t > 0 and 1 or 0
end

function after_physics()
	start_t = start_t + SIM_PERIOD
	FMA_box1 = update(col[1], KEYS[1]())
	FMA_box2 = update(col[2], KEYS[2]())
	FMA_box3 = update(col[3], KEYS[3]())
end

function flight_start()
	start_t = 0
	for i = 1, 3 do col[i].key, col[i].pend, col[i].pend_t, col[i].t = nil, nil, 0, 0 end
end
