#!/usr/bin/env bash
# Build ScummVM with the GK2 HD video patch.
#
#   scripts/build-scummvm.sh [source dir]      (default: ./scummvm-src)
#
# Windows: run it in an MSYS2 UCRT64 shell. Linux/macOS: any shell with git, a C++ compiler,
# SDL2 and the FFmpeg development libraries (see docs/BUILDING.md).
# Environment: JOBS (parallel jobs, default: all cores).
set -euo pipefail

SCUMMVM_COMMIT=55895ab0d3488bd574a5f36fa9faa660a93a5d15    # keep in step with manifest.json
REPO_DIR="$(cd "$(dirname "$0")/.." && pwd)"
PATCH="$REPO_DIR/patches/scummvm-sci-hd-video.patch"
SRC="${1:-scummvm-src}"
JOBS="${JOBS:-$(getconf _NPROCESSORS_ONLN 2>/dev/null || echo 4)}"

if [ ! -d "$SRC/.git" ]; then
	# LF endings: with Windows line endings the patch does not apply
	git -c core.autocrlf=false clone --filter=blob:none --no-checkout https://github.com/scummvm/scummvm.git "$SRC"
	git -C "$SRC" config core.autocrlf false
fi
git -C "$SRC" checkout -q "$SCUMMVM_COMMIT"

if git -C "$SRC" apply --reverse --check "$PATCH" 2>/dev/null; then
	echo "Patch already applied."
else
	git -C "$SRC" apply "$PATCH" || {
		echo "The patch does not apply. A clone with Windows line endings (core.autocrlf=true) is the usual cause:" >&2
		echo "  git -C $SRC config core.autocrlf false && git -C $SRC rm -q --cached -r . && git -C $SRC reset -q --hard" >&2
		exit 1
	}
fi

FFMPEG_LIBS="$(pkg-config --libs libavformat libavcodec libswscale libavutil 2>/dev/null || echo "-lavformat -lavcodec -lswscale -lavutil")"
FFMPEG_CFLAGS="$(pkg-config --cflags libavformat libavcodec libswscale libavutil 2>/dev/null || true)"

cd "$SRC"
CXXFLAGS="-DUSE_SCI_HD_VIDEO $FFMPEG_CFLAGS" LIBS="$FFMPEG_LIBS" \
	./configure --disable-all-engines --enable-engine=sci,sci32 --enable-release --disable-detection-full
make -j"$JOBS"
echo "Built: $(pwd)/scummvm$( [ -f scummvm.exe ] && echo .exe )"
