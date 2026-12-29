#!/usr/bin/env bash
# Publica GCompris.ipa (del job app) como la release "latest", que el NAS (ios-signer) firma e
# instala en el iPad. ios-signer saca el número de compilación del título.
set -euo pipefail

sha256sum --check GCompris.ipa.sha256
gh release delete latest --yes --cleanup-tag 2>/dev/null || true
gh release create latest GCompris.ipa GCompris.ipa.sha256 \
  --title "Build $GITHUB_RUN_NUMBER" \
  --notes "Commit $GITHUB_SHA" \
  --target "$GITHUB_SHA"
