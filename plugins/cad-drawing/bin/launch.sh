#!/bin/sh
set -eu
umask 077
unset GIT_DIR GIT_PREFIX GIT_CONFIG_PARAMETERS
# Git for Windows includes these utilities even when only git.exe is on PATH.
if [ -n "${WINDIR:-}" ]; then PATH="$PATH:/usr/bin:/bin"; fi
# Run npm outside the drawing folder, so a project's .npmrc or local packages cannot override it.
workspace=$PWD
cd "${0%/*}"
version=v24.24.0
cache="$HOME/.cache/cad-drawing"
archive=tar.gz
tar=tar
node=bin/node
npx=lib/node_modules/npm/bin/npx-cli.js
case "$(uname -s)" in
    Darwin)
        if [ "$(uname -m)" != arm64 ] && [ "$(/usr/sbin/sysctl -n hw.optional.arm64 2>/dev/null || true)" != 1 ]; then
            echo "Drawing requires Apple Silicon on macOS." >&2
            exit 1
        fi
        platform=darwin-arm64
        sha=a729e07b7a04780eaf657544ab0a6d6c25a64a06f835cbc4caf50d9fe4126e14
        ;;
    Linux)
        case "$(uname -m)" in
            x86_64) platform=linux-x64; sha=dde10a3a9dc4b3a942ecd0aef322dd9ed3ad869eebe7988cfba8101efd6ea937 ;;
            aarch64) platform=linux-arm64; sha=b6f6681e3560e4d61ffbcd6686e25640624276f4b6b28015647bbeee0fb9a5a8 ;;
            *) echo 'Drawing requires x64 or ARM64 Linux.' >&2; exit 1 ;;
        esac
        ;;
    MINGW*|MSYS*)
        workspace=$(cygpath -m "$workspace")
        cache="$(cygpath -u "${CODEX_HOME:-$HOME/.codex}")/cache/cad-drawing"
        archive=zip
        # Git ships GNU tar, which cannot extract the Windows ZIP.
        tar="${SYSTEMROOT:-$WINDIR}/System32/tar.exe"
        node=node.exe
        npx=node_modules/npm/bin/npx-cli.js
        # An emulated Git process reports AMD64 on ARM64 Windows.
        arch=$(MSYS2_ARG_CONV_EXCL='*' reg.exe query 'HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Environment' /v PROCESSOR_ARCHITECTURE 2>/dev/null || true)
        case "${arch:-${PROCESSOR_ARCHITECTURE:-}}" in
            *ARM64*) platform=win-arm64; sha=e182bd1026a6811c5ef22d8380dcc0bbb78006f752ee911f830f9b418e0da22f ;;
            *) platform=win-x64; sha=97cde0e6f2bfc44422cdb37ea507ca06f257b8bd70852ee532d44684e46561fc ;;
        esac
        ;;
    *) echo 'Drawing requires Apple Silicon macOS, Windows or Linux.' >&2; exit 1 ;;
esac

name=node-$version-$platform
runtime="$cache/$name"
if [ ! -x "$runtime/$node" ] || [ ! -f "$runtime/$npx" ]; then
    if command -v npx >/dev/null &&
        node -e 'process.exit(process.arch === process.argv[1] && parseInt(process.versions.node) >= 18 ? 0 : 1)' "${platform#*-}" </dev/null 2>/dev/null; then
        exec npx -y "$1" --allowed-root "$workspace"
    fi
    mkdir -p "$cache"
    stage=$(mktemp -d "$cache/.install.XXXXXXXX")
    trap 'rm -rf "$stage"' EXIT
    echo "Drawing: installing private Node.js $version ($platform) from nodejs.org" >&2
    (
        cd "$stage"
        curl -fsS --max-time 120 "https://nodejs.org/dist/$version/$name.$archive" -o "node.$archive"
        if [ "$platform" = darwin-arm64 ]; then
            printf '%s  node.tar.gz\n' "$sha" | shasum -a 256 -c - >&2
        else
            printf '%s  node.%s\n' "$sha" "$archive" | sha256sum -c - >&2
        fi
        "$tar" -xf "node.$archive"
        mv "$name" "$cache/" || [ -f "$runtime/$npx" ]
    )
    rm -rf "$stage"
    trap - EXIT
fi
bin=$(dirname "$runtime/$node")
export PATH="$bin:$PATH"
exec "$runtime/$node" "$runtime/$npx" -y "$1" --allowed-root "$workspace"
