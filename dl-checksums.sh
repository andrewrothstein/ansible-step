#!/usr/bin/env sh
set -e
MIRROR=https://github.com/smallstep/cli/releases/download
DIR=$(mktemp -d)
trap 'rm -rf "$DIR"' EXIT

dl()
{
    local ver="$1"
    local os="$2"
    local arch="$3"
    local platform="${os}_${arch}"
    local archive_type="${4:-tar.gz}"
    local file="step_${os}_${ver}_${arch}.${archive_type}"
    local url="$MIRROR/v$ver/$file"
    local lfile="$DIR/$file"
    local sum
    if ! curl -fsSL --proto '=https' --tlsv1.2 -o "$lfile" "$url"; then
        echo "failed to download $url" >&2
        exit 1
    fi
    sum=$(sha256sum "$lfile" | awk '{print $1}')
    rm -f "$lfile"
    if ! printf '%s\n' "$sum" | grep -Eq '^[0-9a-f]{64}$'; then
        echo "no valid sha256 for $url" >&2
        exit 1
    fi
    printf "    # %s\n" "$url"
    printf "    %s: sha256:%s\n" "$platform" "$sum"
}

dl_ver() {
    local ver="$1"
    printf "  '%s':\n" "$ver"
    dl "$ver" darwin amd64
    dl "$ver" darwin arm64
    dl "$ver" linux amd64
    dl "$ver" linux arm64
    dl "$ver" linux armv7
    dl "$ver" windows amd64 zip
    dl "$ver" windows arm64 zip
}

for v in "${@:-0.31.0}"; do
    dl_ver "$v"
done
