#!/usr/bin/env bash
set -uo pipefail

package_file=${1:-package.json}
problems=0

fail() {
  printf '%s\n' "$1" >&2
  problems=$((problems + 1))
}

semver_pattern='^(0|[1-9][0-9]*)[.](0|[1-9][0-9]*)[.](0|[1-9][0-9]*)(-((0|[1-9][0-9]*|[0-9A-Za-z-]*[A-Za-z-][0-9A-Za-z-]*)([.](0|[1-9][0-9]*|[0-9A-Za-z-]*[A-Za-z-][0-9A-Za-z-]*))*))?([+][0-9A-Za-z-]+([.][0-9A-Za-z-]+)*)?$'

# Every VisiCore pack ships its manifest, README and Apache 2.0 license; pipeline names are up to the pack.
for required_file in package.json README.md LICENSE; do
  if [[ ! -f "$required_file" ]]; then
    fail "$required_file: required file is missing"
  fi
done
if [[ ! -d default ]]; then
  fail "default/: required directory is missing"
fi

if ! command -v jq >/dev/null 2>&1; then
  fail "jq is required to validate package.json"
elif [[ ! -f "$package_file" ]]; then
  fail "$package_file: package manifest is missing"
elif ! jq -e . "$package_file" >/dev/null 2>&1; then
  fail "$package_file: invalid JSON"
else
  for field in name version displayName description; do
    if ! jq -e --arg field "$field" '(.[$field] | type == "string" and length > 0)' "$package_file" >/dev/null 2>&1; then
      fail "$package_file: required field '$field' must be a non-empty string"
    fi
  done

  version=$(jq -r 'if (.version | type) == "string" then .version else "" end' "$package_file")
  if [[ -n "$version" && ! "$version" =~ $semver_pattern ]]; then
    fail "$package_file: version '$version' is not valid semver"
  fi
fi

if ! command -v yq >/dev/null 2>&1; then
  fail "yq is required to validate YAML files under default/"
elif [[ -d default ]]; then
  while IFS= read -r -d '' yaml_file; do
    if ! yq '.' "$yaml_file" >/dev/null 2>&1; then
      fail "$yaml_file: invalid YAML"
    fi
  done < <(find default -type f \( -name '*.yml' -o -name '*.yaml' \) -print0)
fi

if (( problems > 0 )); then
  exit 1
fi

printf '%s\n' "Pack structure validation passed."
