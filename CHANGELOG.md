# Changelog

Two things are released: the patched ScummVM (versions 0.x, `manifest.json` → `version`) and the HD video
pack (`downloads.video_pack.version`).

## Video pack 1.2.0 (2 January 2027)

- Adds `VIDEOS-NOTICE.txt`, the videos' terms of use, also listed in `SHA256SUMS.txt`. The 763 videos are
  unchanged: the same files, with the same checksums, as in 1.1.3. If you have 1.1.3, you don't need to download
  again; the notice is also in this repo.

## ScummVM 0.1.1 (1 January 2027)

- The first public build, same patch as 0.1.0. Built by GitHub Actions with MSYS2 UCRT64 (FFmpeg 9.1, SDL through
  sdl2-compat 2.32.76 on SDL 3.4.22) and attested.
- Public build: `.github/workflows/build-windows.yml` builds the Windows zip on GitHub Actions from a tag,
  attests it (signed provenance) and publishes it as a GitHub release with `.sha256` files and `verify.ps1`.
  The zip gains `BUILD.txt` (repo commit, ScummVM commit, patch SHA-256, library versions, the run).
- `verify.ps1` runs on its own, without the repo, and checks a download against the `.sha256` next to it.
- Docs: download page links, the exact steps to check the videos, what `scummvm.log` shows.

## Video pack 1.1.3 (1 January 2027)

- First public release: all 763 movies, 24 fps, HEVC 10-bit, 720 pixels high with each movie's aspect
  (most are 1326×720), with `SHA256SUMS.txt`. One zip, 4.6 GB.

## ScummVM 0.1.0 (1 January 2027)

- Preview build for Windows 64-bit, built on our machine with MSYS2 UCRT64 (FFmpeg 9.0.2, SDL 2.32.10);
  library sources published next to it. To be replaced by the first public build.
- ScummVM SCI patch: HD overlay for VMD movies (FFmpeg decoding, time-based frame choice locked to the VMD
  clock, drawn at window resolution; `hd_video_path`, `enable_hd_video`). Base: ScummVM
  `55895ab0d3488bd574a5f36fa9faa660a93a5d15`.
- Build script, install guide, agent instructions, manifest, verify script.
