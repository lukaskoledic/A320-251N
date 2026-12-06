--[[
*****************************************************************************************
* Program Script Name	:	A333.rmp320
*
* A320 Radio Management Panels RMP 1 (captain) and RMP 2 (first officer), after the
* FlyByWire A32NX documentation (pedestal, RMP):
*   ON/OFF: power (RMP 1 on DC ESS, RMP 2 on DC 2). Off: displays and lights out, no control.
*   Com selection keys VHF1 / VHF2 / VHF3 / HF1 / HF2: the green light on the selected key;
*   ACTIVE shows that radio's active frequency, STBY/CRS its standby frequency.
*   VHF1 / VHF2 are X-Plane's COM 1 / COM 2 (8.33 kHz channels); VHF3 shows DATA when it is
*   on data link (as at start-up) and can be tuned for voice; HF1 / HF2 2.000 - 29.999 MHz.
*   Transfer key: the standby frequency becomes active and the old active goes to standby.
*   Knobs: outer MHz, inner kHz (VHF 8.33 kHz channels, HF 1 kHz).
*   SEL (white) on both RMPs when a transceiver normally associated with one RMP is tuned
*   by the other: VHF1 on RMP 2, VHF2 on RMP 1, VHF3 / HF1 / HF2 on either.
*   AM: AM mode for the selected HF (light while the selected HF is in AM).
*   NAV (guarded): radio navigation backup tuning. With NAV on, VOR / ILS / ADF select the
*   receiver of that side (RMP 1: VOR 1 / ILS 1 / ADF 1, RMP 2: the 2s; VOR 1 / 2 are X-Plane's
*   NAV 3 / 4 in this aircraft, ILS 1 / 2 NAV 1 / 2) on the displays:
*   VOR / ILS: ACTIVE frequency, STBY/CRS the standby frequency; after a transfer it shows
*   the course (C-123, set with the knobs: inner 1 deg, outer 10 deg) until the next
*   transfer. ADF: kHz, outer 100 kHz, inner 1 kHz (0.5 steps are not used). MLS: not
*   installed (dashes). BFO: beat frequency oscillator on / off (light), with ADF.
* Displays (a320.acf, groups RMP320 1 / 2): laminar/A333/rmp320/<win><n>_code with
*   10 x kind + digits (kind 1 int + 3 decimals, 2 int + 1 decimal), 50 DATA, 60 dashes,
*   70 course, 0 blank; _int, _frac, _crs.
*****************************************************************************************
--]]

simDR_rmp_bus_volts		= find_dataref("sim/cockpit2/electrical/bus_volts")
simDR_rmp_annun_brt		= find_dataref("sim/cockpit2/electrical/instrument_brightness_ratio_manual[15]")
A333DR_rmp_ann_lt		= find_dataref("laminar/a333/switches/ann_light_pos")

simDR_rmp_com1_act		= find_dataref("sim/cockpit2/radios/actuators/com1_frequency_hz_833")
simDR_rmp_com2_act		= find_dataref("sim/cockpit2/radios/actuators/com2_frequency_hz_833")
simDR_rmp_com1_stby		= find_dataref("sim/cockpit2/radios/actuators/com1_standby_frequency_hz_833")
simDR_rmp_com2_stby		= find_dataref("sim/cockpit2/radios/actuators/com2_standby_frequency_hz_833")
-- receivers in this aircraft: ILS 1 / 2 are X-Plane's NAV 1 / 2 (index 0 / 1), VOR 1 / 2 are NAV 3 / 4 (2 / 3)
simDR_rmp_nav_act		= find_dataref("sim/cockpit2/radios/actuators/nav_frequency_hz")
simDR_rmp_nav_stby		= find_dataref("sim/cockpit2/radios/actuators/nav_standby_frequency_hz")
simDR_rmp_nav_crs		= find_dataref("sim/cockpit2/radios/actuators/nav_obs_deg_mag_pilot")
simDR_rmp_adf1_act		= find_dataref("sim/cockpit2/radios/actuators/adf1_frequency_hz")
simDR_rmp_adf2_act		= find_dataref("sim/cockpit2/radios/actuators/adf2_frequency_hz")
simDR_rmp_adf1_stby		= find_dataref("sim/cockpit2/radios/actuators/adf1_standby_frequency_hz")
simDR_rmp_adf2_stby		= find_dataref("sim/cockpit2/radios/actuators/adf2_standby_frequency_hz")

-- commands per side (plain locals: command objects, no XLua table wrapping involved)
local CMD = {}
for r = 1, 2 do
	CMD[r] = {
		com_flip = find_command("sim/radios/com" .. r .. "_standy_flip"),
		com_coarse_up = find_command("sim/radios/stby_com" .. r .. "_coarse_up"),
		com_coarse_dn = find_command("sim/radios/stby_com" .. r .. "_coarse_down"),
		com_fine_up = find_command("sim/radios/stby_com" .. r .. "_fine_up_833"),
		com_fine_dn = find_command("sim/radios/stby_com" .. r .. "_fine_down_833"),
		adf_flip = find_command("sim/radios/adf" .. r .. "_standy_flip"),
	}
end

local function com_act(n) if n == 1 then return simDR_rmp_com1_act end return simDR_rmp_com2_act end
local function com_stby(n) if n == 1 then return simDR_rmp_com1_stby end return simDR_rmp_com2_stby end
-- X-Plane nav receiver index for RMP r and nav selection ns (1 VOR, 2 ILS)
local function navi(r, ns) if ns == 1 then return r + 1 end return r - 1 end
local function nav_act(r, ns) return simDR_rmp_nav_act[navi(r, ns)] end
local function nav_stby(r, ns) return simDR_rmp_nav_stby[navi(r, ns)] end
local function nav_crs(r, ns) return simDR_rmp_nav_crs[navi(r, ns)] end
local function adf_act(r) if r == 1 then return simDR_rmp_adf1_act end return simDR_rmp_adf2_act end
local function adf_stby(r) if r == 1 then return simDR_rmp_adf1_stby end return simDR_rmp_adf2_stby end
local function set_adf_stby(r, v) if r == 1 then simDR_rmp_adf1_stby = v else simDR_rmp_adf2_stby = v end end

-- keys (index into the light / key arrays): 0 VHF1, 1 VHF2, 2 VHF3, 3 HF1, 4 HF2, 5 AM, 6 NAV, 7 VOR, 8 ILS,
-- 9 MLS, 10 ADF, 11 BFO, 12 SEL (light only) / transfer (key position only)
local RMP_KEYS = {"vhf1", "vhf2", "vhf3", "hf1", "hf2", "am", "nav", "vor", "ils", "mls", "adf", "bfo", "xfer"}

RMP_on_pos		= create_dataref("laminar/A333/rmp320/on_pos", "array[2]")
RMP_guard_pos	= create_dataref("laminar/A333/rmp320/guard_pos", "array[2]")
RMP_light1		= create_dataref("laminar/A333/rmp320/light1", "array[13]")
RMP_light2		= create_dataref("laminar/A333/rmp320/light2", "array[13]")
RMP_key1		= create_dataref("laminar/A333/rmp320/key1", "array[13]")
RMP_key2		= create_dataref("laminar/A333/rmp320/key2", "array[13]")
RMP_outer		= create_dataref("laminar/A333/rmp320/outer_knob", "array[2]")
RMP_inner		= create_dataref("laminar/A333/rmp320/inner_knob", "array[2]")
RMP_act1_code = create_dataref("laminar/A333/rmp320/act1_code", "number")
RMP_act1_int = create_dataref("laminar/A333/rmp320/act1_int", "number")
RMP_act1_frac = create_dataref("laminar/A333/rmp320/act1_frac", "number")
RMP_stby1_code = create_dataref("laminar/A333/rmp320/stby1_code", "number")
RMP_stby1_int = create_dataref("laminar/A333/rmp320/stby1_int", "number")
RMP_stby1_frac = create_dataref("laminar/A333/rmp320/stby1_frac", "number")
RMP_stby1_crs = create_dataref("laminar/A333/rmp320/stby1_crs", "number")
RMP_act2_code = create_dataref("laminar/A333/rmp320/act2_code", "number")
RMP_act2_int = create_dataref("laminar/A333/rmp320/act2_int", "number")
RMP_act2_frac = create_dataref("laminar/A333/rmp320/act2_frac", "number")
RMP_stby2_code = create_dataref("laminar/A333/rmp320/stby2_code", "number")
RMP_stby2_int = create_dataref("laminar/A333/rmp320/stby2_int", "number")
RMP_stby2_frac = create_dataref("laminar/A333/rmp320/stby2_frac", "number")
RMP_stby2_crs = create_dataref("laminar/A333/rmp320/stby2_crs", "number")

-- window: 1 RMP1 ACTIVE, 2 RMP1 STBY, 3 RMP2 ACTIVE, 4 RMP2 STBY
local function put(w, code, int, frac)
	if w == 1 then RMP_act1_code = code; RMP_act1_int = int; RMP_act1_frac = frac
	elseif w == 2 then RMP_stby1_code = code; RMP_stby1_int = int; RMP_stby1_frac = frac
	elseif w == 3 then RMP_act2_code = code; RMP_act2_int = int; RMP_act2_frac = frac
	else RMP_stby2_code = code; RMP_stby2_int = int; RMP_stby2_frac = frac end
end

-- state (plain Lua locals: XLua wraps global tables, see A333.switches)
local st = {
	on = {1, 1}, guard = {0, 0}, sel = {1, 2}, nav = {false, false}, navsel = {0, 0}, crs_mode = {false, false},
	bfo = {false, false}, am = {false, false},		-- am per HF1 / HF2
	vhf3_act = 0, vhf3_stby = 131725,			-- vhf3_act 0 = DATA
	hf_act = {8911, 13306}, hf_stby = {5649, 6604},	-- kHz
}

local function powered(r)
	local bus = r == 1 and 0 or 1
	return st.on[r] == 1 and simDR_rmp_bus_volts[bus] > 20
end

local function knob(r, outer, dir)
	if not powered(r) then return end
	if outer then RMP_outer[r - 1] = RMP_outer[r - 1] + dir else RMP_inner[r - 1] = RMP_inner[r - 1] + dir end
	local c = CMD[r]
	if st.nav[r] and st.navsel[r] > 0 then
		local ns = st.navsel[r]
		if ns == 1 or ns == 2 then
			if st.crs_mode[r] then
				simDR_rmp_nav_crs[navi(r, ns)] = (nav_crs(r, ns) + dir * (outer and 10 or 1)) % 360
			else
				local f = nav_stby(r, ns)			-- 10 kHz units: 108.00 - 117.95 MHz, 50 kHz steps
				local mhz, k = math.floor(f / 100), f % 100
				if outer then
					mhz = mhz + dir
					if mhz > 117 then mhz = 108 elseif mhz < 108 then mhz = 117 end
				else
					k = (k + dir * 5) % 100
				end
				simDR_rmp_nav_stby[navi(r, ns)] = mhz * 100 + k
			end
		elseif ns == 4 then
			local f = adf_stby(r) + dir * (outer and 100 or 1)
			if f > 1799 then f = f - 1610 elseif f < 190 then f = f + 1610 end
			set_adf_stby(r, f)
		end
		return
	end
	local s = st.sel[r]
	if s == 1 or s == 2 then
		local cs = CMD[s]
		if outer then
			if dir > 0 then cs.com_coarse_up:once() else cs.com_coarse_dn:once() end
		else
			if dir > 0 then cs.com_fine_up:once() else cs.com_fine_dn:once() end
		end
	elseif s == 3 then
		local f = st.vhf3_stby == 0 and 118000 or st.vhf3_stby
		local mhz, khz = math.floor(f / 1000), f % 1000
		if outer then
			mhz = mhz + dir
			if mhz > 136 then mhz = 118 elseif mhz < 118 then mhz = 136 end
		else
			khz = (khz + dir * 25) % 1000
		end
		st.vhf3_stby = mhz * 1000 + khz
	else
		local h = s - 3
		local mhz, khz = math.floor(st.hf_stby[h] / 1000), st.hf_stby[h] % 1000
		if outer then
			mhz = mhz + dir
			if mhz > 29 then mhz = 2 elseif mhz < 2 then mhz = 29 end
		else
			khz = (khz + dir) % 1000
		end
		st.hf_stby[h] = mhz * 1000 + khz
	end
end

local function transfer(r)
	if not powered(r) then return end
	local c = CMD[r]
	if st.nav[r] and st.navsel[r] > 0 then
		local ns = st.navsel[r]
		if ns == 1 or ns == 2 then
			if not st.crs_mode[r] then
				local i = navi(r, ns)
				simDR_rmp_nav_act[i], simDR_rmp_nav_stby[i] = simDR_rmp_nav_stby[i], simDR_rmp_nav_act[i]
			end
			st.crs_mode[r] = not st.crs_mode[r]
		elseif ns == 4 then
			c.adf_flip:once()
		end
		return
	end
	local s = st.sel[r]
	if s == 1 or s == 2 then
		CMD[s].com_flip:once()
	elseif s == 3 then
		st.vhf3_act, st.vhf3_stby = st.vhf3_stby, st.vhf3_act
	else
		local h = s - 3
		st.hf_act[h], st.hf_stby[h] = st.hf_stby[h], st.hf_act[h]
	end
end

local function key(r, k, phase)
	local keys = r == 1 and RMP_key1 or RMP_key2
	if phase == 2 then keys[k] = 0 return end
	if phase ~= 0 then return end
	keys[k] = 1
	if not powered(r) then return end
	if k <= 4 then
		st.sel[r] = k + 1
		st.navsel[r] = 0
	elseif k == 5 then
		local s = st.sel[r]
		if s >= 4 then st.am[s - 3] = not st.am[s - 3] end
	elseif k == 6 then
		if st.guard[r] == 1 then
			st.nav[r] = not st.nav[r]
			if not st.nav[r] then st.navsel[r] = 0 end
		end
	elseif k >= 7 and k <= 10 then
		if st.nav[r] then
			st.navsel[r] = k - 6			-- 1 VOR, 2 ILS, 3 MLS, 4 ADF
			st.crs_mode[r] = false
		end
	elseif k == 11 then
		if st.nav[r] and st.navsel[r] == 4 then st.bfo[r] = not st.bfo[r] end
	elseif k == 12 then
		transfer(r)
	end
end

-- commands: laminar/A333/rmp320/<n>/<key>, on_off, guard, outer_up / outer_dn / inner_up / inner_dn
for r = 1, 2 do
	for k, name in ipairs(RMP_KEYS) do
		create_command("laminar/A333/rmp320/" .. r .. "/" .. name, "RMP " .. r .. " " .. string.upper(name), function(phase, duration) key(r, k - 1, phase) end)
	end
	create_command("laminar/A333/rmp320/" .. r .. "/on_off", "RMP " .. r .. " ON / OFF", function(phase, duration) if phase == 0 then st.on[r] = 1 - st.on[r] end end)
	create_command("laminar/A333/rmp320/" .. r .. "/guard", "RMP " .. r .. " NAV guard", function(phase, duration) if phase == 0 then st.guard[r] = 1 - st.guard[r] end end)
	create_command("laminar/A333/rmp320/" .. r .. "/outer_up", "RMP " .. r .. " outer knob (MHz) up", function(phase, duration) if phase == 0 then knob(r, true, 1) end end)
	create_command("laminar/A333/rmp320/" .. r .. "/outer_dn", "RMP " .. r .. " outer knob (MHz) down", function(phase, duration) if phase == 0 then knob(r, true, -1) end end)
	create_command("laminar/A333/rmp320/" .. r .. "/inner_up", "RMP " .. r .. " inner knob (kHz) up", function(phase, duration) if phase == 0 then knob(r, false, 1) end end)
	create_command("laminar/A333/rmp320/" .. r .. "/inner_dn", "RMP " .. r .. " inner knob (kHz) down", function(phase, duration) if phase == 0 then knob(r, false, -1) end end)
end

-- display helpers
local function show_khz(w, khz)			-- kHz x 1000 value (118725) -> 118.725
	local mhz = math.floor(khz / 1000)
	put(w, 10 + (mhz >= 100 and 3 or (mhz >= 10 and 2 or 1)), mhz, khz % 1000)
end

local function show_nav(w, f10)			-- 10 kHz units (11030) -> 110.300
	put(w, 13, math.floor(f10 / 100), (f10 % 100) * 10)
end

local function show_adf(w, khz)
	local k = math.floor(khz + 0.25)
	put(w, 20 + (k >= 1000 and 4 or 3), k, 0)
end

local function show_vhf3(w, v)
	if v == 0 then put(w, 50, 0, 0) else show_khz(w, v) end
end

local function displays(r)
	local a, s = 2 * r - 1, 2 * r
	if not powered(r) then
		put(a, 0, 0, 0)
		put(s, 0, 0, 0)
		return
	end
	if st.nav[r] and st.navsel[r] > 0 then
		local ns = st.navsel[r]
		if ns == 1 or ns == 2 then
			show_nav(a, nav_act(r, ns))
			if st.crs_mode[r] then
				put(s, 70, 0, 0)
				local crs = math.floor(nav_crs(r, ns) + 0.5) % 360
				if r == 1 then RMP_stby1_crs = crs else RMP_stby2_crs = crs end
			else
				show_nav(s, nav_stby(r, ns))
			end
		elseif ns == 3 then
			put(a, 60, 0, 0)
			put(s, 60, 0, 0)
		else
			show_adf(a, adf_act(r))
			show_adf(s, adf_stby(r))
		end
		return
	end
	local sel = st.sel[r]
	if sel == 1 or sel == 2 then
		show_khz(a, com_act(sel))
		show_khz(s, com_stby(sel))
	elseif sel == 3 then
		show_vhf3(a, st.vhf3_act)
		show_vhf3(s, st.vhf3_stby)
	else
		show_khz(a, st.hf_act[sel - 3])
		show_khz(s, st.hf_stby[sel - 3])
	end
end

local function lights(r)
	local test = A333DR_rmp_ann_lt == 2
	local b = simDR_rmp_annun_brt
	local on = powered(r)
	local s = st.sel[r]
	local navd = st.nav[r] and st.navsel[r] > 0
	local sel_lit = (st.on[1] == 1 and (st.sel[1] == 2 or st.sel[1] >= 3)) or (st.on[2] == 1 and (st.sel[2] == 1 or st.sel[2] >= 3))
	local lt = r == 1 and RMP_light1 or RMP_light2
	local function set(k, lit) lt[k] = ((test or (on and lit)) and 1 or 0) * b end
	for k = 0, 4 do set(k, k + 1 == s and not navd) end
	set(5, s >= 4 and st.am[s - 3])
	set(6, st.nav[r])
	for k = 7, 10 do set(k, st.nav[r] and st.navsel[r] == k - 6) end
	set(11, st.bfo[r])
	set(12, sel_lit)
end

function A320_rmp320()
	for r = 1, 2 do
		RMP_on_pos[r - 1] = st.on[r]
		RMP_guard_pos[r - 1] = RMP_guard_pos[r - 1] + (st.guard[r] - RMP_guard_pos[r - 1]) * math.min(1, SIM_PERIOD * 8)
		displays(r)
		lights(r)
	end
end

function after_physics()
	A320_rmp320()
end

function after_replay()
	A320_rmp320()
end
