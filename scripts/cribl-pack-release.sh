#!/usr/bin/env bash
# Releases the Cribl pack in the current directory. When the version in
# package.json has no GitHub release yet, it builds the .crbl, creates release
# v<version> with it, and, when DISPENSARY is true, uploads it to the Cribl
# Packs Dispensary. Run by .github/workflows/cribl-pack-release.yml.
set -euo pipefail

VERSION=$(jq -r .version package.json)
if gh release view "v$VERSION" > /dev/null 2>&1; then
  echo "v$VERSION is already released."
  exit 0
fi

CRBL="$RUNNER_TEMP/$(jq -r .name package.json)-$VERSION.crbl"
tar --exclude-vcs --exclude=./.github -czf "$CRBL" .
gh release create "v$VERSION" "$CRBL" --target "$GITHUB_SHA" --generate-notes

if [ "$DISPENSARY" = true ]; then
  # A version with -staging in it goes to the staging Dispensary.
  if [[ "$VERSION" == *-staging* ]]; then
    ENDPOINT=$DISPENSARY_ENDPOINT_STAGING
    TOKEN=$PACKS_API_TOKEN_STAGING
  else
    ENDPOINT=$DISPENSARY_ENDPOINT
    TOKEN=$PACKS_API_TOKEN
  fi
  curl --fail --location "$ENDPOINT/$REPO_NAME" \
    --header "Authorization: Bearer $TOKEN" \
    --form "file=@$CRBL"
fi
