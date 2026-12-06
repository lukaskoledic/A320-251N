--[[
*****************************************************************************************
* Program Script Name	:	A333.clock320
*
* The A320's clock (centre panel), on its own (powered from the hot battery bus: always on), driving the
* a320.acf clock display (laminar/A333/clock320/*) instead of X-Plane's timers:
*  - CHR (upper counter, MIN:SEC up to 99:59): CHR starts it, CHR again stops it and holds the reading
*    (CHR once more goes on from there); RST sets it to zero (blank), only once it is stopped;
*  - UTC (middle counter, HH:MM:SS) by the UTC selector: GPS the GPS time (the sim's UTC), INT the
*    clock's internal time (started from GPS at power-up, then as set), SET sets the internal time and
*    date: DATE/SET goes from field to field (hours, minutes, month, day, year), the field flashes, CHR
*    steps it up. DATE/SET in GPS / INT shows the date (month in HR/MO, day in MIN/DY, year in SEC/Y)
*    instead of the time; again, the time;
*  - ET (lower counter, HH:MM up to 99:59) by the ET selector: RUN counts, STP stops and holds (RUN again
*    adds on), RST (spring-loaded back to STP) blanks it.
* The keys go in while pressed (chr_pos / rst_pos / date_pos), the selectors turn (utc_sel 0 GPS / 1 INT /
* 2 SET, et_sel -1 RUN / 0 STP / 1 RST): FDButtons.obj; their click areas in cockpit_3d/a320_cockpit.obj.
*****************************************************************************************
--]]

simDR_clk_zulu		= find_dataref("sim/time/zulu_time_sec")
simDR_clk_month		= find_dataref("sim/cockpit2/clock_timer/current_month")
simDR_clk_day		= find_dataref("sim/cockpit2/clock_timer/current_day")
simDR_clk_frame		= find_dataref("sim/operation/misc/frame_rate_period")
simDR_clk_paused	= find_dataref("sim/time/paused")

local C = "laminar/A333/clock320/"
CLK_chr_show	= create_dataref(C .. "chr_show", "number")
CLK_chr_min		= create_dataref(C .. "chr_min", "number")
CLK_chr_sec		= create_dataref(C .. "chr_sec", "number")
CLK_et_show		= create_dataref(C .. "et_show", "number")
CLK_et_h		= create_dataref(C .. "et_h", "number")
CLK_et_m		= create_dataref(C .. "et_m", "number")
CLK_time_show	= create_dataref(C .. "time_show", "number")
CLK_date_show	= create_dataref(C .. "date_show", "number")
CLK_utc_h		= create_dataref(C .. "utc_h", "number")
CLK_utc_m		= create_dataref(C .. "utc_m", "number")
CLK_utc_s		= create_dataref(C .. "utc_s", "number")
CLK_date_mo		= create_dataref(C .. "date_mo", "number")
CLK_date_dy		= create_dataref(C .. "date_dy", "number")
CLK_date_yy		= create_dataref(C .. "date_yy", "number")
CLK_utc_h_vis	= create_dataref(C .. "utc_h_vis", "number")
CLK_utc_m_vis	= create_dataref(C .. "utc_m_vis", "number")
CLK_utc_s_vis	= create_dataref(C .. "utc_s_vis", "number")
CLK_date_mo_vis	= create_dataref(C .. "date_mo_vis", "number")
CLK_date_dy_vis	= create_dataref(C .. "date_dy_vis", "number")
CLK_date_yy_vis	= create_dataref(C .. "date_yy_vis", "number")
CLK_chr_pos		= create_dataref(C .. "chr_pos", "number")
CLK_rst_pos		= create_dataref(C .. "rst_pos", "number")
CLK_date_pos	= create_dataref(C .. "date_pos", "number")
CLK_utc_sel		= create_dataref(C .. "utc_sel", "number")		-- 0 GPS, 1 INT, 2 SET
CLK_et_sel		= create_dataref(C .. "et_sel", "number")		-- -1 RUN, 0 STP, 1 RST

local DAYS = {31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31}
local function this_year()
	local ok, t = pcall(os.date, "*t")
	return (ok and t and t.year) and (t.year % 100) or 26
end

local chr_t, chr_run = 0, false				-- s
local et_t = 0								-- s
local date_mode = false
local set_field = 0							-- 0 hours, 1 minutes, 2 month, 3 day, 4 year
local blink = 0
-- the internal clock: its time as an offset from the GPS (sim) time, its own date
local int_offset = 0
local int_mo, int_dy, int_yy = 1, 1, 26
local int_set = false						-- initialised from GPS (at power-up)
local last_zulu = -1

local function int_time()
	return (simDR_clk_zulu + int_offset) % 86400
end

-- (XLua writes a dataref only through its global: one handler each)
function CLK_chr_handler(phase, duration)
	if phase == 0 then
		CLK_chr_pos = 1
		if CLK_utc_sel == 2 then				-- SET: the selected field up
			if set_field == 0 then
				int_offset = int_offset + 3600
			elseif set_field == 1 then
				local t = int_time()
				local m = math.floor(t / 60) % 60
				int_offset = int_offset + ((m + 1) % 60 - m) * 60
			elseif set_field == 2 then
				int_mo = int_mo % 12 + 1
			elseif set_field == 3 then
				int_dy = int_dy % DAYS[int_mo] + 1
			else
				int_yy = (int_yy + 1) % 100
			end
			blink = 0
		else
			chr_run = not chr_run
		end
	elseif phase == 2 then
		CLK_chr_pos = 0
	end
end

function CLK_rst_handler(phase, duration)
	if phase == 0 then
		CLK_rst_pos = 1
		if not chr_run then chr_t = 0 end		-- only once stopped
	elseif phase == 2 then
		CLK_rst_pos = 0
	end
end

function CLK_date_set_handler(phase, duration)
	if phase == 0 then
		CLK_date_pos = 1
		if CLK_utc_sel == 2 then
			set_field = (set_field + 1) % 5
			blink = 0
		else
			date_mode = not date_mode
		end
	elseif phase == 2 then
		CLK_date_pos = 0
	end
end

local function utc_select(v)
	v = math.max(0, math.min(2, v))
	if v == 2 and CLK_utc_sel ~= 2 then set_field, blink = 0, 0 end
	if v == 2 then date_mode = false end
	CLK_utc_sel = v
end

function CLK_utc_cw_handler(phase, duration)
	if phase == 0 then utc_select(CLK_utc_sel + 1) end
end

function CLK_utc_ccw_handler(phase, duration)
	if phase == 0 then utc_select(CLK_utc_sel - 1) end
end

-- ET: RUN > STP > RST clockwise; RST is spring-loaded back to STP and blanks the counter
function CLK_et_cw_handler(phase, duration)
	if phase == 0 then
		if CLK_et_sel == -1 then
			CLK_et_sel = 0
		elseif CLK_et_sel == 0 then
			CLK_et_sel = 1
			et_t = 0
		end
	elseif phase == 2 then
		if CLK_et_sel == 1 then CLK_et_sel = 0 end
	end
end

function CLK_et_ccw_handler(phase, duration)
	if phase == 0 and CLK_et_sel == 0 then CLK_et_sel = -1 end
end

CLK_chr_cmd		= create_command(C .. "chr", "Clock CHR: start / stop (SET: the field up)", CLK_chr_handler)
CLK_rst_cmd		= create_command(C .. "rst", "Clock RST: chrono to zero (once stopped)", CLK_rst_handler)
CLK_date_cmd	= create_command(C .. "date_set", "Clock DATE/SET: date / time (SET: next field)", CLK_date_set_handler)
CLK_utc_cw_cmd	= create_command(C .. "utc_cw", "Clock UTC selector clockwise (GPS > INT > SET)", CLK_utc_cw_handler)
CLK_utc_ccw_cmd	= create_command(C .. "utc_ccw", "Clock UTC selector anticlockwise (SET > INT > GPS)", CLK_utc_ccw_handler)
CLK_et_cw_cmd	= create_command(C .. "et_cw", "Clock ET selector clockwise (RUN > STP > RST)", CLK_et_cw_handler)
CLK_et_ccw_cmd	= create_command(C .. "et_ccw", "Clock ET selector anticlockwise (STP > RUN)", CLK_et_ccw_handler)

function after_physics()
	local dt = simDR_clk_paused == 1 and 0 or simDR_clk_frame
	if not int_set then
		int_offset, int_mo, int_dy, int_yy = 0, simDR_clk_month, simDR_clk_day, this_year()
		int_set = true
	end
	-- the internal date goes on at midnight
	local it = int_time()
	if last_zulu >= 0 and it < 3600 and last_zulu > 82800 then
		int_dy = int_dy + 1
		if int_dy > DAYS[int_mo] then
			int_dy, int_mo = 1, int_mo % 12 + 1
			if int_mo == 1 then int_yy = (int_yy + 1) % 100 end
		end
	end
	last_zulu = it
	-- CHR
	if chr_run then chr_t = (chr_t + dt) % 6000 end
	CLK_chr_show = (chr_run or chr_t > 0) and 1 or 0
	CLK_chr_min = math.floor(chr_t / 60)
	CLK_chr_sec = math.floor(chr_t % 60)
	-- ET
	if CLK_et_sel == -1 then et_t = (et_t + dt) % 360000 end
	CLK_et_show = (CLK_et_sel == -1 or et_t > 0) and 1 or 0
	CLK_et_h = math.floor(et_t / 3600)
	CLK_et_m = math.floor(et_t / 60) % 60
	-- UTC / date
	local t, mo, dy, yy
	if CLK_utc_sel == 0 then
		t, mo, dy, yy = simDR_clk_zulu, simDR_clk_month, simDR_clk_day, this_year()
	else
		t, mo, dy, yy = it, int_mo, int_dy, int_yy
	end
	local setting = CLK_utc_sel == 2
	local show_date = (date_mode and not setting) or (setting and set_field >= 2)
	CLK_date_show = show_date and 1 or 0
	CLK_time_show = show_date and 0 or 1
	CLK_utc_h = math.floor(t / 3600) % 24
	CLK_utc_m = math.floor(t / 60) % 60
	CLK_utc_s = math.floor(t) % 60
	CLK_date_mo, CLK_date_dy, CLK_date_yy = mo, dy, yy
	blink = (blink + simDR_clk_frame) % 0.8
	local off = blink > 0.5							-- the field being set flashes
	CLK_utc_h_vis = (setting and set_field == 0 and off) and 0 or 1
	CLK_utc_m_vis = (setting and set_field == 1 and off) and 0 or 1
	CLK_utc_s_vis = 1
	CLK_date_mo_vis = (setting and set_field == 2 and off) and 0 or 1
	CLK_date_dy_vis = (setting and set_field == 3 and off) and 0 or 1
	CLK_date_yy_vis = (setting and set_field == 4 and off) and 0 or 1
end

function flight_start()
	chr_t, chr_run, et_t, date_mode = 0, false, 0, false
	CLK_chr_pos, CLK_rst_pos, CLK_date_pos = 0, 0, 0
	CLK_utc_sel, CLK_et_sel = 0, 0
	int_set = false
end
