#!/bin/sh
# Builds in a temporary folder (cloud-synced folders can break signing), then installs.
set -e
DIR="$(cd "$(dirname "$0")" && pwd)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
"$DIR/build.sh" "$TMP"
pkill -x QuickOCR || true
rm -rf /Applications/QuickOCR.app
ditto "$TMP/QuickOCR.app" /Applications/QuickOCR.app
open /Applications/QuickOCR.app
echo "Installed. Press Option+S to capture."
