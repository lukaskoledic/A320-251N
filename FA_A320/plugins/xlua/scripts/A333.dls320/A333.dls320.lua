--[[
*****************************************************************************************
* Program Script Name	:	A333.dls320
*
* DATA LOADING SELECTOR (overhead, aft of ACP 3): selects the system the multipurpose disk drive unit (MDDU) or a
* portable data loader loads software into.
*  - ON / OFF switch (laminar/A333/dls/on, commands laminar/A333/dls/on_off_toggle, _on, _off): with DC bus 1
*    powered and ON the display lights (laminar/A333/dls/display_brt, the display's lighting).
*  - SYS PREV / NEXT pushbuttons: step through the systems (laminar/A333/dls/index, 0 .. DLS_N - 1; the list wraps).
*  - SEL CTL pushbutton: selects the system shown for data loading (laminar/A333/dls/selected: its index, -1 none);
*    the display then shows SEL beside it (laminar/A333/dls/show_sel); a second push on the selected system
*    deselects it. Stepping to another system shows that one without SEL; the selection stays.
*  - Each pushbutton goes in while pressed (laminar/A333/dls/key_pos[0 .. 2]: SEL CTL, PREV, NEXT; A320.snd clicks).
* The display's texts: objects/DLSPanel.obj (one legend per system, shown by index).
*****************************************************************************************
--]]

simDR_dls_bus		= find_dataref("sim/cockpit2/electrical/bus_volts")

-- (local: XLua wraps global tables, # of one gave 0)
local DLS_SYSTEMS = {"FMGC 1", "FMGC 2", "FWC 1", "FWC 2", "SDAC 1", "SDAC 2", "DMC 1", "DMC 2", "DMC 3", "CFDIU",
	"ATSU", "BSCU", "FCDC 1", "FCDC 2", "EIVMU 1", "EIVMU 2"}
local DLS_N = #DLS_SYSTEMS

DLS_on			= create_dataref("laminar/A333/dls/on", "number")
DLS_index		= create_dataref("laminar/A333/dls/index", "number")
DLS_selected	= create_dataref("laminar/A333/dls/selected", "number")
DLS_show_sel	= create_dataref("laminar/A333/dls/show_sel", "number")
DLS_display		= create_dataref("laminar/A333/dls/display_brt", "number")
DLS_key_pos		= create_dataref("laminar/A333/dls/key_pos", "array[3]")

local function powered() return DLS_on == 1 and simDR_dls_bus[0] > 20 end

local function key(k, phase)
	if phase == 0 then DLS_key_pos[k] = 1 elseif phase == 2 then DLS_key_pos[k] = 0 end
	return phase == 0 and powered()
end

create_command("laminar/A333/dls/sel_ctl", "DATA LOADING SELECTOR: SEL CTL",
	function(phase, duration)
		if key(0, phase) then
			if DLS_selected == DLS_index then DLS_selected = -1 else DLS_selected = DLS_index end
		end
	end)
create_command("laminar/A333/dls/prev", "DATA LOADING SELECTOR: SYS PREV",
	function(phase, duration) if key(1, phase) then DLS_index = (DLS_index - 1) % DLS_N end end)
create_command("laminar/A333/dls/next", "DATA LOADING SELECTOR: SYS NEXT",
	function(phase, duration) if key(2, phase) then DLS_index = (DLS_index + 1) % DLS_N end end)
create_command("laminar/A333/dls/on_off_toggle", "DATA LOADING SELECTOR: ON / OFF",
	function(phase, duration) if phase == 0 then DLS_on = 1 - DLS_on end end)
create_command("laminar/A333/dls/on", "DATA LOADING SELECTOR: ON",
	function(phase, duration) if phase == 0 then DLS_on = 1 end end)
create_command("laminar/A333/dls/off", "DATA LOADING SELECTOR: OFF",
	function(phase, duration) if phase == 0 then DLS_on = 0 end end)

function after_physics()
	if DLS_index ~= DLS_index or DLS_index < 0 or DLS_index >= DLS_N then DLS_index = 0 end	-- NaN / out of range
	local p = powered()
	DLS_display = p and 1 or 0
	DLS_show_sel = (p and DLS_selected == DLS_index) and 1 or 0
end

function flight_start()
	DLS_on, DLS_index, DLS_selected = 0, 0, -1
	for k = 0, 2 do DLS_key_pos[k] = 0 end
end
