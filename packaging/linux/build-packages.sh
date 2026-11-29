#!/usr/bin/env bash
# Packages the Linux release build of Timer LiDUC as:
#   - timer-liduc-v<version>-linux-x64.tar.gz  (raw bundle)
#   - timer-liduc-v<version>-linux-x64.deb      (Debian / Ubuntu)
#   - timer-liduc-v<version>-linux-x64.AppImage (any distribution)
#
# Usage, from the project root, after `flutter build linux --release`:
#   packaging/linux/build-packages.sh <version> [output-dir]
#
# Needs dpkg-deb, and network access to download appimagetool.
set -euo pipefail

VERSION="${1:?usage: build-packages.sh <version> [output-dir]}"
OUT="$(mkdir -p "${2:-dist}" && cd "${2:-dist}" && pwd)"
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
BUNDLE="$ROOT/build/linux/x64/release/bundle"
APP_ID="com.lordyhas.timer_debate"
BINARY="timer_debate"
ICON="$ROOT/web/icons/Icon-512.png"
DESKTOP="$HERE/timer-liduc.desktop"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

[ -x "$BUNDLE/$BINARY" ] || { echo "Missing $BUNDLE/$BINARY: run flutter build linux --release first." >&2; exit 1; }

# 1. tar.gz of the bundle, in a timer-liduc/ folder.
cp -r "$BUNDLE" "$WORK/timer-liduc"
tar -czf "$OUT/timer-liduc-v$VERSION-linux-x64.tar.gz" -C "$WORK" timer-liduc

# 2. .deb: the bundle in /opt/timer-liduc, a launcher in /usr/bin, a menu entry
#    and an icon.
DEB="$WORK/deb"
mkdir -p "$DEB/DEBIAN" "$DEB/opt" "$DEB/usr/bin" \
  "$DEB/usr/share/applications" "$DEB/usr/share/icons/hicolor/512x512/apps"
cp -r "$BUNDLE" "$DEB/opt/timer-liduc"
ln -s "/opt/timer-liduc/$BINARY" "$DEB/usr/bin/timer-liduc"
sed "s|^Exec=.*|Exec=/opt/timer-liduc/$BINARY|" "$DESKTOP" \
  > "$DEB/usr/share/applications/$APP_ID.desktop"
cp "$ICON" "$DEB/usr/share/icons/hicolor/512x512/apps/$APP_ID.png"
cat > "$DEB/DEBIAN/control" <<EOF
Package: timer-liduc
Version: $VERSION
Section: utils
Priority: optional
Architecture: amd64
Depends: libgtk-3-0 | libgtk-3-0t64
Maintainer: lordyhas <lordyhas@users.noreply.github.com>
Homepage: https://github.com/lordyhas/timer_debate
Description: Canadian parliamentary debate timer (LiDUC)
 Times every speech of a LiDUC debate round, shows protected time and
 when points of information are allowed, with a POI stopwatch.
EOF
dpkg-deb --build --root-owner-group "$DEB" "$OUT/timer-liduc-v$VERSION-linux-x64.deb"

# 3. AppImage: the bundle at the root of the AppDir, started by AppRun.
APPDIR="$WORK/TimerLiDUC.AppDir"
cp -r "$BUNDLE" "$APPDIR"
cp "$DESKTOP" "$APPDIR/$APP_ID.desktop"
cp "$ICON" "$APPDIR/$APP_ID.png"
cat > "$APPDIR/AppRun" <<EOF
#!/bin/sh
HERE="\$(dirname "\$(readlink -f "\$0")")"
exec "\$HERE/$BINARY" "\$@"
EOF
chmod +x "$APPDIR/AppRun"
TOOL="$WORK/appimagetool"
curl -fsSL -o "$TOOL" \
  https://github.com/AppImage/appimagetool/releases/download/continuous/appimagetool-x86_64.AppImage
chmod +x "$TOOL"
# Extract-and-run: CI runners have no FUSE.
APPIMAGE_EXTRACT_AND_RUN=1 ARCH=x86_64 "$TOOL" --no-appstream "$APPDIR" \
  "$OUT/timer-liduc-v$VERSION-linux-x64.AppImage"

ls -la "$OUT"
