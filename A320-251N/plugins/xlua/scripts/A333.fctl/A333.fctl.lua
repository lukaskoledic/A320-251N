--[[
*****************************************************************************************
* Script Name :  A333.fctl.lua
* Process: A320 flight control computers (ELAC 1/2, SEC 1/2/3, FAC 1/2)
*
* The surfaces are flown by X-Plane's Airbus fly-by-wire (acf/_airbus_FBW), so a
* computer that is switched off is modelled with X-Plane's control law and surface
* failures:
*
*   Hydraulics (A320 actuators): each aileron green + blue, left elevator blue + green, right
*   elevator yellow + green; a surface with none of its systems above 1450 psi, or their
*   maintenance panel LEAK MEASUREMENT VALVES OFF, is held like a lost computer's (the
*   rudder only on the ECAM: X-Plane has no rudder actuator failure).
*   ELAC 1 + 2 off    ailerons in damping mode (held at neutral), pitch by the SECs,
*                     roll by the spoilers: ALTN law, roll direct (ALTN 2)
*   SEC 1 off         spoilers 3 + 4 retracted (X-Plane roll spoiler group 1)
*   SEC 2 off         spoiler 5 retracted (roll spoiler group 2)
*   SEC 3 off         spoilers 1 (+2) retracted (ground spoiler panel, speedbrake group 1)
*   SEC 1 + 3 off     speedbrakes inhibited (A333.switches, A333_speedbrake_inhibit)
*   SEC 1 + 2 + 3 off no spoilers: ALTN law
*   FAC 1 + 2 off     no yaw damper, no rudder trim: ALTN law
*   ELAC 1 + 2 and SEC 1 + 2 off
*                     mechanical backup: no pitch from the sidesticks (pitch trim
*                     wheel and rudder only), direct law
*   ADIRS in flight: 2 ADRs or 2 IRs lost ALTN, 3 ADRs ALTN 2, 3 IRs direct
*   ALTN law + landing gear down: direct law
*   Not in normal law: the autopilot disconnects and cannot be engaged
*
* A computer works when its pushbutton is ON and its bus is powered: ELAC 1 and SEC 1 on
* DC ESS, ELAC 2, SEC 2 and SEC 3 on DC 2, FAC 1 on AC ESS + DC ESS, FAC 2 on AC 2 + DC 2.
* A computer that is ON but not working lights its FAULT light (A333.annunciators).
*
* Rudder travel limiter (FACs): 25 degrees up to 160 kt, down to 3.4 degrees at 380 kt.
* With both FACs lost it stays where it was, and full travel comes back when the slats
* are extended.
*
* X-Plane's failures are only set by this script and only cleared when this script set
* them, so failures set by the user in X-Plane's failure menu are left alone.
*****************************************************************************************
--]]

--*************************************************************************************--
--** 				               FIND X-PLANE DATAREFS              			     **--
--*************************************************************************************--

simDR_fctl_airbus_law			= find_dataref("sim/flightmodel2/controls/airbus_law")
simDR_fctl_gear_handle_down		= find_dataref("sim/cockpit2/controls/gear_handle_down")
simDR_fctl_yaw_damper_on		= find_dataref("sim/cockpit2/switches/yaw_damper_on")
simDR_fctl_speedbrake1_deg		= find_dataref("sim/flightmodel2/wing/speedbrake1_deg")
simDR_fctl_servos_on			= find_dataref("sim/cockpit2/autopilot/servos_on")
simCMD_fctl_servos_off			= find_command("sim/autopilot/servos_off_any")
simDR_fctl_ias					= find_dataref("sim/cockpit2/gauges/indicators/airspeed_kts_pilot")
simDR_fctl_slat_ratio			= find_dataref("sim/flightmodel2/controls/slat1_deploy_ratio")
simDR_fctl_rudder_max_L			= find_dataref("sim/aircraft/controls/acf_rudd_lr")
simDR_fctl_rudder_max_R			= find_dataref("sim/aircraft/controls/acf_rudd_rr")
simDR_fctl_ac2_volts			= find_dataref("sim/cockpit2/electrical/bus_volts[1]")
simDR_fctl_ac_ess_volts			= find_dataref("sim/cockpit2/electrical/bus_volts[3]")
A333DR_fctl_dc_ess_powered		= find_dataref("laminar/A333/ecam/elec/dc_ess_busbar_status")
A333DR_fctl_dc2_powered			= find_dataref("laminar/A333/ecam/elec/dc2_busbar_status")

-- the pushbuttons (A333.switches); the A330 names are kept: PRIM 2 is ELAC 2, PRIM 1 and 3
-- are FAC 1 and 2
A333DR_fctl_elac1_pos			= find_dataref("laminar/A333/buttons/fcc_elac1_pos")
A333DR_fctl_elac2_pos			= find_dataref("laminar/A333/buttons/fcc_prim2_pos")
A333DR_fctl_sec1_pos			= find_dataref("laminar/A333/buttons/fcc_sec1_pos")
A333DR_fctl_sec2_pos			= find_dataref("laminar/A333/buttons/fcc_sec2_pos")
A333DR_fctl_sec3_pos			= find_dataref("laminar/A333/buttons/fcc_sec3_pos")
A333DR_fctl_fac1_pos			= find_dataref("laminar/A333/buttons/fcc_prim1_pos")
A333DR_fctl_fac2_pos			= find_dataref("laminar/A333/buttons/fcc_prim3_pos")
-- ADIRS (A333.adirs): number of working ADRs / IRs
A333DR_fctl_adr_count			= find_dataref("laminar/A333/adirs/adr_count")
A333DR_fctl_ir_count			= find_dataref("laminar/A333/adirs/ir_count")
simDR_fctl_on_ground			= find_dataref("sim/flightmodel/failures/onground_any")
simDR_fctl_hyd_g				= find_dataref("sim/cockpit2/hydraulics/indicators/hydraulic_pressure_1")
simDR_fctl_hyd_y				= find_dataref("sim/cockpit2/hydraulics/indicators/hydraulic_pressure_2")
simDR_fctl_hyd_b				= find_dataref("sim/cockpit2/hydraulics/indicators/hydraulic_pressure_3")
A333DR_fctl_leak_g				= find_dataref("laminar/A333/maint/leak_g")		-- A333.maint320, 1 valve open
A333DR_fctl_leak_b				= find_dataref("laminar/A333/maint/leak_b")
A333DR_fctl_leak_y				= find_dataref("laminar/A333/maint/leak_y")

--*************************************************************************************--
--** 				              CREATE CUSTOM DATAREFS              			     **--
--*************************************************************************************--

-- 1 = the computer is working (read by the ECAM, A333.ecam_fws)
A333DR_fctl_elac1				= create_dataref("laminar/A333/fctl/elac1", "number")
A333DR_fctl_elac2				= create_dataref("laminar/A333/fctl/elac2", "number")
A333DR_fctl_sec1				= create_dataref("laminar/A333/fctl/sec1", "number")
A333DR_fctl_sec2				= create_dataref("laminar/A333/fctl/sec2", "number")
A333DR_fctl_sec3				= create_dataref("laminar/A333/fctl/sec3", "number")
A333DR_fctl_fac1				= create_dataref("laminar/A333/fctl/fac1", "number")
A333DR_fctl_fac2				= create_dataref("laminar/A333/fctl/fac2", "number")
A333DR_fctl_mech_backup			= create_dataref("laminar/A333/fctl/mech_backup", "number")
A333DR_fctl_fac					= create_dataref("laminar/A333/fctl/fac", "number")				-- a FAC works: characteristic speeds on the PFD
A333DR_fctl_pitch_trim_msg		= create_dataref("laminar/A333/fctl/pitch_trim_msg", "number")	-- PFD: 1 USE MAN PITCH TRIM, 2 MAN PITCH TRIM ONLY
A333DR_fctl_rudder_limit		= create_dataref("laminar/A333/fctl/rudder_travel_limit_deg", "number")
A333DR_fctl_pfd_alpha_prot		= create_dataref("laminar/A333/fctl/pfd_alpha_prot", "number")	-- PFD alpha prot band: normal law and a FAC

-- Drawn ailerons and roll spoilers (objects/Fuselage.obj). X-Plane's Airbus FBW roll loop limit-cycles at frame
-- rate: its roll command flips by about +-0.1 every 2 .. 3 frames (also with the AP off, stick neutral, no
-- turbulence), so X-Plane's surface angles flicker by +-1 .. 2.7 deg. The flight model keeps them; the
-- animation shows them through a median over the last 0.12 s and a 0.05 s low-pass: the frame-to-frame
-- flips go, the FBW's 0.2 .. 0.3 s checks (opposite aileron when the stick is let go) stay (about 80 %).
simDR_fctl_aileron1_deg			= find_dataref("sim/flightmodel2/wing/aileron1_deg")
simDR_fctl_spoiler1_deg			= find_dataref("sim/flightmodel2/wing/spoiler1_deg")
simDR_fctl_spoiler2_deg			= find_dataref("sim/flightmodel2/wing/spoiler2_deg")
A333DR_fctl_vis_ail_L			= create_dataref("laminar/A333/fctl/vis_aileron_L_deg", "number")	-- aileron1_deg[4]
A333DR_fctl_vis_ail_R			= create_dataref("laminar/A333/fctl/vis_aileron_R_deg", "number")	-- aileron1_deg[5]
A333DR_fctl_vis_spo1_L			= create_dataref("laminar/A333/fctl/vis_spoiler1_L_deg", "number")	-- spoiler1_deg[2]
A333DR_fctl_vis_spo1_R			= create_dataref("laminar/A333/fctl/vis_spoiler1_R_deg", "number")	-- spoiler1_deg[3]
A333DR_fctl_vis_spo2_L			= create_dataref("laminar/A333/fctl/vis_spoiler2_L_deg", "number")	-- spoiler2_deg[4]
A333DR_fctl_vis_spo2_R			= create_dataref("laminar/A333/fctl/vis_spoiler2_R_deg", "number")	-- spoiler2_deg[5]

--*************************************************************************************--
--** 				                  FAILURES                        			     **--
--*************************************************************************************--

local FAILED = 6
local F = "sim/operation/failures/"

-- a global table of datarefs, so XLua reads and writes them by field
A333_fctl_fail = {
	altn		= find_dataref(F .. "rel_airbus_alternate"),
	altn2		= find_dataref(F .. "rel_airbus_alternate2"),
	direct		= find_dataref(F .. "rel_airbus_direct"),
	ail_L		= find_dataref(F .. "rel_fcon_ailn_1_lft_cntr"),
	ail_R		= find_dataref(F .. "rel_fcon_ailn_1_rgt_cntr"),
	spl34_L		= find_dataref(F .. "rel_fcon_rspo_1_lft_cntr"),
	spl34_R		= find_dataref(F .. "rel_fcon_rspo_1_rgt_cntr"),
	spl5_L		= find_dataref(F .. "rel_fcon_rspo_2_lft_cntr"),
	spl5_R		= find_dataref(F .. "rel_fcon_rspo_2_rgt_cntr"),
	spl1_L		= find_dataref(F .. "rel_fcon_sbrk_1_lft_lock"),
	spl1_R		= find_dataref(F .. "rel_fcon_sbrk_1_rgt_lock"),
	elev_U		= find_dataref(F .. "rel_elv_U"),
	elev_D		= find_dataref(F .. "rel_elv_D"),
	elev_L		= find_dataref(F .. "rel_fcon_elev_1_lft_cntr"),
	elev_R		= find_dataref(F .. "rel_fcon_elev_1_rgt_cntr"),
	rud_trim	= find_dataref(F .. "rel_trim_rud"),
}

-- the failures this script has set
local ours = {}

-- sets a failure while `failed`, and clears it again only if this script set it
local function set_failure(key, failed)
	if failed then
		if not ours[key] and A333_fctl_fail[key] == 0 then
			A333_fctl_fail[key] = FAILED
			ours[key] = true
		end
	elseif ours[key] then
		if A333_fctl_fail[key] == FAILED then
			A333_fctl_fail[key] = 0
		end
		ours[key] = nil
	end
end

--*************************************************************************************--
--** 				                 COMPUTERS                        			     **--
--*************************************************************************************--

local function is_on(pos)
	return pos ~= 0
end

local RUDDER_MAX = 25
local RTL = {{160, 25}, {200, 18.4}, {250, 11.5}, {300, 6.8}, {350, 4.3}, {380, 3.4}}

local function rudder_travel_limit(ias)
	if ias <= RTL[1][1] then return RTL[1][2] end
	for i = 2, #RTL do
		if ias <= RTL[i][1] then
			local a, b = RTL[i - 1], RTL[i]
			return a[2] + (b[2] - a[2]) * (ias - a[1]) / (b[1] - a[1])
		end
	end
	return RTL[#RTL][2]
end

A333_fctl_rudder_limit = RUDDER_MAX

function A333_fctl_computers()
	local dc_ess, dc2 = A333DR_fctl_dc_ess_powered == 1, A333DR_fctl_dc2_powered == 1
	local ac_ess, ac2 = simDR_fctl_ac_ess_volts > 100, simDR_fctl_ac2_volts > 100
	local elac1 = is_on(A333DR_fctl_elac1_pos) and dc_ess
	local elac2 = is_on(A333DR_fctl_elac2_pos) and dc2
	local sec1 = is_on(A333DR_fctl_sec1_pos) and dc_ess
	local sec2 = is_on(A333DR_fctl_sec2_pos) and dc2
	local sec3 = is_on(A333DR_fctl_sec3_pos) and dc2
	local fac1 = is_on(A333DR_fctl_fac1_pos) and ac_ess and dc_ess
	local fac2 = is_on(A333DR_fctl_fac2_pos) and ac2 and dc2

	A333DR_fctl_elac1 = elac1 and 1 or 0
	A333DR_fctl_elac2 = elac2 and 1 or 0
	A333DR_fctl_sec1 = sec1 and 1 or 0
	A333DR_fctl_sec2 = sec2 and 1 or 0
	A333DR_fctl_sec3 = sec3 and 1 or 0
	A333DR_fctl_fac1 = fac1 and 1 or 0
	A333DR_fctl_fac2 = fac2 and 1 or 0

	local elac = elac1 or elac2
	local sec_pitch = sec1 or sec2
	local spoilers = sec1 or sec2 or sec3
	local fac = fac1 or fac2
	local mech_backup = not elac and not sec_pitch
	A333DR_fctl_mech_backup = mech_backup and 1 or 0
	A333DR_fctl_fac = fac and 1 or 0

	-- control law
	local law = 0											-- 0 normal, 1 ALTN, 2 ALTN 2, 3 direct
	if mech_backup then
		law = 3
	elseif not elac then
		law = 2
	elseif not spoilers or not fac then
		law = 1
	end
	-- ADIRS, in flight: two ADRs or two IRs lost ALTN, all three ADRs ALTN 2, all three IRs
	-- direct (on the ground the IRs are still aligning)
	if simDR_fctl_on_ground == 0 then
		local adr, ir = A333DR_fctl_adr_count, A333DR_fctl_ir_count
		if ir == 0 then
			law = 3
		elseif adr == 0 then
			law = math.max(law, 2)
		elseif adr <= 1 or ir <= 1 then
			law = math.max(law, 1)
		end
	end
	if (law == 1 or law == 2) and simDR_fctl_gear_handle_down == 1 then
		law = 3
	end
	set_failure("altn", law == 1)
	set_failure("altn2", law == 2)
	set_failure("direct", law == 3)

	-- ailerons: damping mode without an ELAC
	-- hydraulic supply to the primary flight controls (through the LEAK MEASUREMENT VALVES)
	local G = A333DR_fctl_leak_g == 1 and simDR_fctl_hyd_g > 1450
	local B = A333DR_fctl_leak_b == 1 and simDR_fctl_hyd_b > 1450
	local Y = A333DR_fctl_leak_y == 1 and simDR_fctl_hyd_y > 1450
	local ail_hyd = G or B
	set_failure("ail_L", not elac or not ail_hyd)
	set_failure("ail_R", not elac or not ail_hyd)

	-- spoilers
	set_failure("spl34_L", not sec1)
	set_failure("spl34_R", not sec1)
	set_failure("spl5_L", not sec2)
	set_failure("spl5_R", not sec2)
	-- X-Plane can only freeze this panel where it is, so wait until it is retracted
	local spl1_in = simDR_fctl_speedbrake1_deg[0] < 0.5 and simDR_fctl_speedbrake1_deg[1] < 0.5
	set_failure("spl1_L", not sec3 and (spl1_in or ours.spl1_L))
	set_failure("spl1_R", not sec3 and (spl1_in or ours.spl1_R))

	-- mechanical backup: no pitch from the sidesticks, the elevators held at neutral (X-Plane's
	-- no-authority failures alone still move them), the THS is trimmed by hand
	set_failure("elev_U", mech_backup)
	set_failure("elev_D", mech_backup)
	set_failure("elev_L", mech_backup or not (B or G))
	set_failure("elev_R", mech_backup or not (Y or G))

	-- FACs: yaw damper and rudder trim
	simDR_fctl_yaw_damper_on = fac and 1 or 0
	set_failure("rud_trim", not fac)

	-- rudder travel limiter
	if fac then
		A333_fctl_rudder_limit = rudder_travel_limit(simDR_fctl_ias)
	elseif simDR_fctl_slat_ratio > 0.01 then
		A333_fctl_rudder_limit = RUDDER_MAX
	end
	simDR_fctl_rudder_max_L = A333_fctl_rudder_limit
	simDR_fctl_rudder_max_R = A333_fctl_rudder_limit
	A333DR_fctl_rudder_limit = A333_fctl_rudder_limit

	-- PFD pitch trim messages: direct law, mechanical backup
	if mech_backup then
		A333DR_fctl_pitch_trim_msg = 2
	elseif law == 3 then
		A333DR_fctl_pitch_trim_msg = 1
	else
		A333DR_fctl_pitch_trim_msg = 0
	end

	A333DR_fctl_pfd_alpha_prot = (fac and simDR_fctl_airbus_law == 0) and 1 or 0

	-- the autopilot needs normal law
	if simDR_fctl_airbus_law ~= 0 and simDR_fctl_servos_on == 1 then
		simCMD_fctl_servos_off:once()
	end
end

--*************************************************************************************--
--** 				              DRAWN CONTROL SURFACES                 			     **--
--*************************************************************************************--

local VIS_WINDOW = 0.12								-- s, median window
local VIS_TAU = 0.05								-- s, low-pass after the median
local vis_hist = {}									-- newest first: {dt, six surface angles}
local vis_out = {0, 0, 0, 0, 0, 0}

function A320_fctl_visual_surfaces()
	if SIM_PERIOD <= 0 then return end
	table.insert(vis_hist, 1, {SIM_PERIOD, simDR_fctl_aileron1_deg[4], simDR_fctl_aileron1_deg[5],
		simDR_fctl_spoiler1_deg[2], simDR_fctl_spoiler1_deg[3], simDR_fctl_spoiler2_deg[4], simDR_fctl_spoiler2_deg[5]})
	local n, w = 0, 0.0
	while n < #vis_hist and w < VIS_WINDOW do
		n = n + 1
		w = w + vis_hist[n][1]
	end
	for k = #vis_hist, n + 1, -1 do vis_hist[k] = nil end
	local a = math.min(1.0, SIM_PERIOD / VIS_TAU)
	local buf = {}
	for i = 1, 6 do
		for k = 1, n do buf[k] = vis_hist[k][i + 1] end
		for k = n + 1, #buf do buf[k] = nil end
		table.sort(buf)
		vis_out[i] = vis_out[i] + (buf[math.floor(n / 2) + 1] - vis_out[i]) * a
	end
	A333DR_fctl_vis_ail_L, A333DR_fctl_vis_ail_R = vis_out[1], vis_out[2]
	A333DR_fctl_vis_spo1_L, A333DR_fctl_vis_spo1_R = vis_out[3], vis_out[4]
	A333DR_fctl_vis_spo2_L, A333DR_fctl_vis_spo2_R = vis_out[5], vis_out[6]
end

--*************************************************************************************--
--** 				                 EVENT CALLBACKS                  			     **--
--*************************************************************************************--

function after_physics()
	if IN_REPLAY == 0 then
		A333_fctl_computers()
	end
	A320_fctl_visual_surfaces()
end

function after_replay()
	A320_fctl_visual_surfaces()
end
