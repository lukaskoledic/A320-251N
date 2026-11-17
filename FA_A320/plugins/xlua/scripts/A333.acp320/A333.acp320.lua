--[[
*****************************************************************************************
* Program Script Name	:	A333.acp320
*
* A320 Audio Control Panels ACP 1 (captain) and ACP 2 (first officer) on the pedestal and ACP 3 (third occupant,
* overhead panel, next to the FIRE panel), after the FlyByWire A32NX documentation (ACP):
*   Transmission keys VHF1 / VHF2 / VHF3 / HF1 / HF2 / INT / CAB / PA: one selected at a time (a second push deselects),
*   green bars on it. VHF1 / VHF2 select X-Plane's COM 1 / COM 2 for transmission.
*   CALL / ATT / MECH (amber): calls (SELCAL, cabin, mechanic); RESET puts them out, as does
*   the transmission key of that call. Not raised in this aircraft but by the annunciator test.
*   Reception knobs VHF1 ... CAB, PA, VOR1, VOR2, MKR, ILS, MLS, ADF1, ADF2: pushed (click)
*   they pop out (reception on) or go back in (off). The volumes stay X-Plane's (its sound
*   settings write them every frame). On
*   ACP 1 (captain's audio) / ACP 2 (copilot's): VHF1 / VHF2 COM 1 / 2, VOR1 / VOR2 NAV 3 / 4,
*   ILS NAV 1 (ACP 1) / NAV 2 (ACP 2), MKR the marker, ADF1 / ADF2.
*   VOICE: navaid voice / ident filter (green bars). INT/RAD: INT latched (interphone),
*   RAD spring-loaded (radio push-to-talk), centre neutral.
*   ACP 3 works the same (keys, knobs, bars, calls, INT/RAD; DC bus 1). It is the third occupant's panel.
* AUDIO SWITCHING selector (overhead, laminar/A333/switching/audio: -1 CAPT 3, 0 NORM, 1 F/O 3; the commands
*   laminar/A333/knobs/switching/audio_left / _right): CAPT 3 gives the captain ACP 3 instead of ACP 1 (X-Plane's
*   pilot audio follows ACP 3's keys and knobs; ACP 1 then works no audio), F/O 3 the first officer ACP 3 instead
*   of ACP 2. NORM: ACP 1 captain, ACP 2 first officer; ACP 3 only the third occupant (no X-Plane audio).
*****************************************************************************************
--]]

simDR_acp_annun_brt		= find_dataref("sim/cockpit2/electrical/instrument_brightness_ratio_manual[15]")
A333DR_acp_ann_lt		= find_dataref("laminar/a333/switches/ann_light_pos")
simDR_acp_bus_volts		= find_dataref("sim/cockpit2/electrical/bus_volts")

simDR_acp_tx1			= find_dataref("sim/cockpit2/radios/actuators/audio_com_selection_man")
simDR_acp_tx2			= find_dataref("sim/cockpit2/radios/actuators/audio_com_selection_man_copilot")
simDR_acp_com1_1		= find_dataref("sim/cockpit2/radios/actuators/audio_selection_com1")
simDR_acp_com2_1		= find_dataref("sim/cockpit2/radios/actuators/audio_selection_com2")
simDR_acp_nav1_1		= find_dataref("sim/cockpit2/radios/actuators/audio_selection_nav1")
simDR_acp_nav3_1		= find_dataref("sim/cockpit2/radios/actuators/audio_selection_nav3")
simDR_acp_nav4_1		= find_dataref("sim/cockpit2/radios/actuators/audio_selection_nav4")
simDR_acp_adf1_1		= find_dataref("sim/cockpit2/radios/actuators/audio_selection_adf1")
simDR_acp_adf2_1		= find_dataref("sim/cockpit2/radios/actuators/audio_selection_adf2")
simDR_acp_mkr_1			= find_dataref("sim/cockpit2/radios/actuators/audio_marker_enabled")
simDR_acp_com1_2		= find_dataref("sim/cockpit2/radios/actuators/audio_selection_com1_copilot")
simDR_acp_com2_2		= find_dataref("sim/cockpit2/radios/actuators/audio_selection_com2_copilot")
simDR_acp_nav2_2		= find_dataref("sim/cockpit2/radios/actuators/audio_selection_nav2_copilot")
simDR_acp_nav3_2		= find_dataref("sim/cockpit2/radios/actuators/audio_selection_nav3_copilot")
simDR_acp_nav4_2		= find_dataref("sim/cockpit2/radios/actuators/audio_selection_nav4_copilot")
simDR_acp_adf1_2		= find_dataref("sim/cockpit2/radios/actuators/audio_selection_adf1_copilot")
simDR_acp_adf2_2		= find_dataref("sim/cockpit2/radios/actuators/audio_selection_adf2_copilot")
simDR_acp_mkr_2			= find_dataref("sim/cockpit2/radios/actuators/audio_marker_enabled_copilot")

-- transmission keys (index 0..7) and reception knobs (index 0..14)
local TX = {"vhf1", "vhf2", "vhf3", "hf1", "hf2", "int", "cab", "pa"}
local RX = {"vhf1", "vhf2", "vhf3", "hf1", "hf2", "int", "cab", "pa", "vor1", "vor2", "mkr", "ils", "mls", "adf1", "adf2"}

ACP_key1		= create_dataref("laminar/A333/acp320/key1", "array[10]")		-- 0..7 TX, 8 VOICE, 9 RESET
ACP_key2		= create_dataref("laminar/A333/acp320/key2", "array[10]")
ACP_key3		= create_dataref("laminar/A333/acp320/key3", "array[10]")
ACP_knob_in1	= create_dataref("laminar/A333/acp320/knob_in1", "array[15]")	-- 1 pushed in (off)
ACP_knob_in2	= create_dataref("laminar/A333/acp320/knob_in2", "array[15]")
ACP_knob_in3	= create_dataref("laminar/A333/acp320/knob_in3", "array[15]")
ACP_bars1		= create_dataref("laminar/A333/acp320/bars1", "array[9]")		-- 0..7 TX green bars, 8 VOICE
ACP_bars2		= create_dataref("laminar/A333/acp320/bars2", "array[9]")
ACP_bars3		= create_dataref("laminar/A333/acp320/bars3", "array[9]")
ACP_call1		= create_dataref("laminar/A333/acp320/call1", "array[7]")		-- CALL / ATT / MECH legends
ACP_call2		= create_dataref("laminar/A333/acp320/call2", "array[7]")
ACP_call3		= create_dataref("laminar/A333/acp320/call3", "array[7]")
ACP_intrad		= create_dataref("laminar/A333/acp320/int_rad", "array[3]")		-- 1 INT, 0, -1 RAD (ACP 1 / 2 / 3)
local ACP_N = 3
local function acp_keys(s) if s == 1 then return ACP_key1 elseif s == 2 then return ACP_key2 end return ACP_key3 end
local function acp_knobs(s) if s == 1 then return ACP_knob_in1 elseif s == 2 then return ACP_knob_in2 end return ACP_knob_in3 end
local function acp_bars(s) if s == 1 then return ACP_bars1 elseif s == 2 then return ACP_bars2 end return ACP_bars3 end
local function acp_calls(s) if s == 1 then return ACP_call1 elseif s == 2 then return ACP_call2 end return ACP_call3 end
local ACP_BUS = {0, 1, 0}		-- ACP 1 / 2 / 3: the DC bus (X-Plane bus) it is on

ACP_audio_sw	= create_dataref("laminar/A333/switching/audio", "number")		-- -1 CAPT 3, 0 NORM, 1 F/O 3
create_command("laminar/A333/knobs/switching/audio_left", "AUDIO SWITCHING: towards CAPT 3",
	function(phase, duration) if phase == 0 then ACP_audio_sw = math.max(-1, ACP_audio_sw - 1) end end)
create_command("laminar/A333/knobs/switching/audio_right", "AUDIO SWITCHING: towards F/O 3",
	function(phase, duration) if phase == 0 then ACP_audio_sw = math.min(1, ACP_audio_sw + 1) end end)

local st = {
	tx = {0, 0, 0}, voice = {false, false, false}, intrad = {0, 0, 0}, rad_held = {false, false, false},
	rx = {{}, {}, {}}, call = {{}, {}, {}},
}
for s = 1, ACP_N do
	for i = 0, 14 do
		st.rx[s][i] = (i == 0 or i == 1 or i == 5 or i == 6)		-- VHF1, VHF2, INT, CAB on
	end
	for i = 0, 6 do st.call[s][i] = false end
end

local function press(s, k, phase)
	local keys = acp_keys(s)
	if phase == 0 then keys[k] = 1 elseif phase == 2 then keys[k] = 0 end
	return phase == 0
end

for s = 1, ACP_N do
	for k, name in ipairs(TX) do
		create_command("laminar/A333/acp320/" .. s .. "/tx_" .. name, "ACP " .. s .. " " .. string.upper(name) .. " transmission key",
			function(phase, duration)
				if press(s, k - 1, phase) then
					-- a second push on the selected key deselects it (no transmission selected)
					if st.tx[s] == k - 1 then st.tx[s] = -1 else st.tx[s] = k - 1 end
					if k <= 7 then st.call[s][k - 1] = false end
				end
			end)
	end
	for i, name in ipairs(RX) do
		create_command("laminar/A333/acp320/" .. s .. "/rx_" .. name, "ACP " .. s .. " " .. string.upper(name) .. " reception knob (push)",
			function(phase, duration) if phase == 0 then st.rx[s][i - 1] = not st.rx[s][i - 1] end end)
	end
	create_command("laminar/A333/acp320/" .. s .. "/voice", "ACP " .. s .. " VOICE",
		function(phase, duration) if press(s, 8, phase) then st.voice[s] = not st.voice[s] end end)
	create_command("laminar/A333/acp320/" .. s .. "/reset", "ACP " .. s .. " RESET (calls)",
		function(phase, duration) if press(s, 9, phase) then for i = 0, 6 do st.call[s][i] = false end end end)
	create_command("laminar/A333/acp320/" .. s .. "/int", "ACP " .. s .. " INT/RAD up (INT, latched)",
		function(phase, duration) if phase == 0 then st.intrad[s] = st.intrad[s] == 1 and 0 or 1 end end)
	create_command("laminar/A333/acp320/" .. s .. "/rad", "ACP " .. s .. " INT/RAD down (RAD, hold)",
		function(phase, duration)
			if phase == 0 then st.intrad[s] = -1 elseif phase == 2 then st.intrad[s] = 0 end
		end)
end

local function sel(s, i) return st.rx[s][i] and 1 or 0 end

-- side 1 captain / 2 first officer; p the ACP whose keys and knobs it uses (AUDIO SWITCHING)
local function audio(side, p)
	local s = p
	local tx = st.tx[s]
	local txv = tx == 0 and 6 or (tx == 1 and 7 or 0)
	if side == 1 then
		if txv > 0 then simDR_acp_tx1 = txv end
		simDR_acp_com1_1 = sel(s, 0)
		simDR_acp_com2_1 = sel(s, 1)
		simDR_acp_nav3_1 = sel(s, 8)
		simDR_acp_nav4_1 = sel(s, 9)
		simDR_acp_mkr_1 = sel(s, 10)
		simDR_acp_nav1_1 = sel(s, 11)
		simDR_acp_adf1_1 = sel(s, 13)
		simDR_acp_adf2_1 = sel(s, 14)
	else
		if txv > 0 then simDR_acp_tx2 = txv end
		simDR_acp_com1_2 = sel(s, 0)
		simDR_acp_com2_2 = sel(s, 1)
		simDR_acp_nav3_2 = sel(s, 8)
		simDR_acp_nav4_2 = sel(s, 9)
		simDR_acp_mkr_2 = sel(s, 10)
		simDR_acp_nav2_2 = sel(s, 11)
		simDR_acp_adf1_2 = sel(s, 13)
		simDR_acp_adf2_2 = sel(s, 14)
	end
end

function A320_acp320()
	local test = A333DR_acp_ann_lt == 2
	local b = simDR_acp_annun_brt
	for s = 1, ACP_N do
		local powered = simDR_acp_bus_volts[ACP_BUS[s]] > 20
		local knob = acp_knobs(s)
		local bars = acp_bars(s)
		local call = acp_calls(s)
		for i = 0, 14 do knob[i] = st.rx[s][i] and 0 or 1 end
		for k = 0, 7 do bars[k] = ((test or (powered and st.tx[s] == k)) and 1 or 0) * b end
		bars[8] = ((test or (powered and st.voice[s])) and 1 or 0) * b
		for i = 0, 6 do call[i] = ((test or (powered and st.call[s][i])) and 1 or 0) * b end
		ACP_intrad[s - 1] = st.intrad[s]
	end
	audio(1, ACP_audio_sw < -0.5 and 3 or 1)
	audio(2, ACP_audio_sw > 0.5 and 3 or 2)
end

function after_physics()
	A320_acp320()
end

function after_replay()
	A320_acp320()
end
