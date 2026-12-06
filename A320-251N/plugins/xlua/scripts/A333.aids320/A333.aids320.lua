--[[
*****************************************************************************************
* Program Script Name	:	A333.aids320
*
* The AIDS PRINT and DFDR EVENT pushbuttons (pedestal, F/O's lighting panel, behind ACP 2):
*  - AIDS PRINT: the Aircraft Integrated Data System prints its flight phase dependent report on the cockpit
*    printer. The model has no printer, so the report goes to a text file, X-Plane's Output folder
*    ("A320 AIDS <date> <time>.txt"): ENGINE START, TAKE-OFF, CRUISE PERFORMANCE, APPROACH / LANDING or ENGINE
*    SHUTDOWN report by the flight phase (laminar/A333/data/flight_phase), with the time, position, altitude, speeds,
*    weight, fuel, air data and both engines (N1, N2, EGT, FF, oil). Needs power (the printer: AC or DC bus).
*  - DFDR EVENT: an event mark on the flight data recorder while it records (laminar/A333/rcdr/energized): a line
*    with the time and the main parameters in "Output/A320 DFDR events.txt" and in X-Plane's Log.txt;
*    laminar/A333/rcdr/dfdr_events counts them.
* Both go in while pressed (<name>_pos, FDButtons.obj) and click (a320.snd); their click areas are in cockpit_3d/a320_cockpit.obj.
*****************************************************************************************
--]]

simDR_aids_zulu			= find_dataref("sim/time/zulu_time_sec")
simDR_aids_day			= find_dataref("sim/time/local_date_days")
simDR_aids_lat			= find_dataref("sim/flightmodel/position/latitude")
simDR_aids_lon			= find_dataref("sim/flightmodel/position/longitude")
simDR_aids_alt			= find_dataref("sim/cockpit2/gauges/indicators/altitude_ft_pilot")
simDR_aids_vs			= find_dataref("sim/cockpit2/gauges/indicators/vvi_fpm_pilot")
simDR_aids_ias			= find_dataref("sim/cockpit2/gauges/indicators/airspeed_kts_pilot")
simDR_aids_mach			= find_dataref("sim/cockpit2/gauges/indicators/mach_pilot")
simDR_aids_hdg			= find_dataref("sim/cockpit2/gauges/indicators/heading_AHARS_deg_mag_pilot")
simDR_aids_gw			= find_dataref("sim/flightmodel/weight/m_total")
simDR_aids_fob			= find_dataref("sim/flightmodel/weight/m_fuel_total")
simDR_aids_sat			= find_dataref("sim/cockpit2/temperature/outside_air_temp_degc")
simDR_aids_tat			= find_dataref("sim/cockpit2/temperature/outside_air_LE_temp_degc")
simDR_aids_wind_dir		= find_dataref("sim/cockpit2/gauges/indicators/wind_heading_deg_mag")
simDR_aids_wind_kt		= find_dataref("sim/cockpit2/gauges/indicators/wind_speed_kts")
simDR_aids_n1			= find_dataref("sim/flightmodel2/engines/N1_percent")
simDR_aids_n2			= find_dataref("sim/flightmodel2/engines/N2_percent")
simDR_aids_egt			= find_dataref("sim/cockpit2/engine/indicators/EGT_deg_C")
simDR_aids_ff			= find_dataref("sim/cockpit2/engine/indicators/fuel_flow_kg_sec")
simDR_aids_oil_p		= find_dataref("sim/cockpit2/engine/indicators/oil_pressure_psi")
simDR_aids_oil_t		= find_dataref("sim/cockpit2/engine/indicators/oil_temperature_deg_C")
simDR_aids_bus			= find_dataref("sim/cockpit2/electrical/bus_volts")
A320DR_aids_phase		= find_dataref("laminar/A333/data/flight_phase")
A320DR_aids_rcdr		= find_dataref("laminar/A333/rcdr/energized")

AIDS_print_pos			= create_dataref("laminar/A333/buttons/aids_print_pos", "number")
AIDS_dfdr_event_pos		= create_dataref("laminar/A333/buttons/dfdr_event_pos", "number")
AIDS_dfdr_events		= create_dataref("laminar/A333/rcdr/dfdr_events", "number")

local OUT = "Output/"

local function hms(t)
	t = math.floor(t) % 86400
	return string.format("%02d:%02d:%02d", math.floor(t / 3600), math.floor(t / 60) % 60, t % 60)
end

local function latlon()
	local function f(v, p, n)
		local h = v >= 0 and p or n
		v = math.abs(v)
		return string.format("%s%02d%05.2f", h, math.floor(v), (v - math.floor(v)) * 60)
	end
	return f(simDR_aids_lat, "N", "S") .. " " .. f(simDR_aids_lon, "E", "W")
end

local PHASES = {
	[1] = "ENGINE START", [2] = "ENGINE START", [3] = "TAKE-OFF", [4] = "TAKE-OFF", [5] = "TAKE-OFF",
	[6] = "CRUISE PERFORMANCE", [7] = "APPROACH / LANDING", [8] = "APPROACH / LANDING", [9] = "APPROACH / LANDING",
	[10] = "ENGINE SHUTDOWN",
}

local function powered()
	for i = 0, 5 do
		if simDR_aids_bus[i] > 20 then return true end
	end
	return false
end

local function report_lines()
	local ph = math.floor(A320DR_aids_phase + 0.5)
	local L = {}
	local function add(...) L[#L + 1] = string.format(...) end
	add("A320 AIDS - %s REPORT", PHASES[ph] or "STATUS")
	add("--------------------------------------------")
	add("DATE DAY %03d   UTC %s   FLIGHT PHASE %d", simDR_aids_day + 1, hms(simDR_aids_zulu), ph)
	add("POS %s", latlon())
	add("ALT %6d FT   V/S %6d FT/MIN   HDG %03d", math.floor(simDR_aids_alt + 0.5), math.floor(simDR_aids_vs + 0.5), math.floor(simDR_aids_hdg + 0.5) % 360)
	add("IAS %4d KT    MACH .%03d", math.floor(simDR_aids_ias + 0.5), math.floor(simDR_aids_mach * 1000 + 0.5))
	add("SAT %5.1f C   TAT %5.1f C   WIND %03d/%03d KT", simDR_aids_sat, simDR_aids_tat, math.floor(simDR_aids_wind_dir + 0.5) % 360, math.floor(simDR_aids_wind_kt + 0.5))
	add("GW %6d KG   FOB %6d KG", math.floor(simDR_aids_gw + 0.5), math.floor(simDR_aids_fob + 0.5))
	add("--------------------------------------------")
	add("ENGINE            1          2")
	add("N1   %%       %6.1f     %6.1f", simDR_aids_n1[0], simDR_aids_n1[1])
	add("N2   %%       %6.1f     %6.1f", simDR_aids_n2[0], simDR_aids_n2[1])
	add("EGT  C       %6d     %6d", math.floor(simDR_aids_egt[0] + 0.5), math.floor(simDR_aids_egt[1] + 0.5))
	add("FF   KG/H    %6d     %6d", math.floor(simDR_aids_ff[0] * 3600 + 0.5), math.floor(simDR_aids_ff[1] * 3600 + 0.5))
	add("OIL  PSI     %6d     %6d", math.floor(simDR_aids_oil_p[0] + 0.5), math.floor(simDR_aids_oil_p[1] + 0.5))
	add("OIL  C       %6d     %6d", math.floor(simDR_aids_oil_t[0] + 0.5), math.floor(simDR_aids_oil_t[1] + 0.5))
	add("--------------------------------------------")
	return L
end

local function aids_print()
	if not powered() then return end
	local stamp = os.date("!%Y-%m-%d %H%M%S")
	local name = OUT .. "A320 AIDS " .. stamp .. ".txt"
	local f = io.open(name, "w")
	if not f then
		print("A320 AIDS PRINT: cannot write " .. name)
		return
	end
	f:write(table.concat(report_lines(), "\n") .. "\n")
	f:close()
	print("A320 AIDS PRINT: report printed to " .. name)
end

local function dfdr_event()
	if A320DR_aids_rcdr ~= 1 then return end		-- the DFDR is not recording
	AIDS_dfdr_events = AIDS_dfdr_events + 1
	local line = string.format("DFDR EVENT %d  UTC %s  phase %d  %s  ALT %d FT  IAS %d KT  HDG %03d  GW %d KG",
		AIDS_dfdr_events, hms(simDR_aids_zulu), math.floor(A320DR_aids_phase + 0.5), latlon(), math.floor(simDR_aids_alt + 0.5),
		math.floor(simDR_aids_ias + 0.5), math.floor(simDR_aids_hdg + 0.5) % 360, math.floor(simDR_aids_gw + 0.5))
	local f = io.open(OUT .. "A320 DFDR events.txt", "a")
	if f then
		f:write(os.date("!%Y-%m-%d ") .. line .. "\n")
		f:close()
	end
	print("A320 " .. line)
end

-- (XLua writes a dataref only through its global: one handler each)
function AIDS_print_handler(phase, duration)
	if phase == 0 then
		AIDS_print_pos = 1
		aids_print()
	elseif phase == 2 then
		AIDS_print_pos = 0
	end
end

function AIDS_dfdr_event_handler(phase, duration)
	if phase == 0 then
		AIDS_dfdr_event_pos = 1
		dfdr_event()
	elseif phase == 2 then
		AIDS_dfdr_event_pos = 0
	end
end

AIDS_print_cmd		= create_command("laminar/A333/buttons/aids_print", "AIDS PRINT pushbutton", AIDS_print_handler)
AIDS_dfdr_event_cmd	= create_command("laminar/A333/buttons/dfdr_event", "DFDR EVENT pushbutton", AIDS_dfdr_event_handler)

function flight_start()
	AIDS_print_pos, AIDS_dfdr_event_pos = 0, 0
end
