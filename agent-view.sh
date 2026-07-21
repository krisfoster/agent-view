#!/usr/bin/env bash
set -euo pipefail

usage() {
    echo "Usage: $(basename "$0") <oci-agent-address>" >&2
    echo "Fetches the manifest and latest YAML definition for a Docker agent from an OCI registry." >&2
    exit 2
}

[[ $# -eq 1 ]] || usage

if ! command -v obas >/dev/null 2>&1; then
    echo "error: 'obas' is not installed or not on PATH" >&2
    exit 1
fi

address="$1"

echo "=== Manifest ==="
obas manifest "$address"

echo
echo "=== YAML Definition ==="
obas fetch "$address"
