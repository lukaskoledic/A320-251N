--[[
*****************************************************************************************
* Program Script Name	:	A333.fadec320
*
* LEAP-1A26 N1 thrust limits for the FADEC (X-Plane's ENGN_fadec_targets are N1 % with the
* acf FADEC parameter N1; A333.systems hands them over by detent and takeoff / flex mode).
* An own approximation, not copied from any other aircraft: the limits are corrected N1
* (CN1) values, flat up to a corner temperature and falling above it; N1 = CN1 x sqrt(theta)
* with theta the total temperature ratio. Anchor: the LEAP-1A FCOM example, TOGA 83.1 % N1 at
* 0 ft and 10 °C (CN1 83.8 at sea level), flat rated to ISA + 29 °C; the CN1 limits rise
* with altitude as the air gets thinner (TOGA about 95.5 at 10 000 ft).
*   TO / GA (GA about 2.5 % above TO, at M 0.23), FLX: the TO limit at the flex temperature
*   (at most 25 % below TOGA thrust, about 8 % N1), MCT, CLB (at the current Mach).
*   Bleed: packs -0.5 %, engine anti-ice -0.7 %, wing anti-ice -0.7 %.
* laminar/A333/engine/n1_limit_to / _ga / _flex / _mc / _clb (N1 %); laminar/A333/ecam/n1_tla
* (the N1 the thrust levers command, the cyan mark on the E/WD N1 dials).
*****************************************************************************************
--]]

simDR_f320_oat			= find_dataref("sim/cockpit2/temperature/outside_air_temp_degc")
simDR_f320_alt			= find_dataref("sim/flightmodel2/position/pressure_altitude")
simDR_f320_mach			= find_dataref("sim/flightmodel/misc/machno")
simDR_f320_flex			= find_dataref("sim/flightmodel/engine/ENGN_assumed_temp")
simDR_f320_nai			= find_dataref("sim/cockpit2/ice/cowling_thermal_anti_ice_per_engine")
A333DR_f320_wai			= find_dataref("laminar/A333/anti_ice/wing_on")
A333DR_f320_pack_v		= find_dataref("laminar/A333/ecam/bleed320/pack_v")

F320_n1_to		= create_dataref("laminar/A333/engine/n1_limit_to", "number")
F320_n1_ga		= create_dataref("laminar/A333/engine/n1_limit_ga", "number")
F320_n1_flex	= create_dataref("laminar/A333/engine/n1_limit_flex", "number")
F320_n1_mc		= create_dataref("laminar/A333/engine/n1_limit_mc", "number")
F320_n1_clb		= create_dataref("laminar/A333/engine/n1_limit_clb", "number")
F320_n1_tla		= create_dataref("laminar/A333/ecam/n1_tla", "array[2]")
simDR_f320_throttle		= find_dataref("sim/cockpit2/engine/actuators/throttle_ratio")
simDR_f320_running		= find_dataref("sim/flightmodel/engine/ENGN_running")
simDR_f320_n1			= find_dataref("sim/cockpit2/engine/indicators/N1_percent")
simDR_f320_targets		= find_dataref("sim/flightmodel/engine/ENGN_fadec_targets")
F320_idle = {20, 20}
F320_idle_last = {0, 0}			-- the N1 last frame (the idle is learnt only once it has settled)
F320_idle_time = {0, 0}			-- how long the lever has been at the idle stop
simDR_f320_period		= find_dataref("sim/operation/misc/frame_rate_period")

local function clamp(v, a, b) return math.max(a, math.min(b, v)) end

-- corrected N1 limit: flat value up to the corner temperature, then 'slope' % per °C less
local function cn1(flat, corner, slope, temp)
	if temp <= corner then return flat end
	return flat - slope * (temp - corner)
end

local function sqrt_theta(temp_c, mach)
	return math.sqrt((temp_c + 273.15) * (1 + 0.2 * mach * mach) / 288.15)
end

function A320_fadec320_run()
	local alt = clamp(simDR_f320_alt, -2000, 41000)
	local kft = alt / 1000
	local oat = simDR_f320_oat
	local mach = simDR_f320_mach
	local isa = 15 - 1.98 * math.min(kft, 36.09)
	local pv1, pv2 = A333DR_f320_pack_v[0], A333DR_f320_pack_v[1]
	local packs = (pv1 == 1 or pv1 == 3 or pv2 == 1 or pv2 == 3) and 1 or 0
	local nai = (simDR_f320_nai[0] == 1 or simDR_f320_nai[1] == 1) and 1 or 0
	local wai = A333DR_f320_wai >= 0.5 and 1 or 0
	local bleed = -0.5 * packs - 0.7 * nai - 0.7 * wai

	-- take-off: flat rated to ISA + 29 °C (44 °C at sea level), 0.27 % CN1 per °C above
	local to_flat = clamp(83.8 + 1.2 * kft, 81.5, 95.5)
	local to_corner = math.max(isa + 29, 5)
	local to = cn1(to_flat, to_corner, 0.27, oat) * sqrt_theta(oat, 0) + bleed
	F320_n1_to = to
	F320_n1_ga = cn1(to_flat + 2.5, to_corner, 0.27, oat) * sqrt_theta(oat, 0.23) + bleed

	-- flex: the take-off limit at the assumed temperature (N1 scaled with the real OAT)
	local flex = simDR_f320_flex[0]
	if flex > oat then
		local f = cn1(to_flat, to_corner, 0.27, math.max(flex, to_corner)) * sqrt_theta(oat, 0) + bleed
		F320_n1_flex = clamp(f, to - 8, to)
	else
		F320_n1_flex = to
	end

	-- max continuous: about ISA + 12 °C flat, rising with altitude to 20 000 ft
	local mct_flat = clamp(82.5 + 0.85 * kft, 81, 99)
	F320_n1_mc = cn1(mct_flat, isa + 12, 0.30, oat) * sqrt_theta(oat, mach) + bleed

	-- climb: about ISA + 5 °C flat, rising with altitude
	local clb_flat = clamp(81.5 + 0.42 * kft, 80, 96)
	F320_n1_clb = math.min(cn1(clb_flat, isa + 5, 0.30, oat) * sqrt_theta(oat, mach) + bleed, F320_n1_mc)

	-- thrust lever position on the E/WD N1 dial: the N1 the lever commands (acf FADEC detents
	-- CL 0.53, FLX/MCT 0.76, TOGA 1.0; idle: the engine's own idle N1, learned at idle)
	for i = 0, 1 do
		local tla = simDR_f320_throttle[i]
		-- idle: learnt at the idle stop, only after 8 s there with N1 settled (changing less than 0.2 %/s); until then the
		-- idle learnt before. (Learning at once took the N1 of the thrust the lever was just brought back from, as the
		-- engine had not started to spool down yet: the mark jumped back to the needle and stayed there.)
		local n1 = simDR_f320_n1[i]
		local dt = math.max(simDR_f320_period, 0.001)
		local rate = math.abs(n1 - F320_idle_last[i + 1]) / dt
		F320_idle_last[i + 1] = n1
		if tla < 0.005 and simDR_f320_running[i] == 1 then
			F320_idle_time[i + 1] = F320_idle_time[i + 1] + dt
			if F320_idle_time[i + 1] > 8 and rate < 0.2 then F320_idle[i + 1] = n1 end
		else
			F320_idle_time[i + 1] = 0
		end
		local idle = F320_idle[i + 1]
		local mct = simDR_f320_targets[1]
		local n
		if tla <= 0.53 then n = idle + (F320_n1_clb - idle) * tla / 0.53
		elseif tla <= 0.76 then n = F320_n1_clb + (mct - F320_n1_clb) * (tla - 0.53) / 0.23
		else n = mct + (simDR_f320_targets[0] - mct) * (tla - 0.76) / 0.24 end
		F320_n1_tla[i] = n
	end
end

function after_physics()
	A320_fadec320_run()
end
