#!/usr/bin/env bash
# Package a Windows build made by build-scummvm.sh into the release zip (MSYS2 UCRT64 shell).
#
#   scripts/package-windows.sh <scummvm source dir> [library sources dir]
#
# Writes dist/build/ScummVM-GK2-HD-<version>-win64.zip (version from manifest.json, or $VERSION), a
# .sha256 file for each zip, and prints SHA-256 and size for manifest.json. BUILD.txt in the zip says where
# it was built: the GitHub Actions run (see .github/workflows/build-windows.yml) or "on a local machine". The zip lists the MSYS2 package of every bundled DLL in
# library-sources.txt. The GPL asks us to offer the source of those libraries too: the script
# downloads the source package of each into [library sources dir] (default dist/build/library-sources,
# kept between runs) and writes dist/build/ScummVM-GK2-HD-<version>-win64-library-sources.zip, to be
# published next to the build.
set -euo pipefail

REPO_DIR="$(cd "$(dirname "$0")/.." && pwd)"
SRC="$(cd "${1:?usage: package-windows.sh <scummvm source dir> [library sources dir]}" && pwd)"
LIBSRC="${2:-$REPO_DIR/dist/build/library-sources}"
VERSION="${VERSION:-$(sed -n 's/^  "version": "\(.*\)",$/\1/p' "$REPO_DIR/manifest.json")}"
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
# Newer MSYS2 ships SDL2 as sdl2-compat, whose SDL2.dll loads SDL3.dll at run time: ldd can't see that.
if [ -f /ucrt64/bin/SDL3.dll ] && pacman -Qqo /ucrt64/bin/SDL2.dll | grep -q compat; then
	cp /ucrt64/bin/SDL3.dll "$OUT/"
	ldd "$OUT/SDL3.dll" | awk '/\/ucrt64\// {print $3}' | sort -u | xargs -r -I{} cp -n {} "$OUT/"
fi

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

# Where this build came from.
COMMIT="$(git -C "$REPO_DIR" rev-parse HEAD)"
{
	echo "ScummVM for GK2 HD $VERSION, Windows 64-bit"
	echo "Repo commit:    $COMMIT"
	echo "ScummVM commit: $(git -C "$SRC" rev-parse HEAD)"
	echo "Patch SHA-256:  $(sha256sum "$REPO_DIR/patches/scummvm-sci-hd-video.patch" | cut -d' ' -f1)"
	echo "FFmpeg:         $(pacman -Q mingw-w64-ucrt-x86_64-ffmpeg | cut -d' ' -f2), SDL: $(pacman -Qqo /ucrt64/bin/SDL2.dll | xargs pacman -Q)$( [ -f "$OUT/SDL3.dll" ] && echo ", $(pacman -Qqo /ucrt64/bin/SDL3.dll | xargs pacman -Q)" )"
	if [ -n "${GITHUB_RUN_ID:-}" ]; then
		echo "Built by:       GitHub Actions, $GITHUB_SERVER_URL/$GITHUB_REPOSITORY/actions/runs/$GITHUB_RUN_ID"
	else
		echo "Built by:       a local machine (not the public build)"
	fi
	echo "Built on:       $(date -u +%Y-%m-%dT%H:%M:%SZ)"
} | sed 's/$/\r/' > "$OUT/BUILD.txt"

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
(cd "$BUILD" && for z in "$NAME.zip" "$NAME-library-sources.zip"; do sha256sum "$z" > "$z.sha256"; done)

# Notes for the release page (used by the workflow).
{
	echo "Unofficial build of ScummVM with the GK2 HD movie patch, Windows 64-bit. Not made or supported by the ScummVM team."
	echo
	echo "- Built by this repo's workflow from commit $COMMIT, ScummVM $(git -C "$SRC" rev-parse --short HEAD) + \`patches/scummvm-sci-hd-video.patch\`."
	echo "- \`$NAME.zip\`: unzip anywhere, start \`GK2-HD.bat\`. Install guide: [docs/INSTALL.md](https://github.com/${GITHUB_REPOSITORY:-DShaience/GabrielKnight2-Remaster}/blob/$COMMIT/docs/INSTALL.md)."
	echo "- \`$NAME-library-sources.zip\`: the source packages of the bundled DLLs (FFmpeg, SDL and their dependencies)."
	echo "- \`verify.ps1\`: checks the HD video pack after unzipping."
	echo
	echo "Check a file was built here: \`gh attestation verify <file> -R ${GITHUB_REPOSITORY:-DShaience/GabrielKnight2-Remaster}\`, or compare its SHA-256 with the \`.sha256\` file."
	echo
	echo "The HD video pack is downloaded separately: https://gk2remastered.org/download/"
} > "$BUILD/RELEASE_NOTES.md"
echo "dlls: $(ls "$OUT"/*.dll | wc -l)"
echo "file: $BUILD/$NAME.zip"
echo "size_bytes: $(stat -c %s "$BUILD/$NAME.zip")"
echo "sha256: $(sha256sum "$BUILD/$NAME.zip" | cut -d' ' -f1)"
echo "sources: $BUILD/$NAME-library-sources.zip $(stat -c %s "$BUILD/$NAME-library-sources.zip") $(sha256sum "$BUILD/$NAME-library-sources.zip" | cut -d' ' -f1)"
