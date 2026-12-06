--[[
*****************************************************************************************
* Program Script Name	:	A333.ilcp320
*
* The A320's instrument lighting control panels (main panel, outboard of each PFD), one per pilot:
*  - PFD knob (OFF / BRT): the PFD display unit's brightness; OFF switches the PFD DU off and the PFD image goes
*    automatically to the ND DU (the ND image is then lost; PFD/ND XFR brings it back there). A failed PFD DU
*    (X-Plane's PFD screen failures: rel_g_pfd captain, rel_g_pfd2 F/O) does the same: the PFD goes to the ND DU;
*  - ND inner knob (OFF / BRT): the ND DU's brightness (the ND symbols); OFF switches the ND DU off;
*  - ND outer knob: the brightness of the ND's weather radar / terrain image (the EFIS base map, X-Plane's
*    rheostat [20] / [21]), as a part of the ND's;
*  - PFD/ND XFR pushbutton: exchanges the PFD and ND images between the two DUs (each push);
*  - LOUD SPEAKER knob: laminar/A333/ilcp/<side>_loud (0 OFF .. 1 MAX): that side's radio volumes (A333.switches: the ACP
*    volumes times it; not the aural alerts);
*  - CONSOLE/FLOOR toggle (BRT / DIM / OFF): the side console and floor lights (objects/ConsoleLights.obj, X-Plane's
*    generic lights [10] / [13], which the switch sets: BRT 1, DIM 0.5, OFF 0); FOOT WARMER (ON / OFF): the switch only (the A333.switches commands and datarefs).
* The knobs are laminar/A333/ilcp/<side>_pfd_knob, _nd_knob, _nd_outer, _loud (0 .. 1, writable: their drag / wheel
* areas in cockpit_3d/a320_cockpit.obj write them). The images' brightness goes to X-Plane's display rheostats as the brightness of the
* DU each is on: PFD [0] / [5], ND [1] / [4] (an SD on the ND DU through ECAM/ND XFR takes the ND DU's: A333.lighting).
* What each DU shows: laminar/A333/ilcp/<side>_pfd_du, _nd_du (0 off, 1 its own image, 2 the other one): cockpit_3d/a320_cockpit.obj
* covers a DU that is off and lays the other image over one that shows it.
*****************************************************************************************
--]]

local P = "laminar/A333/ilcp/"

simDR_ilcp_rheo				= find_dataref("sim/cockpit2/switches/instrument_brightness_ratio")

function ILCP_knob_written() end		-- writable: the knobs' drag / wheel areas write them

ILCP_capt_pfd_knob	= create_dataref(P .. "capt_pfd_knob", "number", ILCP_knob_written)
ILCP_capt_nd_knob	= create_dataref(P .. "capt_nd_knob", "number", ILCP_knob_written)
ILCP_fo_pfd_knob	= create_dataref(P .. "fo_pfd_knob", "number", ILCP_knob_written)
ILCP_fo_nd_knob		= create_dataref(P .. "fo_nd_knob", "number", ILCP_knob_written)
ILCP_capt_nd_outer	= create_dataref(P .. "capt_nd_outer", "number", ILCP_knob_written)
ILCP_fo_nd_outer	= create_dataref(P .. "fo_nd_outer", "number", ILCP_knob_written)
ILCP_capt_loud		= create_dataref(P .. "capt_loud", "number", ILCP_knob_written)
ILCP_fo_loud		= create_dataref(P .. "fo_loud", "number", ILCP_knob_written)
ILCP_capt_xfr_pos	= create_dataref(P .. "capt_xfr_pos", "number")
ILCP_fo_xfr_pos		= create_dataref(P .. "fo_xfr_pos", "number")
ILCP_capt_xfr		= create_dataref(P .. "capt_xfr", "number")		-- 1: images exchanged by the pushbutton
ILCP_fo_xfr			= create_dataref(P .. "fo_xfr", "number")
ILCP_capt_pfd_du	= create_dataref(P .. "capt_pfd_du", "number")
ILCP_capt_nd_du		= create_dataref(P .. "capt_nd_du", "number")
ILCP_fo_pfd_du		= create_dataref(P .. "fo_pfd_du", "number")
ILCP_fo_nd_du		= create_dataref(P .. "fo_nd_du", "number")

local OFF = 0.02						-- a knob below this is at OFF
simDR_ilcp_fail_pfd1		= find_dataref("sim/operation/failures/rel_g_pfd")		-- 6 = failed
simDR_ilcp_fail_pfd2		= find_dataref("sim/operation/failures/rel_g_pfd2")

-- (XLua writes a dataref only through its global: one handler each)
function ILCP_capt_xfr_handler(phase, duration)
	if phase == 0 then
		ILCP_capt_xfr_pos = 1
		ILCP_capt_xfr = 1 - ILCP_capt_xfr
	elseif phase == 2 then
		ILCP_capt_xfr_pos = 0
	end
end

function ILCP_fo_xfr_handler(phase, duration)
	if phase == 0 then
		ILCP_fo_xfr_pos = 1
		ILCP_fo_xfr = 1 - ILCP_fo_xfr
	elseif phase == 2 then
		ILCP_fo_xfr_pos = 0
	end
end

-- the captain's PFD brightness commands (were A333.lighting's): his PFD knob, 10 % a step
function ILCP_capt_pfd_up_handler(phase, duration)
	if phase == 0 then ILCP_capt_pfd_knob = math.min(1, ILCP_capt_pfd_knob + 0.1) end
end

function ILCP_capt_pfd_dn_handler(phase, duration)
	if phase == 0 then ILCP_capt_pfd_knob = math.max(0, ILCP_capt_pfd_knob - 0.1) end
end

ILCP_capt_xfr_cmd	= create_command(P .. "capt_pfd_nd_xfr", "CAPT PFD/ND XFR pushbutton", ILCP_capt_xfr_handler)
ILCP_fo_xfr_cmd		= create_command(P .. "fo_pfd_nd_xfr", "F/O PFD/ND XFR pushbutton", ILCP_fo_xfr_handler)
ILCP_capt_pfd_up_cmd	= create_command("laminar/A333/buttons/capt_pfd_brightness_up", "Captain PFD Brightness Increase", ILCP_capt_pfd_up_handler)
ILCP_capt_pfd_dn_cmd	= create_command("laminar/A333/buttons/capt_pfd_brightness_dn", "Captain PFD Brightness Decrease", ILCP_capt_pfd_dn_handler)

-- one side: what each DU shows and each image's brightness
local function side(pk, nk, outer, xfr, pfd_failed)
	local pfd_on, nd_on = pk >= OFF and not pfd_failed, nk >= OFF
	local pfd_du, nd_du
	if not pfd_on then
		pfd_du = 0
		nd_du = nd_on and ((xfr == 1) and 1 or 2) or 0		-- automatic transfer: the PFD on the ND DU
	elseif xfr == 1 then
		pfd_du, nd_du = 2, nd_on and 2 or 0
	else
		pfd_du, nd_du = 1, nd_on and 1 or 0
	end
	local pfd_img = (pfd_du == 1 and pk) or (nd_du == 2 and nk) or 0
	local nd_img = (nd_du == 1 and nk) or (pfd_du == 2 and pk) or 0
	return pfd_du, nd_du, pfd_img, nd_img, nd_img * outer
end

-- An image that moves to the other DU stays dark for a moment (0.2 s): the DUs' covers and overlays (cockpit_3d/a320_cockpit.obj) follow
-- a frame after the rheostats, so the PFD at its new brightness flashed on its old, switched-off DU. (Each DU also
-- blanks for a moment when its source changes on the aircraft.)
simDR_ilcp_period			= find_dataref("sim/operation/misc/frame_rate_period")
local HOLD = 0.2
local where = {capt = {-1, -1}, fo = {-1, -1}}		-- the DU each image is on (PFD, ND), last frame
local hold = {capt = {0, 0}, fo = {0, 0}}

local function settle(s, k, du, b)
	if du ~= where[s][k] then
		if where[s][k] >= 0 then hold[s][k] = HOLD end
		where[s][k] = du
	end
	if hold[s][k] > 0 then
		hold[s][k] = math.max(0, hold[s][k] - simDR_ilcp_period)
		return 0
	end
	return b
end

-- the DU an image is on: 0 nowhere, 1 PFD DU, 2 ND DU
local function pfd_at(pfd_du, nd_du) return (pfd_du == 1 and 1) or (nd_du == 2 and 2) or 0 end
local function nd_at(pfd_du, nd_du) return (nd_du == 1 and 2) or (pfd_du == 2 and 1) or 0 end

function after_physics()
	local a, b, c, d, e = side(ILCP_capt_pfd_knob, ILCP_capt_nd_knob, ILCP_capt_nd_outer, ILCP_capt_xfr, simDR_ilcp_fail_pfd1 == 6)
	ILCP_capt_pfd_du, ILCP_capt_nd_du = a, b
	c, d = settle('capt', 1, pfd_at(a, b), c), settle('capt', 2, nd_at(a, b), d)
	simDR_ilcp_rheo[0], simDR_ilcp_rheo[1], simDR_ilcp_rheo[20] = c, d, d > 0 and e or 0
	a, b, c, d, e = side(ILCP_fo_pfd_knob, ILCP_fo_nd_knob, ILCP_fo_nd_outer, ILCP_fo_xfr, simDR_ilcp_fail_pfd2 == 6)
	ILCP_fo_pfd_du, ILCP_fo_nd_du = a, b
	c, d = settle('fo', 1, pfd_at(a, b), c), settle('fo', 2, nd_at(a, b), d)
	simDR_ilcp_rheo[5], simDR_ilcp_rheo[4], simDR_ilcp_rheo[21] = c, d, d > 0 and e or 0
end

function flight_start()
	ILCP_capt_pfd_knob, ILCP_capt_nd_knob, ILCP_fo_pfd_knob, ILCP_fo_nd_knob = 1, 1, 1, 1
	ILCP_capt_nd_outer, ILCP_fo_nd_outer = 1, 1
	ILCP_capt_loud, ILCP_fo_loud = 0.7, 0.7
	ILCP_capt_xfr_pos, ILCP_fo_xfr_pos = 0, 0
	ILCP_capt_xfr, ILCP_fo_xfr = 0, 0
end
