# Building the patched ScummVM

Windows players can skip this: the [download page](https://gk2remastered.org/download/) has a ready build.
Build it yourself on Linux or macOS, or if you'd rather not run our binary. To check that our binary was
built from this code, see [the public build](#the-public-build).

The patch is one new file pair in the SCI engine plus a few hooks
(`patches/scummvm-sci-hd-video.patch`). It applies to ScummVM commit
`55895ab0d3488bd574a5f36fa9faa660a93a5d15` (the base we tested; also in `manifest.json`). It needs the FFmpeg
libraries `libavformat`, `libavcodec`, `libswscale` and `libavutil`, with their headers, because stock
ScummVM has no decoder for HEVC.

## The short way

`scripts/build-scummvm.sh` clones ScummVM at the base commit, applies the patch, configures and builds:

```sh
scripts/build-scummvm.sh            # source in ./scummvm-src, the binary at ./scummvm-src/scummvm(.exe)
JOBS=8 scripts/build-scummvm.sh ~/src/scummvm-gk2
```

The build has only the SCI engine, which is all GK2 needs, so it takes minutes, not an hour.

## 1. Install the tools and FFmpeg

### Windows (tested): MSYS2

1. Install [MSYS2](https://www.msys2.org/) and open the **UCRT64** shell.
2. Install the packages:

   ```sh
   pacman -S --needed git make mingw-w64-ucrt-x86_64-toolchain mingw-w64-ucrt-x86_64-pkgconf \
     mingw-w64-ucrt-x86_64-SDL2 mingw-w64-ucrt-x86_64-ffmpeg \
     mingw-w64-ucrt-x86_64-freetype mingw-w64-ucrt-x86_64-fribidi mingw-w64-ucrt-x86_64-libpng \
     mingw-w64-ucrt-x86_64-libjpeg-turbo mingw-w64-ucrt-x86_64-zlib
   ```

   FFmpeg here is [mingw-w64-ffmpeg](https://packages.msys2.org/base/mingw-w64-ffmpeg) (we built with 9.0.2).
3. If MSYS2's git can't clone over HTTPS, clone with Git for Windows into the same folder first; the
   script uses an existing clone. Clone with LF line endings, or the patch won't apply:
   `git -c core.autocrlf=false clone https://github.com/scummvm/scummvm.git scummvm-src`.

The built `scummvm.exe` needs its DLLs from `/ucrt64/bin`. Run it from the UCRT64 shell, or copy the DLLs
next to it: `ldd scummvm.exe | grep -i ucrt64` lists them.

### Linux (untested by us)

- Debian / Ubuntu:

  ```sh
  sudo apt install git build-essential pkg-config libsdl2-dev \
    libavformat-dev libavcodec-dev libswscale-dev libavutil-dev \
    libfreetype-dev libfribidi-dev libpng-dev libjpeg-dev zlib1g-dev
  ```

- Fedora: `ffmpeg-free-devel` covers the FFmpeg libraries but leaves out some codecs; the HEVC decoder
  may need the full `ffmpeg-devel` from [RPM Fusion](https://rpmfusion.org/). Plus `SDL2-devel`,
  `freetype-devel`, `fribidi-devel`, `gcc-c++`, `make`.
- Arch: `sudo pacman -S --needed base-devel git sdl2 ffmpeg freetype2 fribidi`.

### macOS (untested by us)

Install the Xcode command-line tools (`xcode-select --install`) and [Homebrew](https://brew.sh/), then:

```sh
brew install pkg-config sdl2 ffmpeg freetype fribidi
```

([ffmpeg formula](https://formulae.brew.sh/formula/ffmpeg))

### Other FFmpeg builds

[ffmpeg.org/download.html](https://ffmpeg.org/download.html) lists builds for every platform. For Windows
outside MSYS2 there are the "shared" builds of [BtbN/FFmpeg-Builds](https://github.com/BtbN/FFmpeg-Builds/releases),
which include the DLLs, headers and libraries. We haven't built against them.

## 2. Build by hand

What the script does:

```sh
git -c core.autocrlf=false clone https://github.com/scummvm/scummvm.git && cd scummvm
git checkout 55895ab0d3488bd574a5f36fa9faa660a93a5d15
git apply /path/to/patches/scummvm-sci-hd-video.patch
CXXFLAGS="-DUSE_SCI_HD_VIDEO $(pkg-config --cflags libavformat libavcodec libswscale libavutil)" \
LIBS="$(pkg-config --libs libavformat libavcodec libswscale libavutil)" \
  ./configure --disable-all-engines --enable-engine=sci,sci32 --enable-release --disable-detection-full
make -j8
```

- Without `-DUSE_SCI_HD_VIDEO` the patch compiles to nothing and you get stock ScummVM.
- `--disable-detection-full` keeps the build small; drop the engine flags to build every engine.
- Newer ScummVM commits will probably take the patch too (`git apply --check` tells you), but we only
  tested the base commit.

## 3. Check it

Follow [INSTALL.md](INSTALL.md) from step 2 with your build. The opening credits (movie 10010) should play in
HD, and `scummvm.log` shouldn't have any `HD video:` warnings.

## The public build

The Windows download is built by [.github/workflows/build-windows.yml](../.github/workflows/build-windows.yml)
on GitHub's own Windows machines, not on ours. It does what this page describes: installs the MSYS2 packages,
runs `scripts/build-scummvm.sh` and `scripts/package-windows.sh`, and checks that the packaged `scummvm.exe`
starts with only its own DLLs. The run's full log is public under
[Actions](https://github.com/DShaience/GabrielKnight2-Remaster/actions).

A tag `v<version>` starts a release build. It also:

- signs an **attestation**: a record, signed by GitHub, that this workflow at this commit made these exact
  files;
- publishes a [release](https://github.com/DShaience/GabrielKnight2-Remaster/releases) with the zip, the
  library sources zip, their `.sha256` files and `verify.ps1`.

### Check a download was built here

With the [GitHub CLI](https://cli.github.com/), signed in (`gh auth login`):

```sh
gh attestation verify ScummVM-GK2-HD-<version>-win64.zip -R DShaience/GabrielKnight2-Remaster
```

It succeeds (exit code 0) only for a file this repo's workflow built; a file that was changed, or built
anywhere else, fails. To see where it was built, add `--format json`: the certificate names the repo, the
commit (`sourceRepositoryDigest`), the tag and the workflow run (`runInvocationURI`). Without the CLI, compare the file's SHA-256 with the `.sha256` on the release page, whose
files the attestation covers. `BUILD.txt` in the zip names the commit and the run, and `library-sources.txt`
names the version of every bundled library.

The build isn't bit-for-bit reproducible: MSYS2 updates its packages, so a rebuild later can pick up newer
FFmpeg or SDL versions. The attestation and `BUILD.txt` say exactly what was used.

The 0.1.0 preview was built on our machine, before the workflow existed: it has no attestation.

