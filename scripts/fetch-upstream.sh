#!/usr/bin/env bash
# Descarga GCompris en upstream/ (la versión de upstream.env) y le aplica los parches.
set -euo pipefail
cd "$(dirname "$0")/.."
source upstream.env

rm -rf upstream
git -c advice.detachedHead=false clone -q --depth 1 -b "$UPSTREAM_TAG" \
  --recurse-submodules --shallow-submodules "$UPSTREAM_URL" upstream

commit=$(git -C upstream rev-parse HEAD)
if [ "$commit" != "$UPSTREAM_COMMIT" ]; then
  echo "La etiqueta $UPSTREAM_TAG apunta a $commit, no a $UPSTREAM_COMMIT" >&2
  exit 1
fi

for patch in patches/*.patch; do
  echo "Parche: $patch"
  git -C upstream apply "../$patch"
done
