#!/bin/sh
# Install the Switch 2 libplacebo build into the libounce portlibs prefix.
#
# Usage: ./install.sh [-s|-d] [-- extra ninja install args]
#
#   -s, --static    install the static build (default)
#   -d, --dynamic   install the shared build
#   -h, --help      show this help
#
# With no -s/-d, installs every build directory that exists.
# DESTDIR is honoured.

set -e

ROOT=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
BUILD_ROOT=${BUILD_ROOT:-"$ROOT/build_switch2"}

MODE=""
EXTRA_ARGS=""

usage() {
    sed -n '2,${/^#/!q;p}' "$0" | sed 's/^# \{0,1\}//'
    exit "$1"
}

while [ $# -gt 0 ]; do
    case "$1" in
        -s|--static)  MODE=static ;;
        -d|--dynamic) MODE=shared ;;
        --)           shift; EXTRA_ARGS=$*; break ;;
        -h|--help)    usage 0 ;;
        *)            echo "error: unknown option '$1'" >&2; usage 1 ;;
    esac
    shift
done

if [ -z "$DEVKITPRO" ]; then
    echo "error: DEVKITPRO is not set (source \$DEVKITPRO/switch2vars.sh)." >&2
    exit 1
fi
if [ -f "$DEVKITPRO/switch2vars.sh" ]; then
    # shellcheck disable=SC1090
    . "$DEVKITPRO/switch2vars.sh"
fi

install_mode() {
    mode=$1
    build="$BUILD_ROOT/libplacebo-$mode"
    if [ ! -f "$build/build.ninja" ]; then
        return 1
    fi
    echo "==> install $mode build"
    # shellcheck disable=SC2086
    DESTDIR="${DESTDIR:-}" ninja -C "$build" install $EXTRA_ARGS
}

if [ -n "$MODE" ]; then
    install_mode "$MODE" || {
        echo "error: no $MODE build in $BUILD_ROOT (run ./build.sh -$([ "$MODE" = shared ] && echo d || echo s))." >&2
        exit 1
    }
else
    installed=0
    for mode in static shared; do
        if install_mode "$mode"; then
            installed=1
        fi
    done
    if [ "$installed" = 0 ]; then
        echo "error: no libplacebo build found in $BUILD_ROOT (run ./build.sh)." >&2
        exit 1
    fi
fi

echo "done."
