#!/usr/bin/env bash
# Validate the staged Arch launcher without building or opening SnipeLight.
set -euo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
stage="$work/source"
dst="$work/dist"
base=snipelight-0.0.1-nightly.1-linux-x86_64
mkdir -p "$stage/bin" "$dst" "$work/extract"

# A local argv/env recorder stands in for the compiled binaries. It never opens a UI.
cat >"$stage/bin/snipelight" <<'RECORDER'
#!/bin/sh
printf 'CONFIG=<%s>\n' "${SNIPELIGHT_CONFIG_DIR-<unset>}"
printf 'LIBRARY=<%s>\n' "${SNIPELIGHT_LIBRARY-<unset>}"
for arg in "$@"; do
  printf '<%s>\n' "$arg"
done
RECORDER
chmod 755 "$stage/bin/snipelight"
cp "$stage/bin/snipelight" "$stage/bin/snipelight-cli"
# A minimal FHS share tree, so the Nightly desktop/metainfo/icon rewrite is exercised.
mkdir -p "$stage/share/applications" "$stage/share/metainfo" "$stage/share/icons/hicolor/256x256/apps"
cat >"$stage/share/applications/com.snipebrowser.snipelight.desktop" <<'DESKTOP'
[Desktop Entry]
Type=Application
Name=SnipeLight
Exec=snipelight %F
Icon=com.snipebrowser.snipelight
StartupWMClass=com.snipebrowser.snipelight
MimeType=image/jpeg;
DESKTOP
cat >"$stage/share/metainfo/com.snipebrowser.snipelight.metainfo.xml" <<'XML'
<?xml version="1.0" encoding="UTF-8"?>
<component type="desktop-application">
  <id>com.snipebrowser.snipelight</id>
  <name>SnipeLight</name>
  <launchable type="desktop-id">com.snipebrowser.snipelight.desktop</launchable>
  <icon type="stock">com.snipebrowser.snipelight</icon>
  <provides><binary>snipelight</binary></provides>
</component>
XML
: >"$stage/share/icons/hicolor/256x256/apps/com.snipebrowser.snipelight.png"

bash "$HERE/nightly-arch-tar.sh" "$stage" "$work/stage" "$dst" "$base"
tar -xzf "$dst/$base.tar.gz" -C "$work/extract"
bin="$work/extract/$base/bin"
# Simulate the existing Arch bin-tree copy and public launcher rename.
mkdir -p "$work/installed"
cp -R "$bin" "$work/installed/bin"
bin="$work/installed/bin"
mv "$bin/snipelight" "$bin/snipelight-nightly"
mv "$bin/snipelight-cli" "$bin/snipelight-nightly-cli"

# Canonical com.snipebrowser.snipelight IDs stay intact so arch-package.sh performs the single
# nightly rename cleanly, while the hicolor icon payload is swapped to the Nightly badge icon.
app_id=com.snipebrowser.snipelight
share="$work/extract/$base/share"
test -f "$share/applications/$app_id.desktop"
test ! -e "$share/applications/$app_id.nightly-v1.desktop"
test -f "$share/metainfo/$app_id.metainfo.xml"
test ! -e "$share/metainfo/$app_id.nightly-v1.metainfo.xml"
test -f "$share/icons/hicolor/256x256/apps/$app_id.png"
cmp "$HERE/../../assets/app-icon/snipelight-nightly.png" "$share/icons/hicolor/256x256/apps/$app_id.png"

test ! -e "$stage/bin/.snipelight-nightly"
cmp "$stage/bin/snipelight" "$bin/.snipelight-nightly/snipelight"
cmp "$stage/bin/snipelight-cli" "$bin/.snipelight-nightly/snipelight-cli"
export HOME="$work/home with space"
unset XDG_DATA_HOME SNIPELIGHT_CONFIG_DIR SNIPELIGHT_LIBRARY
expect() {
  expected="$1"
  shift
  actual="$(PATH="$bin:$PATH" snipelight-nightly "$@")"
  if [[ "$actual" != "$expected" ]]; then
    printf 'expected:\n%s\nactual:\n%s\n' "$expected" "$actual" >&2
    exit 1
  fi
}
# The GUI starts through the Nightly launch profile: one folder decision, made by the launcher.
profile="$HOME/.local/share/snipelight-nightly"
expect "$(printf 'CONFIG=<<unset>>\nLIBRARY=<<unset>>\n<--launch-profile>\n<nightly-v1>\n<--profile-root>\n<%s>\n<-->\n<photo with spaces.dng>\n<--other-name.dng>\n' "$profile")" \
  'photo with spaces.dng' '--other-name.dng'
export XDG_DATA_HOME="$work/xdg with space"
profile="$XDG_DATA_HOME/snipelight-nightly"
expect "$(printf 'CONFIG=<<unset>>\nLIBRARY=<<unset>>\n<--launch-profile>\n<nightly-v1>\n<--profile-root>\n<%s>\n<-->\n<sample.dng>\n' "$profile")" sample.dng
# A bare query is answered by the binary as usual, with no profile tokens and no env written.
expect "$(printf 'CONFIG=<<unset>>\nLIBRARY=<<unset>>\n<--version>\n')" --version
expect "$(printf 'CONFIG=<<unset>>\nLIBRARY=<<unset>>\n<-V>\n')" -V
# The Launcher's own form arrives already shaped: its profile root wins and nothing is added.
expect "$(printf 'CONFIG=<<unset>>\nLIBRARY=<<unset>>\n<--launch-profile>\n<nightly-v1>\n<--profile-root>\n</launcher/profiles/snipelight>\n<--version>\n')" \
  --launch-profile nightly-v1 --profile-root /launcher/profiles/snipelight --version
# An inherited stable variable is passed through untouched (the nightly build refuses it), never
# silently reinterpreted as the profile.
SNIPELIGHT_CONFIG_DIR="$work/explicit with space" expect \
  "$(printf 'CONFIG=<%s>\nLIBRARY=<<unset>>\n<--launch-profile>\n<nightly-v1>\n<--profile-root>\n<%s>\n<-->\n<sample.dng>\n' "$work/explicit with space" "$profile")" sample.dng

# The headless CLI takes the same profile through its two host variables.
cli_actual=$(PATH="$bin:$PATH" snipelight-nightly-cli calibrate)
cli_expected=$(printf 'CONFIG=<%s>\nLIBRARY=<%s>\n<calibrate>\n' "$profile/Settings" "$profile/Library")
if [[ "$cli_actual" != "$cli_expected" ]]; then
  printf 'expected:\n%s\nactual:\n%s\n' "$cli_expected" "$cli_actual" >&2
  exit 1
fi
cli_actual=$(SNIPELIGHT_CONFIG_DIR="$work/cli settings" SNIPELIGHT_LIBRARY="$work/cli library" PATH="$bin:$PATH" snipelight-nightly-cli calibrate)
cli_expected=$(printf 'CONFIG=<%s>\nLIBRARY=<%s>\n<calibrate>\n' "$work/cli settings" "$work/cli library")
if [[ "$cli_actual" != "$cli_expected" ]]; then
  printf 'expected:\n%s\nactual:\n%s\n' "$cli_expected" "$cli_actual" >&2
  exit 1
fi

echo "PASS: Arch Nightly handoff isolates the profile and preserves launch arguments"
