#!/usr/bin/env bash
# Package a Windows build made by build-scummvm.sh into the release zip (MSYS2 UCRT64 shell).
#
#   scripts/package-windows.sh <scummvm source dir> [library sources dir]
#
# Writes dist/build/ScummVM-GK2-HD-<version>-win64.zip (version from manifest.json) and prints its
# SHA-256 and size for manifest.json. The zip lists the MSYS2 package of every bundled DLL in
# library-sources.txt. The GPL asks us to offer the source of those libraries too: the script
# downloads the source package of each into [library sources dir] (default dist/build/library-sources,
# kept between runs) and writes dist/build/ScummVM-GK2-HD-<version>-win64-library-sources.zip, to be
# published next to the build.
set -euo pipefail

REPO_DIR="$(cd "$(dirname "$0")/.." && pwd)"
SRC="$(cd "${1:?usage: package-windows.sh <scummvm source dir> [library sources dir]}" && pwd)"
LIBSRC="${2:-$REPO_DIR/dist/build/library-sources}"
VERSION="$(sed -n 's/^  "version": "\(.*\)",$/\1/p' "$REPO_DIR/manifest.json")"
NAME="ScummVM-GK2-HD-$VERSION-win64"
BUILD="$REPO_DIR/dist/build"
OUT="$BUILD/$NAME"

[ -f "$SRC/scummvm.exe" ] || { echo "No scummvm.exe in $SRC: build it first." >&2; exit 1; }
rm -rf "$OUT" "$BUILD/$NAME.zip" "$BUILD/$NAME-library-sources.zip"
mkdir -p "$OUT/source"

# The exe carries the themes and engine data as resources; add the DLLs it loads from MSYS2.
cp "$SRC/scummvm.exe" "$OUT/"
strip "$OUT/scummvm.exe"
ldd "$OUT/scummvm.exe" | awk '/\/ucrt64\// {print $3}' | sort -u | xargs -I{} cp {} "$OUT/"

# The MSYS2 package (and its source package) behind every DLL.
{
	echo "MSYS2 UCRT64 packages of the bundled DLLs: package version, source package"
	echo "Sources: https://repo.msys2.org/mingw/sources/<source package>, or"
	echo "$NAME-library-sources.zip next to this build."
	echo
	for f in "$OUT"/*.dll; do pacman -Qqo "/ucrt64/bin/$(basename "$f")"; done | sort -u | while read -r pkg; do
		ver="$(pacman -Q "$pkg" | cut -d' ' -f2)"
		base="$(sed -n '/^%BASE%/{n;p}' "/var/lib/pacman/local/$pkg-$ver/desc")"
		echo "$pkg $ver  $base-$ver.src.tar.zst"
	done
} > "$OUT/library-sources.txt"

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

# The library sources: fetch what is missing, check every file, zip them (stored: they are compressed).
mkdir -p "$LIBSRC" "$BUILD/$NAME-library-sources"
awk 'NF == 3 {print $3}' "$OUT/library-sources.txt" | sort -u | while read -r f; do
	[ -s "$LIBSRC/$f" ] || curl -sfL -o "$LIBSRC/$f" "https://repo.msys2.org/mingw/sources/$f" \
		|| { echo "Source package not found: $f" >&2; exit 1; }
	zstd -tq "$LIBSRC/$f"
	cp "$LIBSRC/$f" "$BUILD/$NAME-library-sources/"
done
cp "$OUT/library-sources.txt" "$OUT/SOURCE.txt" "$BUILD/$NAME-library-sources/"
(cd "$BUILD" && bsdtar --options zip:compression=store -a -cf "$NAME-library-sources.zip" "$NAME-library-sources")
rm -rf "$BUILD/$NAME-library-sources"
echo "dlls: $(ls "$OUT"/*.dll | wc -l)"
echo "file: $BUILD/$NAME.zip"
echo "size_bytes: $(stat -c %s "$BUILD/$NAME.zip")"
echo "sha256: $(sha256sum "$BUILD/$NAME.zip" | cut -d' ' -f1)"
echo "sources: $BUILD/$NAME-library-sources.zip $(stat -c %s "$BUILD/$NAME-library-sources.zip") $(sha256sum "$BUILD/$NAME-library-sources.zip" | cut -d' ' -f1)"
