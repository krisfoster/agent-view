#!/usr/bin/env bash
set -euo pipefail

usage() {
    echo "Usage: $(basename "$0") <oci-agent-address>" >&2
    echo "Fetches the manifest and latest YAML definition for a Docker agent from an OCI registry." >&2
    exit 2
}

[[ $# -eq 1 ]] || usage

for cmd in oras jq; do
    if ! command -v "$cmd" >/dev/null 2>&1; then
        echo "error: '$cmd' is not installed or not on PATH" >&2
        exit 1
    fi
done

address="$1"

manifest="$(oras manifest fetch "$address")"

echo "=== Manifest ==="
echo "$manifest"

digest="$(echo "$manifest" | jq -r '.layers[0].digest')"
if [[ -z "$digest" || "$digest" == "null" ]]; then
    echo "error: could not find a layer digest in the manifest" >&2
    exit 1
fi

repo="${address%:*}"
repo="${repo%@*}"

echo
echo "=== YAML Definition ==="

tmp="$(mktemp)"
trap 'rm -f "$tmp"' EXIT
oras blob fetch --output - "${repo}@${digest}" >"$tmp"

# The layer's advertised mediaType may claim tar.gzip while the payload is
# actually plain gzipped YAML, so detect the real shape rather than trusting it.
if gzip -t "$tmp" 2>/dev/null; then
    gunzip -c "$tmp" >"${tmp}.d"
    mv "${tmp}.d" "$tmp"
fi

if tar -tf "$tmp" >/dev/null 2>&1; then
    tar -xOf "$tmp"
else
    cat "$tmp"
fi
