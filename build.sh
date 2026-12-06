#!/bin/sh
# Build unsigned optional packages. Usage: ./build.sh [all|calc|neofetch ...]
# PROFILE=debug selects debug binaries; release is the default.
set -eu
cd "$(dirname "$0")"
PROFILE="${PROFILE:-release}"
case "$PROFILE" in debug|release) ;; *) echo "build.sh: unknown profile $PROFILE" >&2; exit 2 ;; esac

if [ "$#" -eq 0 ]; then set -- all; fi
if [ "$#" -eq 1 ] && [ "$1" = all ]; then set -- calc neofetch; fi
# Validate every selection before starting any builds.
for package in "$@"; do
    case "$package" in
        calc|neofetch) ;;
        *) echo "usage: ./build.sh [all|calc|neofetch ...]" >&2; exit 2 ;;
    esac
done

PACKER="../MachOS/tools/mpm.py"
[ -f "$PACKER" ] || { echo "build.sh: place this checkout beside MachOS" >&2; exit 1; }
for package in "$@"; do
    version=$(python3 -c 'import sys,tomllib; from pathlib import Path; p=Path(sys.argv[1]); project=tomllib.loads((p/"mach.toml").read_text())["project"]; package=tomllib.loads((p/"package.toml").read_text()); assert project["id"] == package["name"] and project["version"] == package["version"], "project/package metadata mismatch"; print(package["version"])' "$package")
    mach dep pull "$package"
    mach build "$package" -t machos -p "$PROFILE"
    stage="out/$package/$PROFILE/root"
    mkdir -p "$stage/bin" "$stage/usr/share/licenses/$package"
    install -m 755 "$package/out/machos/$PROFILE/bin/$package" "$stage/bin/$package"
    install -m 644 "$package/LICENSE" "$stage/usr/share/licenses/$package/LICENSE"
    output="out/packages/$package-$version-x86_64.mpa"
    python3 "$PACKER" pack --manifest "$package/package.toml" --root "$stage" --output "$output"
    echo "$output"
done
