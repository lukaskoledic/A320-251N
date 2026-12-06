--[[
*****************************************************************************************
* Program Script Name	:	A333.cabpress
*
* A320 overhead CABIN PRESS panel and pressure controllers. X-Plane moves the outflow valve
* towards the commanded cabin altitude at the commanded rate; this script commands them:
*   MODE SEL AUTO: the two cabin pressure controllers (CPC 1 on DC ESS, CPC 2 on DC 2; either
*   one is enough). On the ground the cabin is depressurised (cabin = field). In climb and
*   cruise the cabin follows the schedule (about 0.19 x aircraft pressure altitude, at most
*   8 000 ft, not below the landing elevation) at 500 ft/min up, 300 ft/min down; in descent it
*   goes to the landing elevation at the rate that gets it there at touchdown (200..750 ft/min).
*   MODE SEL MAN (white MAN): MAN V/S CTL (spring-loaded UP / DN) drives the outflow valve
*   motor; UP opens it (cabin climbs), DN closes it (cabin descends); it stays where it is left.
*   FAULT (amber): both CPCs lost (laminar/A333/press/cpc1_fail, cpc2_fail or their DC bus);
*   in AUTO the outflow valve then stays where it is.
*   LDG ELEV: AUTO uses the FMS landing runway elevation (X-Plane's landing_alt_pilot; the
*   departure field before one is known), -2 .. 14 x 1000 ft is the selected elevation.
*   DITCHING (guarded, A333.switches): in AUTO the outflow valve closes (cabin held); the
*   packs, ram air and ventilation close in their own scripts.
*****************************************************************************************
--]]

simDR_cp_cab_alt_cmd	= find_dataref("sim/cockpit2/pressurization/actuators/cabin_altitude_ft")
simDR_cp_cab_vvi_cmd	= find_dataref("sim/cockpit2/pressurization/actuators/cabin_vvi_fpm")
simDR_cp_cab_alt		= find_dataref("sim/cockpit2/pressurization/indicators/cabin_altitude_ft")
simDR_cp_pa				= find_dataref("sim/flightmodel2/position/pressure_altitude")
simDR_cp_vs				= find_dataref("sim/flightmodel/position/vh_ind_fpm")
simDR_cp_ground			= find_dataref("sim/flightmodel/failures/onground_any")
simDR_cp_ldg_alt		= find_dataref("sim/cockpit2/radios/indicators/landing_alt_pilot")
simDR_cp_elev			= find_dataref("sim/flightmodel/position/elevation")
simDR_cp_annun_brt		= find_dataref("sim/cockpit2/electrical/instrument_brightness_ratio_manual[15]")
A333DR_cp_ann_lt		= find_dataref("laminar/a333/switches/ann_light_pos")
A333DR_cp_ditching		= find_dataref("laminar/A333/ditching_status")
A333DR_cp_dc_ess		= find_dataref("laminar/A333/ecam/elec320/dc_ess")
A333DR_cp_dc2			= find_dataref("laminar/A333/ecam/elec320/dc2")

function CP_written() end		-- writable: manipulators / failures
CP_mode					= create_dataref("laminar/A333/press/mode_sel", "number", CP_written)		-- 0 AUTO, 1 MAN
CP_mode_pos				= create_dataref("laminar/A333/buttons/press/mode_sel_pos", "number")	-- 1.2 while pressed
CP_man_vs				= create_dataref("laminar/A333/switches/press/man_vs_pos", "number")		-- -1 DN, 0, 1 UP
CP_knob					= create_dataref("laminar/A333/press/ldg_elev_knob", "number", CP_written)	-- -3 AUTO, -2 .. 14
CP_ldg_ft				= create_dataref("laminar/A333/press/ldg_elev_ft", "number")
CP_ldg_auto				= create_dataref("laminar/A333/press/ldg_elev_auto", "number")
CP_cpc1_fail			= create_dataref("laminar/A333/press/cpc1_fail", "number", CP_written)
CP_cpc2_fail			= create_dataref("laminar/A333/press/cpc2_fail", "number", CP_written)
CP_man_valve			= create_dataref("laminar/A333/press/man_outflow", "number")				-- MAN valve 0 closed .. 1
CP_annun_man			= create_dataref("laminar/A333/annun/press/mode_sel_man", "number")
CP_annun_fault			= create_dataref("laminar/A333/annun/press/mode_sel_fault", "number")
-- ECAM cautions (A333.ecam_fws): CAB PR SYS 1+2 FAULT, CAB PR LDG ELEV FAULT
CP_fws_sys12			= create_dataref("laminar/A333/press/fws_sys12_fault", "number")
CP_fws_ldg_elev			= create_dataref("laminar/A333/press/fws_ldg_elev_fault", "number")

CP_knob = -3
CP_valve = 0.5
CP_was_man = false
CP_dep_elev = 0

function CP_mode_sel_CMD(phase, duration)
	if phase == 0 then
		CP_mode = 1 - CP_mode
		CP_mode_pos = 1.2
	elseif phase == 2 then
		CP_mode_pos = CP_mode
	end
end

function CP_man_vs_up_CMD(phase, duration)
	CP_man_vs = phase == 2 and 0 or 1
end

function CP_man_vs_dn_CMD(phase, duration)
	CP_man_vs = phase == 2 and 0 or -1
end

CPCMD_mode_sel		= create_command("laminar/A333/buttons/press/mode_sel_toggle", "CABIN PRESS MODE SEL AUTO / MAN", CP_mode_sel_CMD)
CPCMD_man_vs_up		= create_command("laminar/A333/switches/press/man_vs_up", "CABIN PRESS MAN V/S CTL UP (hold)", CP_man_vs_up_CMD)
CPCMD_man_vs_dn		= create_command("laminar/A333/switches/press/man_vs_dn", "CABIN PRESS MAN V/S CTL DN (hold)", CP_man_vs_dn_CMD)

local function clamp(v, a, b) return math.max(a, math.min(b, v)) end

function CP_frame()
	-- LDG ELEV knob: AUTO detent below -2
	local k = clamp(CP_knob, -3, 14)
	if k < -2 then k = (k < -2.5) and -3 or -2 end
	CP_knob = k
	local ground = simDR_cp_ground == 1
	if ground then CP_dep_elev = simDR_cp_elev * 3.28084 end
	local auto_ldg = simDR_cp_ldg_alt
	local fms_ldg = math.abs(auto_ldg) >= 1
	if not fms_ldg then auto_ldg = CP_dep_elev end
	CP_ldg_auto = k < -2.5 and 1 or 0
	CP_ldg_ft = CP_ldg_auto == 1 and auto_ldg or k * 1000
	local ldg = CP_ldg_ft

	-- controllers and lights
	local sys1 = CP_cpc1_fail < 0.5 and A333DR_cp_dc_ess > 0.5
	local sys2 = CP_cpc2_fail < 0.5 and A333DR_cp_dc2 > 0.5
	local auto_ok = sys1 or sys2
	local test = A333DR_cp_ann_lt == 2
	CP_annun_man = ((test or CP_mode >= 0.5) and 1 or 0) * simDR_cp_annun_brt
	CP_annun_fault = ((test or not auto_ok) and 1 or 0) * simDR_cp_annun_brt
	CP_fws_sys12 = auto_ok and 0 or 1
	CP_fws_ldg_elev = (CP_ldg_auto == 1 and not fms_ldg and not ground and auto_ok and CP_mode < 0.5) and 1 or 0

	local cab, pa = simDR_cp_cab_alt, simDR_cp_pa
	local target, rate
	if CP_mode >= 0.5 then
		-- MAN: the valve stays where MAN V/S CTL leaves it; it starts where the rate is zero
		if not CP_was_man then CP_valve = 0.5 end
		CP_was_man = true
		CP_valve = clamp(CP_valve + CP_man_vs * 0.05 * SIM_PERIOD, 0, 1)
		local fpm = (CP_valve - 0.5) * 6000
		rate = math.abs(fpm)
		target = cab + (fpm >= 0 and 30000 or -30000)
		if rate < 20 then target, rate = cab, 20 end
	else
		CP_was_man = false
		if not auto_ok or A333DR_cp_ditching == 1 then
			target, rate = cab, 20								-- valve frozen / closed
		elseif ground then
			target, rate = pa, 500								-- depressurised on the ground
		else
			local vs = simDR_cp_vs
			if vs < -300 then
				local minutes = math.max(1, (pa - ldg) / -vs)
				target = ldg
				rate = clamp((cab - ldg) / minutes, 200, 750)
			else
				target = math.max(ldg, math.min(8000, 0.19 * pa))
				rate = target > cab and 500 or 300
			end
		end
	end
	simDR_cp_cab_alt_cmd = target
	simDR_cp_cab_vvi_cmd = rate
	CP_man_valve = CP_valve
end

function after_physics()
	if IN_REPLAY == 1 then return end
	CP_frame()
end
