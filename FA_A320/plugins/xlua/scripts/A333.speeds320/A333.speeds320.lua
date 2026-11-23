--[[
*****************************************************************************************
* Program Script Name	:	A333.speeds320
*
* A320 characteristic speeds for the PFD speed scale (laminar/A333/PFD/a320/spd, the same
* indices as X-Plane's airspeed_bugs: 3 F, 4 S, 5 green dot, 7 VLS, 8 alpha prot, 9 alpha
* max; -1 where the speed is not shown). X-Plane computes them from its flight model, which
* gave about 20-40 kt too low (at 68.6 t, CONF 1+F: VLS 108, alpha max 97 kt).
* An own approximation from 1 g stall speeds (VS1g) at 60 t per configuration, scaled with
* sqrt(weight / 60 t):
*   CONF 0 138 kt, CONF 1 (slats) 130, 1+F 114, 2 109, 3 102.4, FULL 98.4 kt.
*   VLS = 1.23 VS1g (1.13 VS1g from the take-off until the first configuration change),
*   alpha prot = 1.10 VS1g, alpha max = 1.03 VS1g, S = 1.23 VS1g CONF 0, F = 1.18 VS1g
*   CONF 1+F, green dot = 2 x weight (t) + 85 kt, +1 kt per 1 000 ft above FL200.
* The configuration follows the flap / slat surfaces (the lever request selects S / F as
* before on the PFD).
* Weight: VLS, F, S and green dot from the FMGC gross weight (the MCDU's ZFW + fuel on board,
* X-Plane's fms_gross_weight; the real mass without one), as on the A320, so a wrong ZFW gives
* wrong speeds; alpha prot / max from the real mass. laminar/A333/fmgc/gw_kg: that GW (the SD).
* VAPP (laminar/A333/fmgc/vapp): VLS of the landing configuration + 5 kt (FULL; CONF 3 with the GPWS
* LDG FLAP 3 pushbutton ON), the MCDU PERF APPR default without a wind correction.
*****************************************************************************************
--]]

simDR_s320_mass			= find_dataref("sim/flightmodel/weight/m_total")
simDR_s320_fms_gw		= find_dataref("sim/cockpit2/radios/indicators/fms_gross_weight")
simDR_s320_m_max			= find_dataref("sim/aircraft/weight/acf_m_max")
S320_gw					= create_dataref("laminar/A333/fmgc/gw_kg", "number")
S320_vapp				= create_dataref("laminar/A333/fmgc/vapp", "number")
A333DR_s320_ldg3		= find_dataref("laminar/A333/buttons/gpws/ldg_flap3_status")
simDR_s320_handle		= find_dataref("sim/flightmodel2/controls/flap_handle_deploy_ratio")
simDR_s320_flap			= find_dataref("sim/flightmodel2/controls/flap1_deploy_ratio")
simDR_s320_ground		= find_dataref("sim/flightmodel/failures/onground_any")
simDR_s320_alt			= find_dataref("sim/flightmodel2/position/pressure_altitude")

S320_spd = create_dataref("laminar/A333/PFD/a320/spd", "array[10]")

local VS60 = {[0] = 138, [1] = 109, [2] = 102.4, [3] = 98.4}		-- handle 0 / 0.5 / 0.75 / 1.0
local VS60_CONF1, VS60_CONF1F = 130, 114
local st = {to_conf = true, last_handle = 0}

local function vs1g(handle, flaps_out)
	local h = math.max(0, math.min(1, handle))
	local pts = {{0, VS60[0]}, {0.25, flaps_out and VS60_CONF1F or VS60_CONF1}, {0.5, VS60[1]}, {0.75, VS60[2]}, {1, VS60[3]}}
	for k = 2, #pts do
		if h <= pts[k][1] then
			local a, b = pts[k - 1], pts[k]
			return a[2] + (b[2] - a[2]) * (h - a[1]) / (b[1] - a[1])
		end
	end
	return VS60[3]
end

function A320_speeds320_run()
	local w_real = math.max(35000, simDR_s320_mass)
	-- the FMGC GW; X-Plane's Airbus MCDU only takes an A330 ZFW (about 129 .. 242 t, built into X-Plane), so a GW
	-- that is not an A320 one (above the maximum mass + 5 %) is ignored and the real mass used instead
	local fms_ok = simDR_s320_fms_gw >= 35000 and simDR_s320_fms_gw <= math.max(79000, simDR_s320_m_max) * 1.05
	local w = fms_ok and simDR_s320_fms_gw or w_real
	S320_gw = w
	local k = math.sqrt(w / 60000)
	local k_real = math.sqrt(w_real / 60000)
	local handle = simDR_s320_handle
	local flaps_out = simDR_s320_flap > 0.01
	local vs = vs1g(handle, flaps_out) * k

	-- take-off VLS factor until the configuration first changes after lift-off
	if simDR_s320_ground == 1 then
		st.to_conf = true
	elseif math.abs(handle - st.last_handle) > 0.02 then
		st.to_conf = false
	end
	if simDR_s320_ground == 1 then st.last_handle = handle end

	for i = 0, 9 do S320_spd[i] = -1 end
	S320_spd[7] = vs * (st.to_conf and 1.13 or 1.23)
	local vs_real = vs1g(handle, flaps_out) * k_real
	S320_spd[8] = vs_real * 1.10
	S320_spd[9] = vs_real * 1.03
	S320_spd[4] = 1.23 * VS60[0] * k
	S320_spd[3] = 1.18 * VS60_CONF1F * k
	S320_spd[5] = 2 * w / 1000 + 85 + math.max(0, (simDR_s320_alt - 20000) / 1000)
	S320_vapp = 1.23 * (A333DR_s320_ldg3 == 1 and VS60[2] or VS60[3]) * k + 5
end

function after_physics()
	A320_speeds320_run()
end
