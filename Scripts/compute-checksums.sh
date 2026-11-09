#!/usr/bin/env bash
# Writes Artifacts/checksums.txt for optional Artifactory url+checksum Package.swift migration.
set -euo pipefail

SPM="$(cd "$(dirname "$0")/.." && pwd)"
OUT="$SPM/Artifacts/checksums.txt"

{
  echo "# Generated $(date -u +"%Y-%m-%dT%H:%M:%SZ")"
  echo "# swift package compute-checksum <file>"
  find "$SPM/Artifacts" -name '*.zip' | sort | while read -r z; do
    rel="${z#$SPM/}"
    sum=$(swift package compute-checksum "$z")
    echo "$rel $sum"
  done
} > "$OUT"

echo "Wrote $OUT"
