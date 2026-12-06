--[[
*****************************************************************************************
* Script Name :  A333.adirs.lua
* Process: A320 ADIRS (ADIRU 1/2/3: ADR and IR) and the ATT HDG / AIR DATA switching
*
* Each ADIRU has a mode selector (OFF / NAV / ATT), an IR and an ADR pushbutton
* (A333.switches). An ADIRU works when its selector is not OFF and it has power:
* ADIRU 1 and 3 on AC ESS, ADIRU 2 on AC 2, each with a battery backup (ADIRU 2 for
* 5 minutes only, on the ground). Running on batteries lights ON BAT, which also comes
* on for a few seconds when an ADIRU starts.
*
*   ADR   works as soon as the ADIRU is on and its pushbutton is ON.
*   ALIGN light: steady while an IR aligns; flashing on an alignment fault: the aircraft
*         moved (ground speed above 2 kt) during a NAV alignment (set the selector OFF and
*         back to NAV to restart), or no present position after 10 minutes. The position
*         comes from the FROM/TO entered on the MCDU INIT page (read from the MCDU screens);
*         a NAV alignment does not finish without it.
*   IR    NAV: aligns for 5 minutes at the equator up to 10 minutes from 60 degrees
*         latitude; ATT: attitude after 20 seconds. NAV -> ATT keeps the IR; ATT -> NAV
*         realigns, on the ground only. An ADIRU switched OFF loses its alignment.
*   FAST ALIGN (not on the A320; a simulator option, on request): the command laminar/A333/adirs/fast_align
*         (also the lower USB key on the tablets, now labelled IRS) cuts what is left of every alignment in progress
*         to FAST_ALIGN_TIME. A NAV alignment still needs the present position (FROM/TO) and an aircraft at rest;
*         an IR not switched on yet is not affected.
*
* The captain's displays use ADR 1 / IR 1, the first officer's ADR 2 / IR 2; the AIR DATA
* and ATT HDG switching selectors put ADR 3 / IR 3 on one side instead (CAPT 3 / F/O 3).
* A side without a working source loses it through X-Plane's failures (rel_adc_comp(_2),
* rel_g_arthorz(_2)), which this script owns. The control laws (A333.fctl), the ECAM
* (A333.ecam_fws), the lights (A333.annunciators) and the PFD flags read the results.
*****************************************************************************************
--]]

--*************************************************************************************--
--** 				               FIND X-PLANE DATAREFS              			     **--
--*************************************************************************************--

simDR_adirs_ac_ess_volts		= find_dataref("sim/cockpit2/electrical/bus_volts[3]")
simDR_adirs_ac2_volts			= find_dataref("sim/cockpit2/electrical/bus_volts[1]")
simDR_adirs_battery_on			= find_dataref("sim/cockpit2/electrical/battery_on")
simDR_adirs_latitude			= find_dataref("sim/flightmodel/position/latitude")
simDR_adirs_on_ground			= find_dataref("sim/flightmodel/failures/onground_any")
simDR_adirs_groundspeed			= find_dataref("sim/flightmodel/position/groundspeed")
simDR_adirs_cdu = {
	t1 = find_dataref("sim/cockpit2/radios/indicators/fms_cdu1_text_line0"),
	h1 = find_dataref("sim/cockpit2/radios/indicators/fms_cdu1_text_line1"),
	v1 = find_dataref("sim/cockpit2/radios/indicators/fms_cdu1_text_line2"),
	t2 = find_dataref("sim/cockpit2/radios/indicators/fms_cdu2_text_line0"),
	h2 = find_dataref("sim/cockpit2/radios/indicators/fms_cdu2_text_line1"),
	v2 = find_dataref("sim/cockpit2/radios/indicators/fms_cdu2_text_line2"),
}

simDR_adirs_fail_capt_att		= find_dataref("sim/operation/failures/rel_g_arthorz")
simDR_adirs_fail_fo_att			= find_dataref("sim/operation/failures/rel_g_arthorz_2")
simDR_adirs_fail_capt_adc		= find_dataref("sim/operation/failures/rel_adc_comp")
simDR_adirs_fail_fo_adc			= find_dataref("sim/operation/failures/rel_adc_comp_2")

-- pushbuttons and selectors (A333.switches): status 1 = ON; knob 0 OFF, 1 NAV, 2 ATT
A333_adirs_in = {
	ir1 = find_dataref("laminar/A333/adirs/ir1_status"),
	ir2 = find_dataref("laminar/A333/adirs/ir2_status"),
	ir3 = find_dataref("laminar/A333/adirs/ir3_status"),
	adr1 = find_dataref("laminar/A333/adirs/adr1_status"),
	adr2 = find_dataref("laminar/A333/adirs/adr2_status"),
	adr3 = find_dataref("laminar/A333/adirs/adr3_status"),
	knob1 = find_dataref("laminar/A333/buttons/adirs/ir1_knob_pos"),
	knob2 = find_dataref("laminar/A333/buttons/adirs/ir2_knob_pos"),
	knob3 = find_dataref("laminar/A333/buttons/adirs/ir3_knob_pos"),
}

--*************************************************************************************--
--** 				              CREATE CUSTOM DATAREFS              			     **--
--*************************************************************************************--

-- switching selectors: -1 CAPT 3, 0 NORM, 1 F/O 3
A333DR_switching_att_hdg		= create_dataref("laminar/A333/switching/att_hdg", "number")
A333DR_switching_air_data		= create_dataref("laminar/A333/switching/air_data", "number")
-- EIS DMC (-1 CAPT 3, 0 NORM, 1 F/O 3; the DMCs do not fail here) and ECAM/ND XFR (-1 CAPT, 0 NORM, 1 F/O:
-- the SD on that side's ND, cockpit_3d/a320_cockpit.obj)
A333DR_switching_eis_dmc		= create_dataref("laminar/A333/switching/eis_dmc", "number")
A333DR_switching_ecam_nd		= create_dataref("laminar/A333/switching/ecam_nd", "number")

-- per ADIRU n: irN_ok / adrN_ok (1 = output valid), irN_aligning, irN_align_left (s),
-- irN_fault / adrN_fault (FAULT light: the ADIRU is selected on but has no power),
-- irN_lost / adrN_lost (ECAM NAV ... FAULT: the output is lost while the ADIRU is selected
-- on, or in flight; an IR that is aligning is not lost)
A333_adirs_out = {}
for n = 1, 3 do
	for _, name in ipairs({"ir_ok", "adr_ok", "ir_aligning", "ir_align_left", "ir_fault", "adr_fault", "ir_lost", "adr_lost", "ir_align_lt"}) do
		local dr = name:gsub("_", tostring(n) .. "_", 1)
		A333_adirs_out[name .. n] = create_dataref("laminar/A333/adirs/" .. dr, "number")
	end
end
-- irN_align_lt: ALIGN light, 0 off, 1 steady (aligning), 2 flashing (alignment fault)
A333DR_adirs_position_entered	= create_dataref("laminar/A333/adirs/position_entered", "number")
A333DR_adirs_on_bat				= create_dataref("laminar/A333/adirs/on_bat", "number")
A333DR_adirs_adr_count			= create_dataref("laminar/A333/adirs/adr_count", "number")
A333DR_adirs_ir_count			= create_dataref("laminar/A333/adirs/ir_count", "number")
A333DR_adirs_align_minutes		= create_dataref("laminar/A333/adirs/align_minutes", "number")	-- longest alignment left, minutes rounded up; -1 none
-- what each side's displays get (PFD flags)
A333DR_adirs_capt_att			= create_dataref("laminar/A333/adirs/capt_att_ok", "number")
A333DR_adirs_fo_att				= create_dataref("laminar/A333/adirs/fo_att_ok", "number")
A333DR_adirs_capt_adr			= create_dataref("laminar/A333/adirs/capt_adr_ok", "number")
A333DR_adirs_fo_adr				= create_dataref("laminar/A333/adirs/fo_adr_ok", "number")

--*************************************************************************************--
--** 				                SWITCHING COMMANDS                			     **--
--*************************************************************************************--

local function step(value, dir)
	return math.max(-1, math.min(1, value + dir))
end

function A333_att_hdg_left_CMDhandler(phase, duration)
	if phase == 0 then A333DR_switching_att_hdg = step(A333DR_switching_att_hdg, -1) end
end
function A333_att_hdg_right_CMDhandler(phase, duration)
	if phase == 0 then A333DR_switching_att_hdg = step(A333DR_switching_att_hdg, 1) end
end
function A333_air_data_left_CMDhandler(phase, duration)
	if phase == 0 then A333DR_switching_air_data = step(A333DR_switching_air_data, -1) end
end
function A333_air_data_right_CMDhandler(phase, duration)
	if phase == 0 then A333DR_switching_air_data = step(A333DR_switching_air_data, 1) end
end

function A333_eis_dmc_left_CMDhandler(phase, duration)
	if phase == 0 then A333DR_switching_eis_dmc = math.max(-1, A333DR_switching_eis_dmc - 1) end
end
function A333_eis_dmc_right_CMDhandler(phase, duration)
	if phase == 0 then A333DR_switching_eis_dmc = math.min(1, A333DR_switching_eis_dmc + 1) end
end
function A333_ecam_nd_left_CMDhandler(phase, duration)
	if phase == 0 then A333DR_switching_ecam_nd = math.max(-1, A333DR_switching_ecam_nd - 1) end
end
function A333_ecam_nd_right_CMDhandler(phase, duration)
	if phase == 0 then A333DR_switching_ecam_nd = math.min(1, A333DR_switching_ecam_nd + 1) end
end
A333CMD_eis_dmc_left	= create_command("laminar/A333/knobs/switching/eis_dmc_left", "EIS DMC switching: towards CAPT 3", A333_eis_dmc_left_CMDhandler)
A333CMD_eis_dmc_right	= create_command("laminar/A333/knobs/switching/eis_dmc_right", "EIS DMC switching: towards F/O 3", A333_eis_dmc_right_CMDhandler)
A333CMD_ecam_nd_left	= create_command("laminar/A333/knobs/switching/ecam_nd_left", "ECAM/ND XFR: towards CAPT", A333_ecam_nd_left_CMDhandler)
A333CMD_ecam_nd_right	= create_command("laminar/A333/knobs/switching/ecam_nd_right", "ECAM/ND XFR: towards F/O", A333_ecam_nd_right_CMDhandler)
A333CMD_att_hdg_left	= create_command("laminar/A333/knobs/switching/att_hdg_left", "ATT HDG switching: towards CAPT 3", A333_att_hdg_left_CMDhandler)
A333CMD_att_hdg_right	= create_command("laminar/A333/knobs/switching/att_hdg_right", "ATT HDG switching: towards F/O 3", A333_att_hdg_right_CMDhandler)
A333CMD_air_data_left	= create_command("laminar/A333/knobs/switching/air_data_left", "AIR DATA switching: towards CAPT 3", A333_air_data_left_CMDhandler)
A333CMD_air_data_right	= create_command("laminar/A333/knobs/switching/air_data_right", "AIR DATA switching: towards F/O 3", A333_air_data_right_CMDhandler)

--*************************************************************************************--
--** 				                     LOGIC                        			     **--
--*************************************************************************************--

local ATT_ALIGN_TIME = 20
local FAST_ALIGN_TIME = 3					-- s, what is left of an alignment after FAST ALIGN
local NO_POSITION_TIME = 600
local ALIGN_MAX_GS = 1.0						-- m/s, about 2 kt
local BAT_TEST_TIME = 5
local ADIRU2_BAT_TIME = 300
local FAILED = 6
-- an ADIRU that is on within this time after loading (a flight started with engines
-- running) starts aligned
local startup_left = 3

-- per ADIRU state
local unit = {}
for n = 1, 3 do
	unit[n] = {on = false, aligned = false, align_left = 0, mode = 0, bat_test = 0, bat_time = 0, elapsed = 0, moved = false}
end

-- FAST ALIGN: what is left of every alignment in progress becomes FAST_ALIGN_TIME
function A320_adirs_fast_align_CMDhandler(phase, duration)
	if phase ~= 0 then return end
	for n = 1, 3 do
		local u = unit[n]
		if u.on and not u.aligned then u.align_left = math.min(u.align_left, FAST_ALIGN_TIME) end
	end
end
A320CMD_adirs_fast_align = create_command("laminar/A333/adirs/fast_align", "IRS fast alignment (not on the A320): the aligning IRs finish in a few seconds", A320_adirs_fast_align_CMDhandler)

local function nav_align_time()
	local lat = math.min(60, math.abs(simDR_adirs_latitude))
	return 300 + 300 * lat / 60
end

-- present position: FROM/TO entered on an MCDU INIT page (four letters / four letters)
local function cdu_position(t, h, v)
	t, h, v = tostring(t), tostring(h), tostring(v)
	return string.find(t, "INIT", 1, true) ~= nil and string.find(h, "FROM/TO", 1, true) ~= nil
		and string.find(v, "%u%u%u%u/%u%u%u%u") ~= nil
end

local function fail(ok)
	return ok and 0 or FAILED
end

function A333_adirs()
	local ac = {simDR_adirs_ac_ess_volts > 100, simDR_adirs_ac2_volts > 100, simDR_adirs_ac_ess_volts > 100}
	local bat = simDR_adirs_battery_on[0] == 1 or simDR_adirs_battery_on[1] == 1
	local on_ground = simDR_adirs_on_ground == 1
	local on_bat, longest = false, -1
	local adr_count, ir_count = 0, 0
	local ir_ok, adr_ok = {}, {}
	local any_on = false

	if A333DR_adirs_position_entered == 0 and (cdu_position(simDR_adirs_cdu.t1, simDR_adirs_cdu.h1, simDR_adirs_cdu.v1)
		or cdu_position(simDR_adirs_cdu.t2, simDR_adirs_cdu.h2, simDR_adirs_cdu.v2)) then
		A333DR_adirs_position_entered = 1
	end

	for n = 1, 3 do
		local u = unit[n]
		local knob = A333_adirs_in["knob" .. n]

		-- power: AC, else the battery (ADIRU 2: 5 minutes, on the ground only)
		local powered_ac = ac[n]
		local on_battery = false
		if knob ~= 0 and not powered_ac and bat then
			if n ~= 2 then
				on_battery = true
			elseif on_ground and u.bat_time < ADIRU2_BAT_TIME then
				on_battery = true
				u.bat_time = u.bat_time + SIM_PERIOD
			end
		end
		if powered_ac then u.bat_time = 0 end
		local on = knob ~= 0 and (powered_ac or on_battery)

		if on and not u.on then											-- switched on: start aligning
			u.aligned = startup_left > 0
			if u.aligned then A333DR_adirs_position_entered = 1 end
			u.elapsed = 0
			u.moved = false
			u.align_left = knob == 1 and nav_align_time() or ATT_ALIGN_TIME
			u.mode = knob
			u.bat_test = (bat and not u.aligned) and BAT_TEST_TIME or 0
		elseif not on then
			u.aligned = false
			u.align_left = 0
			u.moved = false
		elseif knob ~= u.mode then
			if knob == 1 and on_ground then								-- ATT -> NAV: realign, on the ground only
				u.aligned = false
				u.align_left = nav_align_time()
				u.elapsed = 0
				u.moved = false
			end
			u.mode = knob
		end
		u.on = on

		local no_position = false
		if on and not u.aligned then
			local nav = knob == 1
			if nav and simDR_adirs_groundspeed > ALIGN_MAX_GS then u.moved = true end
			u.elapsed = u.elapsed + SIM_PERIOD
			if not u.moved then
				u.align_left = math.max(0, u.align_left - SIM_PERIOD)
			end
			local have_position = not nav or A333DR_adirs_position_entered == 1
			if u.align_left <= 0 and have_position and not u.moved then
				u.aligned = true
			end
			no_position = nav and not have_position and u.elapsed > NO_POSITION_TIME
		end
		if on then any_on = true end
		if u.bat_test > 0 then u.bat_test = u.bat_test - SIM_PERIOD end
		if on_battery or u.bat_test > 0 then on_bat = true end

		ir_ok[n] = on and u.aligned and A333_adirs_in["ir" .. n] == 1
		adr_ok[n] = on and A333_adirs_in["adr" .. n] == 1
		local aligning = on and not u.aligned
		if aligning and knob == 1 then
			longest = math.max(longest, math.ceil(u.align_left / 60))
		end
		if ir_ok[n] then ir_count = ir_count + 1 end
		if adr_ok[n] then adr_count = adr_count + 1 end

		A333_adirs_out["ir_ok" .. n] = ir_ok[n] and 1 or 0
		A333_adirs_out["adr_ok" .. n] = adr_ok[n] and 1 or 0
		A333_adirs_out["ir_aligning" .. n] = aligning and 1 or 0
		A333_adirs_out["ir_align_left" .. n] = u.align_left
		A333_adirs_out["ir_align_lt" .. n] = (aligning and (u.moved or no_position)) and 2 or (aligning and 1 or 0)
		-- FAULT: the ADIRU is selected on but the output is lost (not while aligning, not
		-- with the pushbutton OFF, which lights OFF instead)
		A333_adirs_out["ir_fault" .. n] = (knob ~= 0 and A333_adirs_in["ir" .. n] == 1 and not on) and 1 or 0
		A333_adirs_out["adr_fault" .. n] = (knob ~= 0 and A333_adirs_in["adr" .. n] == 1 and not on) and 1 or 0
		local relevant = knob ~= 0 or not on_ground
		A333_adirs_out["ir_lost" .. n] = (relevant and not ir_ok[n] and not aligning) and 1 or 0
		A333_adirs_out["adr_lost" .. n] = (relevant and not adr_ok[n]) and 1 or 0
	end

	if startup_left > 0 then startup_left = startup_left - SIM_PERIOD end
	if not any_on then A333DR_adirs_position_entered = 0 end		-- all ADIRUs off: the position is gone
	A333DR_adirs_on_bat = on_bat and 1 or 0
	A333DR_adirs_adr_count = adr_count
	A333DR_adirs_ir_count = ir_count
	A333DR_adirs_align_minutes = longest

	-- switching: what each side's displays use
	local capt_att = (A333DR_switching_att_hdg == -1) and ir_ok[3] or ir_ok[1]
	local fo_att = (A333DR_switching_att_hdg == 1) and ir_ok[3] or ir_ok[2]
	local capt_adr = (A333DR_switching_air_data == -1) and adr_ok[3] or adr_ok[1]
	local fo_adr = (A333DR_switching_air_data == 1) and adr_ok[3] or adr_ok[2]
	A333DR_adirs_capt_att = capt_att and 1 or 0
	A333DR_adirs_fo_att = fo_att and 1 or 0
	A333DR_adirs_capt_adr = capt_adr and 1 or 0
	A333DR_adirs_fo_adr = fo_adr and 1 or 0

	simDR_adirs_fail_capt_att = fail(capt_att)
	simDR_adirs_fail_fo_att = fail(fo_att)
	simDR_adirs_fail_capt_adc = fail(capt_adr)
	simDR_adirs_fail_fo_adc = fail(fo_adr)
end

--*************************************************************************************--
--** 				                 EVENT CALLBACKS                  			     **--
--*************************************************************************************--

function after_physics()
	if IN_REPLAY == 0 then
		A333_adirs()
	end
end
