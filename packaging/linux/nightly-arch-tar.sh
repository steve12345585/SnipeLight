#!/usr/bin/env bash
# Stage the SnipeLight Nightly-only handoff for the Arch packager.
set -euo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
source_tree="$1"
work="$2"
destination="$3"
basename="$4"
stage="$work/$basename"

mkdir -p "$work"
cp -R "$source_tree" "$stage"
mkdir "$stage/bin/.snipelight-nightly"
mv "$stage/bin/snipelight" "$stage/bin/.snipelight-nightly/snipelight"
mv "$stage/bin/snipelight-cli" "$stage/bin/.snipelight-nightly/snipelight-cli"
cp "$here/nightly-arch-launch.sh" "$stage/bin/snipelight"
cp "$here/nightly-arch-launch.sh" "$stage/bin/snipelight-cli"
chmod 755 "$stage/bin/snipelight" "$stage/bin/snipelight-cli"

# Leave share/ at the canonical com.snipebrowser.snipelight IDs so arch-package.sh derives
# com.snipebrowser.snipelight.nightly and performs the nightly renames cleanly without double-suffixing.
# Swap the hicolor icon content to the Nightly badge under the canonical name so arch-package.sh
# renames it to com.snipebrowser.snipelight.nightly.png.
app_id=com.snipebrowser.snipelight
if [ -d "$stage/share/icons/hicolor" ]; then
  nightly_icon="$here/../../assets/app-icon/snipelight-nightly.png"
  if [ -f "$nightly_icon" ]; then
    rm -rf "$stage/share/icons/hicolor"
    install -Dm644 "$nightly_icon" "$stage/share/icons/hicolor/256x256/apps/$app_id.png"
  fi
fi
tar -C "$work" -czf "$destination/$basename.tar.gz" "$basename"
echo "wrote $destination/$basename.tar.gz"
