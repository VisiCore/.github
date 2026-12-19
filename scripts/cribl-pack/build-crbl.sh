#!/usr/bin/env bash
set -euo pipefail

if ! command -v jq >/dev/null 2>&1; then
  printf '%s\n' "jq is required to build the pack" >&2
  exit 1
fi

name=$(jq -er '.name | strings | select(length > 0)' package.json)
version=$(jq -er '.version | strings | select(length > 0)' package.json)

if [[ ! "$name" =~ ^[A-Za-z0-9][A-Za-z0-9-]*$ ]]; then
  printf '%s\n' "package.json: name must contain only letters, numbers, and hyphens" >&2
  exit 1
fi

archive="build/$name-$version.crbl"
mkdir -p build

# data/ is optional; everything else is required by validate-pack.sh.
inputs=(default package.json README.md LICENSE)
if [[ -d data ]]; then
  inputs=(data "${inputs[@]}")
fi

tar --sort=name --mtime='@0' --owner=0 --group=0 --numeric-owner -cf - \
  "${inputs[@]}" | gzip -n > "$archive"

printf '%s\n' "$archive"
