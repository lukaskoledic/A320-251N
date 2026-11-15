--[[
*****************************************************************************************
* Program Script Name	:	A333.engpanel
*
* A320 overhead ENG panel: MAN START 1 / 2 and N1 MODE 1 / 2, guarded alternate action
* pushbuttons with ON lights.
*   MAN START ON with ENG MODE IGN/START (or CRANK) and the ENG MASTER OFF: the start valve
*   opens and the starter motors the engine dry (no fuel: that engine's LP / firewall valve is
*   held closed, no ignition). ENG MASTER ON then opens the fuel and the start goes on (FADEC).
*   The starter needs bleed air on that side (APU bleed or X BLEED), as on the aircraft.
*   N1 MODE ON (IAE): the FADEC controls the engine in N1 rated mode; the A/THR is not
*   available while an engine is in N1 mode (it disconnects and cannot be engaged).
* Pedestal ENG FAULT lights (laminar/A333/eng/fault1 / 2, amber): automatic start abort, during
*   an automatic start (ENG MASTER ON, MODE IGN/START, N2 below idle): starter failure; on the
*   ground also ignition failure (no light-up above 25 % N2), hot start (EGT above 750 C) or hung
*   start (not at idle after 120 s). On the ground the FADEC aborts the start: the fuel is cut (that
*   engine's LP valve held closed). The light and the abort stay until the ENG MASTER is set OFF.
*****************************************************************************************
--]]

simDR_engp_annun_brt	= find_dataref("sim/cockpit2/electrical/instrument_brightness_ratio_manual[15]")
simDR_engp_mode_sel		= find_dataref("sim/cockpit2/engine/actuators/eng_mode_selector")
simDR_engp_ign_key		= find_dataref("sim/cockpit2/engine/actuators/ignition_key")
simDR_engp_running		= find_dataref("sim/flightmodel2/engines/engine_is_burning_fuel")
simDR_engp_firewall_l	= find_dataref("sim/cockpit2/fuel/firewall_closed_left")
simDR_engp_firewall_r	= find_dataref("sim/cockpit2/fuel/firewall_closed_right")
simDR_engp_athr			= find_dataref("sim/cockpit2/autopilot/autothrottle_enabled")
simCMD_engp_athr_off	= find_command("sim/autopilot/autothrottle_hard_off")
A333DR_engp_master1		= find_dataref("laminar/A333/switches/engine1_start_pos")
A333DR_engp_master2		= find_dataref("laminar/A333/switches/engine2_start_pos")
ENGP_dry_motoring1		= create_dataref("laminar/A333/eng/dry_motoring1", "number")
ENGP_dry_motoring2		= create_dataref("laminar/A333/eng/dry_motoring2", "number")
A320_engp_fw_held = {false, false}
A333DR_engp_ann_lt		= find_dataref("laminar/a333/switches/ann_light_pos")

simDR_engp_n2			= find_dataref("sim/cockpit2/engine/indicators/N2_percent")
simDR_engp_ground		= find_dataref("sim/flightmodel/failures/onground_any")
simDR_engp_startr0		= find_dataref("sim/operation/failures/rel_startr0")
simDR_engp_startr1		= find_dataref("sim/operation/failures/rel_startr1")
simDR_engp_ignitr0		= find_dataref("sim/operation/failures/rel_ignitr0")
simDR_engp_ignitr1		= find_dataref("sim/operation/failures/rel_ignitr1")
A333DR_engp_egt			= find_dataref("laminar/A333/ecam/ewd320/egt")
ENGP_fault1				= create_dataref("laminar/A333/eng/fault1", "number")
ENGP_fault2				= create_dataref("laminar/A333/eng/fault2", "number")
A320_ENGP_HOT_START, A320_ENGP_HUNG_START, A320_ENGP_N2_IDLE = 750, 120, 57
A320_engp_start = {t = {0, 0}, fault = {false, false}}

A320_ENGP = {"man_start1", "man_start2", "n1_mode1", "n1_mode2"}
A320_engp_state = {man_start1 = 0, man_start2 = 0, n1_mode1 = 0, n1_mode2 = 0}
A320_engp_guard = {man_start1 = 0, man_start2 = 0, n1_mode1 = 0, n1_mode2 = 0}
A320_engp_ok = {}

ENGP_man_start1_guard_pos	= create_dataref("laminar/A333/buttons/eng/man_start1_guard_pos", "number")
ENGP_man_start2_guard_pos	= create_dataref("laminar/A333/buttons/eng/man_start2_guard_pos", "number")
ENGP_n1_mode1_guard_pos		= create_dataref("laminar/A333/buttons/eng/n1_mode1_guard_pos", "number")
ENGP_n1_mode2_guard_pos		= create_dataref("laminar/A333/buttons/eng/n1_mode2_guard_pos", "number")
ENGP_man_start1_pos			= create_dataref("laminar/A333/buttons/eng/man_start1_pos", "number")
ENGP_man_start2_pos			= create_dataref("laminar/A333/buttons/eng/man_start2_pos", "number")
ENGP_n1_mode1_pos			= create_dataref("laminar/A333/buttons/eng/n1_mode1_pos", "number")
ENGP_n1_mode2_pos			= create_dataref("laminar/A333/buttons/eng/n1_mode2_pos", "number")
ENGP_man_start1				= create_dataref("laminar/A333/eng/man_start1", "number")
ENGP_man_start2				= create_dataref("laminar/A333/eng/man_start2", "number")
ENGP_n1_mode1				= create_dataref("laminar/A333/eng/n1_mode1", "number")
ENGP_n1_mode2				= create_dataref("laminar/A333/eng/n1_mode2", "number")
ENGP_man_start1_on			= create_dataref("laminar/A333/annun/eng/man_start1_on", "number")
ENGP_man_start2_on			= create_dataref("laminar/A333/annun/eng/man_start2_on", "number")
ENGP_n1_mode1_on			= create_dataref("laminar/A333/annun/eng/n1_mode1_on", "number")
ENGP_n1_mode2_on			= create_dataref("laminar/A333/annun/eng/n1_mode2_on", "number")

local function guard_pos(name)
	if name == "man_start1" then return ENGP_man_start1_guard_pos
	elseif name == "man_start2" then return ENGP_man_start2_guard_pos
	elseif name == "n1_mode1" then return ENGP_n1_mode1_guard_pos end
	return ENGP_n1_mode2_guard_pos
end

local function set_pos(name, v)
	if name == "man_start1" then ENGP_man_start1_pos = v
	elseif name == "man_start2" then ENGP_man_start2_pos = v
	elseif name == "n1_mode1" then ENGP_n1_mode1_pos = v
	else ENGP_n1_mode2_pos = v end
end

local function pushbutton(name, phase)
	if phase == 0 then A320_engp_ok[name] = guard_pos(name) >= 0.8 end
	if not A320_engp_ok[name] then return end
	if phase == 0 then
		A320_engp_state[name] = 1 - A320_engp_state[name]
		set_pos(name, 1)
	elseif phase == 2 then
		set_pos(name, 0)
	end
end

function ENGP_man_start1_guard_CMD(phase, duration) if phase == 0 then A320_engp_guard.man_start1 = 1 - A320_engp_guard.man_start1 end end
function ENGP_man_start2_guard_CMD(phase, duration) if phase == 0 then A320_engp_guard.man_start2 = 1 - A320_engp_guard.man_start2 end end
function ENGP_n1_mode1_guard_CMD(phase, duration) if phase == 0 then A320_engp_guard.n1_mode1 = 1 - A320_engp_guard.n1_mode1 end end
function ENGP_n1_mode2_guard_CMD(phase, duration) if phase == 0 then A320_engp_guard.n1_mode2 = 1 - A320_engp_guard.n1_mode2 end end
function ENGP_man_start1_CMD(phase, duration) pushbutton("man_start1", phase) end
function ENGP_man_start2_CMD(phase, duration) pushbutton("man_start2", phase) end
function ENGP_n1_mode1_CMD(phase, duration) pushbutton("n1_mode1", phase) end
function ENGP_n1_mode2_CMD(phase, duration) pushbutton("n1_mode2", phase) end

create_command("laminar/A333/buttons/eng/man_start1_guard_toggle", "ENG MAN START 1 guard open/close", ENGP_man_start1_guard_CMD)
create_command("laminar/A333/buttons/eng/man_start2_guard_toggle", "ENG MAN START 2 guard open/close", ENGP_man_start2_guard_CMD)
create_command("laminar/A333/buttons/eng/n1_mode1_guard_toggle", "ENG N1 MODE 1 guard open/close", ENGP_n1_mode1_guard_CMD)
create_command("laminar/A333/buttons/eng/n1_mode2_guard_toggle", "ENG N1 MODE 2 guard open/close", ENGP_n1_mode2_guard_CMD)
create_command("laminar/A333/buttons/eng/man_start1_toggle", "ENG MAN START 1 (guard open)", ENGP_man_start1_CMD)
create_command("laminar/A333/buttons/eng/man_start2_toggle", "ENG MAN START 2 (guard open)", ENGP_man_start2_CMD)
create_command("laminar/A333/buttons/eng/n1_mode1_toggle", "ENG N1 MODE 1 (guard open)", ENGP_n1_mode1_CMD)
create_command("laminar/A333/buttons/eng/n1_mode2_toggle", "ENG N1 MODE 2 (guard open)", ENGP_n1_mode2_CMD)

local function step(cur, target)
	local s = 4 * SIM_PERIOD
	if target > cur then return math.min(1, cur + s) elseif target < cur then return math.max(0, cur - s) end
	return cur
end

function A320_engpanel()
	ENGP_man_start1_guard_pos = step(ENGP_man_start1_guard_pos, A320_engp_guard.man_start1)
	ENGP_man_start2_guard_pos = step(ENGP_man_start2_guard_pos, A320_engp_guard.man_start2)
	ENGP_n1_mode1_guard_pos = step(ENGP_n1_mode1_guard_pos, A320_engp_guard.n1_mode1)
	ENGP_n1_mode2_guard_pos = step(ENGP_n1_mode2_guard_pos, A320_engp_guard.n1_mode2)

	local st = A320_engp_state
	ENGP_man_start1 = st.man_start1
	ENGP_man_start2 = st.man_start2
	ENGP_n1_mode1 = st.n1_mode1
	ENGP_n1_mode2 = st.n1_mode2

	-- MAN START dry motoring
	local mode_start = simDR_engp_mode_sel == 1 or simDR_engp_mode_sel == -1
	local dry = {st.man_start1 == 1 and mode_start and A333DR_engp_master1 == 0 and simDR_engp_running[0] == 0,
		st.man_start2 == 1 and mode_start and A333DR_engp_master2 == 0 and simDR_engp_running[1] == 0}
	for e = 1, 2 do
		if dry[e] then
			if e == 1 then simDR_engp_firewall_l = 1 else simDR_engp_firewall_r = 1 end
			simDR_engp_ign_key[e - 1] = 4						-- spring-loaded: the starter while held
			A320_engp_fw_held[e] = true
		elseif A320_engp_fw_held[e] then						-- motoring over: the valve opens again
			if e == 1 then simDR_engp_firewall_l = 0 else simDR_engp_firewall_r = 0 end
			A320_engp_fw_held[e] = false
		end
	end
	ENGP_dry_motoring1 = dry[1] and 1 or 0
	ENGP_dry_motoring2 = dry[2] and 1 or 0

	-- ENG FAULT: automatic start abort, latched until the ENG MASTER is OFF
	local sa = A320_engp_start
	for e = 1, 2 do
		local i = e - 1
		local master = (e == 1 and A333DR_engp_master1 or A333DR_engp_master2) == 1
		local auto = master and simDR_engp_mode_sel == 1 and simDR_engp_n2[i] < A320_ENGP_N2_IDLE
		if auto then sa.t[e] = sa.t[e] + SIM_PERIOD else sa.t[e] = 0 end
		if not master then sa.fault[e] = false end
		if auto and not sa.fault[e] then
			local startr = (e == 1 and simDR_engp_startr0 or simDR_engp_startr1) == 6
			local ign = (e == 1 and simDR_engp_ignitr0 or simDR_engp_ignitr1) == 6
			if startr or (simDR_engp_ground == 1 and ((ign and simDR_engp_n2[i] > 25 and simDR_engp_running[i] == 0)
				or A333DR_engp_egt[i] > A320_ENGP_HOT_START or sa.t[e] > A320_ENGP_HUNG_START)) then
				sa.fault[e] = true
			end
		end
		-- ground abort: no fuel until the ENG MASTER is set OFF
		if sa.fault[e] and simDR_engp_ground == 1 and not dry[e] then
			if e == 1 then simDR_engp_firewall_l = 1 else simDR_engp_firewall_r = 1 end
			A320_engp_fw_held[e] = true
		elseif not dry[e] and A320_engp_fw_held[e] then
			if e == 1 then simDR_engp_firewall_l = 0 else simDR_engp_firewall_r = 0 end
			A320_engp_fw_held[e] = false
		end
	end
	ENGP_fault1 = sa.fault[1] and 1 or 0
	ENGP_fault2 = sa.fault[2] and 1 or 0

	-- N1 MODE: no A/THR
	if (st.n1_mode1 == 1 or st.n1_mode2 == 1) and simDR_engp_athr >= 0 then		-- armed or active (-1 hard off)
		simCMD_engp_athr_off:once()
	end

	local test = A333DR_engp_ann_lt == 2
	local b = simDR_engp_annun_brt
	ENGP_man_start1_on = ((test or st.man_start1 == 1) and 1 or 0) * b
	ENGP_man_start2_on = ((test or st.man_start2 == 1) and 1 or 0) * b
	ENGP_n1_mode1_on = ((test or st.n1_mode1 == 1) and 1 or 0) * b
	ENGP_n1_mode2_on = ((test or st.n1_mode2 == 1) and 1 or 0) * b
end

function A320_engp_no_athr()
	if (A320_engp_state.n1_mode1 == 1 or A320_engp_state.n1_mode2 == 1) and simDR_engp_athr >= 0 then
		simCMD_engp_athr_off:once()
	end
end

function before_physics()
	if IN_REPLAY == 1 then return end
	A320_engp_no_athr()
end

function after_physics()
	if IN_REPLAY == 1 then return end
	A320_engpanel()
end
