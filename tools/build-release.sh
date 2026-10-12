#!/usr/bin/env bash
# Build the installable aircraft zip from a commit.
#
# The zip contains the MAD_A320 folder exactly as committed (only tracked
# files, so local X-Plane state never ends up in it), minus the paths marked
# export-ignore in .gitattributes. Unpacking it into X-Plane 12/Aircraft
# gives a ready-to-fly aircraft.
#
# Usage: tools/build-release.sh [version] [commit]
#   version  name used in the file name (default: git describe)
#   commit   what to package (default: HEAD)
# Output:   dist/A320-<version>.zip
set -euo pipefail

cd "$(git rev-parse --show-toplevel)"

commit="${2:-HEAD}"
version="${1:-$(git describe --tags --always "$commit")}"
out="dist/A320-${version}.zip"

mkdir -p dist
rm -f "$out"
git archive --format=zip -9 --output="$out" "$commit" MAD_A320

echo "$out ($(du -h "$out" | cut -f1), $(git rev-parse --short "$commit"))"
