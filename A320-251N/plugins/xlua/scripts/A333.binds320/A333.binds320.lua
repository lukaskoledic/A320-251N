--[[
*****************************************************************************************
* Script Name :  A333.binds320.lua
* Process: key / joystick button commands for the cockpit knobs that could only be turned with the mouse
*
* Each knob gets laminar/A333/binds/<name>_up and _dn: a press turns it one step, held it keeps turning (after 0.4 s,
* end to end in about 3 s); it stops at its ends. The commands write the same dataref as the knob's mouse area in
* cockpit_3d/a320_cockpit.obj, so the knob, its animation and its function follow as with the mouse.
*****************************************************************************************
--]]

local HOLD_DELAY = 0.4			-- s before a held key keeps turning
local HOLD_TIME = 3.0			-- s, end to end while held

-- name, dataref, low, high, step per press, description
local KNOBS = {
	{"flood_main", "laminar/A333/lights/flood_main_knob", 0, 1, 0.05, "FLOOD LT MAIN PNL"},
	{"flood_ped", "laminar/A333/lights/flood_ped_knob", 0, 1, 0.05, "FLOOD LT PED"},
	{"integ_main_ped", "laminar/A333/lights/integ_main_knob", 0, 1, 0.05, "INTEG LT MAIN PNL & PED"},
	{"ovhd_integ", "laminar/A333/lights/ovhd_integ_knob", 0, 1, 0.05, "OVHD INTEG LT"},
	{"fo_pfd_brt", "laminar/A333/ilcp/fo_pfd_knob", 0, 1, 0.05, "F/O PFD brightness"},
	{"capt_nd_brt", "laminar/A333/ilcp/capt_nd_knob", 0, 1, 0.05, "CAPT ND brightness"},
	{"capt_nd_outer", "laminar/A333/ilcp/capt_nd_outer", 0, 1, 0.05, "CAPT ND weather / terrain brightness (outer knob)"},
	{"fo_nd_brt", "laminar/A333/ilcp/fo_nd_knob", 0, 1, 0.05, "F/O ND brightness"},
	{"fo_nd_outer", "laminar/A333/ilcp/fo_nd_outer", 0, 1, 0.05, "F/O ND weather / terrain brightness (outer knob)"},
	{"capt_loud", "laminar/A333/ilcp/capt_loud", 0, 1, 0.05, "CAPT LOUD SPEAKER volume"},
	{"fo_loud", "laminar/A333/ilcp/fo_loud", 0, 1, 0.05, "F/O LOUD SPEAKER volume"},
	{"wxr_gain", "laminar/A333/wxr/gain_knob", 0, 1, 0.05, "WXR GAIN"},
	{"wxr_tilt", "laminar/A333/wxr/tilt_knob", 0, 1, 0.05, "WXR TILT"},
	{"ckpt_temp", "laminar/A333/knob/cockpit_temp", -1, 1, 0.1, "CKPT temperature (up = hot)"},
	{"fwd_cabin_temp", "laminar/A333/knob/cabin_temp", -1, 1, 0.1, "FWD CABIN temperature (up = hot)"},
	{"aft_cabin_temp", "laminar/A333/knob/aft_cabin_temp", -1, 1, 0.1, "AFT CABIN temperature (up = hot)"},
	{"ldg_elev", "laminar/A333/press/ldg_elev_knob", -3, 14, 0.5, "LDG ELEV (x1000 ft; down to the end = AUTO)"},
	{"table_lt_capt", "laminar/A333/glareshield/table_lt_capt", 0, 1, 0.05, "Captain glareshield knob (no function)"},
	{"table_lt_fo", "laminar/A333/glareshield/table_lt_fo", 0, 1, 0.05, "F/O glareshield knob (no function)"},
	{"gs_integ_lt", "laminar/A333/glareshield/integ_lt", 0, 1, 0.05, "Glareshield integral lighting knob (no function)"},
	{"gs_fcu_disp", "laminar/A333/glareshield/fcu_disp", 0, 1, 0.05, "Glareshield FCU display knob (no function)"},
}

local held = {}					-- [name] = {dir, t}
BND_dref = {}

-- the datarefs are kept in a table, so they are read and written through XLua's wrapper (__get / __set), not as
-- globals; the knobs' scripts may load after this one, and the wrapper resolves the dataref when it is used
local function bnd_step(k, amount)
	local d = BND_dref[k[1]]
	local v = d:__get()
	if type(v) ~= "number" then return end
	d:__set(math.max(k[3], math.min(k[4], v + amount)))
end

for _, k in ipairs(KNOBS) do
	BND_dref[k[1]] = find_dataref(k[2])
	for _, dir in ipairs({1, -1}) do
		local suffix = dir > 0 and "_up" or "_dn"
		create_command("laminar/A333/binds/" .. k[1] .. suffix, k[6] .. (dir > 0 and " up" or " down"), function(phase)
			if phase == 0 then
				bnd_step(k, dir * k[5])
				held[k[1]] = {dir = dir, t = 0, k = k}
			elseif phase == 2 then
				held[k[1]] = nil
			end
		end)
	end
end

function after_physics()
	for _, h in pairs(held) do
		h.t = h.t + SIM_PERIOD
		if h.t > HOLD_DELAY then
			bnd_step(h.k, h.dir * (h.k[4] - h.k[3]) * SIM_PERIOD / HOLD_TIME)
		end
	end
end
