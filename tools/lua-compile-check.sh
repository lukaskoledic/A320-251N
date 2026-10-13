#!/usr/bin/env bash
# Compile the XLua scripts with LuaJIT (the Lua XLua runs) without running them.
#
# Catches what luacheck does not and what makes X-Plane skip a whole module at
# load time, e.g. "main function has more than 200 local variables".
#
# Usage: tools/lua-compile-check.sh file.lua [file.lua ...]
set -euo pipefail

status=0
for f in "$@"; do
	# loadfile() only compiles; the file name goes in through the environment
	# because a trailing argument would make luajit run the file
	LUA_CHECK_FILE="$f" luajit -e 'local ok, err = loadfile(os.getenv("LUA_CHECK_FILE")); if not ok then io.stderr:write(err, "\n"); os.exit(1) end' || status=1
done
exit "$status"
