-- luacheck configuration for the XLua aircraft scripts (X-Plane 12, LuaJIT 2.1).
-- https://luacheck.readthedocs.io/en/stable/config.html
--
-- The goal is to catch real bugs (typos in variable names, writes to undefined
-- globals, syntax errors), not to restyle the Laminar Research A330 code base.

std = "luajit"

-- XLua runs every script in its own namespace and datarefs/commands/callbacks are
-- plain globals, so implicitly defined globals are the norm, not a mistake.
allow_defined = true
allow_defined_top = true

-- API injected by XLua (see plugins/xlua/init.lua and the XLua README).
read_globals = {
	"SIM_PERIOD",
	"IN_REPLAY",
	"find_dataref",
	"create_dataref",
	"find_command",
	"create_command",
	"replace_command",
	"wrap_command",
	"run_timer",
	"stop_timer",
	"is_timer_scheduled",
	"run_after_time",
	"run_at_interval",
	"make_prop",
	"real_table",
	"raw_table",
	"XLuaReloadOnFlightChange",
}

globals = {
	-- A333.ecam_fws120.lua adds helpers to the math library.
	math = { fields = { "round", "round95" } },
}

ignore = {
	"131", -- unused implicitly defined global (datarefs/commands created for the OBJs)
	"212", -- unused argument (XLua callback signatures)
	-- Dead code inherited from the A330 scripts. Remove these once it is cleaned up.
	"211", -- unused local variable
	"221", -- local variable is accessed but never set
	"231", -- local variable is set but never accessed
	"311", -- value assigned to a local variable is unused
	"314", -- value of a field in a table literal is unused
	"542", -- empty if branch (used as placeholders throughout the Laminar code)
	"611", -- line contains only whitespace
	"612", -- line contains trailing whitespace
	"613", -- trailing whitespace in a string
	"614", -- trailing whitespace in a comment
	"621", -- inconsistent indentation
	"631", -- line is too long
}

-- XLua framework files shipped by Laminar Research, not maintained here.
exclude_files = {
	"MAD_A320/plugins/xlua/init.lua",
	"MAD_A320/plugins/xlua/StackTracePlus.lua",
}
