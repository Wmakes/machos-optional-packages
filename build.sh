#!/bin/sh
# Build unsigned optional packages. Usage: ./build.sh [all|calc|neofetch|mach ...]
# PROFILE=debug selects debug binaries; release is the default.
set -eu
cd "$(dirname "$0")"
PROFILE="${PROFILE:-release}"
case "$PROFILE" in debug|release) ;; *) echo "build.sh: unknown profile $PROFILE" >&2; exit 2 ;; esac

if [ "$#" -eq 0 ]; then set -- all; fi
if [ "$#" -eq 1 ] && [ "$1" = all ]; then set -- calc neofetch mach; fi
# Validate every selection before starting any builds.
for package in "$@"; do
    case "$package" in
        calc|neofetch|mach) ;;
        *) echo "usage: ./build.sh [all|calc|neofetch|mach ...]" >&2; exit 2 ;;
    esac
done

PACKER="../MachOS/tools/mpm.py"
WIKI="../MachOS/tools/wiki.py"
[ -f "$PACKER" ] && [ -f "$WIKI" ] || { echo "build.sh: place this checkout beside MachOS" >&2; exit 1; }
build_wiki() {
    package="$1"
    stage="$2"
    python3 "$WIKI" --source "$package/wiki" --output "$stage/usr/share/wiki"
    mkdir -p "$stage/usr/share/wiki/index.d"
    mv "$stage/usr/share/wiki/index.tsv" "$stage/usr/share/wiki/index.d/$package.tsv"
}
for package in "$@"; do
    if [ "$package" = mach ]; then
        source="mach/source"
        version="8.24.10"
        pin="84f66c1a2a7a1f3c82a54ed1ca5b7e8d110aefc8"
        if [ ! -d "$source/.git" ]; then
            git clone --depth 1 --branch "v$version" https://github.com/briar-systems/mach.git "$source"
        fi
        [ "$(git -C "$source" rev-parse HEAD)" = "$pin" ] || { echo "build.sh: mach source is not v$version" >&2; exit 1; }
        patch="mach/patches/mach-$version-machos.patch"
        if git -C "$source" apply --reverse --check "../../$patch" 2>/dev/null; then
            : # already patched
        elif git -C "$source" apply --check "../../$patch" 2>/dev/null; then
            git -C "$source" apply "../../$patch"
        else
            echo "build.sh: mach source has unexpected edits" >&2
            exit 1
        fi
        mach dep pull "$source"
        mach build "$source" -t machos -p "$PROFILE"
        stage="out/mach/$PROFILE/root"
        mkdir -p "$stage/bin" "$stage/usr/share/licenses/mach"
        install -m 755 "$source/out/machos/$PROFILE/bin/mach" "$stage/bin/mach"
        install -m 644 "$source/LICENSE" "$stage/usr/share/licenses/mach/LICENSE"
        build_wiki mach "$stage"
        output="out/packages/mach-$version-x86_64.mpa"
        python3 "$PACKER" pack --manifest mach/package.toml --root "$stage" --output "$output"
        echo "$output"
        continue
    fi
    version=$(python3 -c 'import sys,tomllib; from pathlib import Path; p=Path(sys.argv[1]); project=tomllib.loads((p/"mach.toml").read_text())["project"]; package=tomllib.loads((p/"package.toml").read_text()); assert project["id"] == package["name"] and project["version"] == package["version"], "project/package metadata mismatch"; print(package["version"])' "$package")
    mach dep pull "$package"
    mach build "$package" -t machos -p "$PROFILE"
    stage="out/$package/$PROFILE/root"
    mkdir -p "$stage/bin" "$stage/usr/share/licenses/$package"
    install -m 755 "$package/out/machos/$PROFILE/bin/$package" "$stage/bin/$package"
    install -m 644 "$package/LICENSE" "$stage/usr/share/licenses/$package/LICENSE"
    build_wiki "$package" "$stage"
    output="out/packages/$package-$version-x86_64.mpa"
    python3 "$PACKER" pack --manifest "$package/package.toml" --root "$stage" --output "$output"
    echo "$output"
done
