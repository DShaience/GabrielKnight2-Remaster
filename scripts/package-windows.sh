#!/usr/bin/env bash
# Package a Windows build made by build-scummvm.sh into the release zip (MSYS2 UCRT64 shell).
#
#   scripts/package-windows.sh <scummvm source dir>
#
# Writes dist/build/ScummVM-GK2-HD-<version>-win64.zip (version from manifest.json) and prints its
# SHA-256 and size for manifest.json.
set -euo pipefail

REPO_DIR="$(cd "$(dirname "$0")/.." && pwd)"
SRC="$(cd "${1:?usage: package-windows.sh <scummvm source dir>}" && pwd)"
VERSION="$(sed -n 's/^  "version": "\(.*\)",$/\1/p' "$REPO_DIR/manifest.json")"
NAME="ScummVM-GK2-HD-$VERSION-win64"
BUILD="$REPO_DIR/dist/build"
OUT="$BUILD/$NAME"

[ -f "$SRC/scummvm.exe" ] || { echo "No scummvm.exe in $SRC: build it first." >&2; exit 1; }
rm -rf "$OUT" "$BUILD/$NAME.zip"
mkdir -p "$OUT/source"

# The exe carries the themes and engine data as resources; add the DLLs it loads from MSYS2.
cp "$SRC/scummvm.exe" "$OUT/"
strip "$OUT/scummvm.exe"
ldd "$OUT/scummvm.exe" | awk '/\/ucrt64\// {print $3}' | sort -u | xargs -I{} cp {} "$OUT/"

# Licences (ScummVM's own, as its Windows packages ship them) and the source of this build.
cp "$SRC/COPYING" "$OUT/COPYING.txt"
cp "$SRC/COPYRIGHT" "$OUT/COPYRIGHT.txt"
mkdir -p "$OUT/LICENSES"
cp "$SRC"/LICENSES/* "$OUT/LICENSES/"
cp "$REPO_DIR/patches/scummvm-sci-hd-video.patch" "$REPO_DIR/scripts/build-scummvm.sh" "$OUT/source/"
cp "$REPO_DIR/dist/SOURCE.txt" "$OUT/SOURCE.txt"
cp "$REPO_DIR/dist/README.txt" "$OUT/README-GK2-HD.txt"
sed 's/\r*$/\r/' "$REPO_DIR/dist/GK2-HD.bat" > "$OUT/GK2-HD.bat"

(cd "$BUILD" && bsdtar -a -cf "$NAME.zip" "$NAME")
echo "dlls: $(ls "$OUT"/*.dll | wc -l)"
echo "file: $BUILD/$NAME.zip"
echo "size_bytes: $(stat -c %s "$BUILD/$NAME.zip")"
echo "sha256: $(sha256sum "$BUILD/$NAME.zip" | cut -d' ' -f1)"
