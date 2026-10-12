#!/usr/bin/env bash
# Run luacheck once per XLua module directory.
#
# XLua gives every folder under plugins/xlua/scripts its own global namespace
# (files pulled in with dofile() share it). Checking a module as a whole avoids
# false "undefined variable" warnings for globals defined in a sibling file, and
# still flags references to globals that only exist in another module.
#
# Usage: tools/luacheck-xlua.sh [file.lua ...]
#   With file arguments only the modules containing those files are checked,
#   without arguments every module is checked.
set -euo pipefail

SCRIPTS_DIR="MAD_A320/plugins/xlua/scripts"

declare -A modules=()
if [ "$#" -gt 0 ]; then
	for f in "$@"; do
		case "$f" in
			"$SCRIPTS_DIR"/*/*) rest="${f#"$SCRIPTS_DIR"/}"; modules["$SCRIPTS_DIR/${rest%%/*}"]=1 ;;
		esac
	done
else
	for d in "$SCRIPTS_DIR"/*/; do
		modules["${d%/}"]=1
	done
fi

status=0
for m in "${!modules[@]}"; do
	luacheck --formatter plain --codes "$m" || status=1
done
exit "$status"
