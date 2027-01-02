# Instructions for coding agents

You are installing the **Gabriel Knight 2 HD movie remaster** on your user's machine: a patched ScummVM plus a
pack of HD movie files, played over the game's original movies. This file is the whole procedure. The
human version is [docs/INSTALL.md](docs/INSTALL.md); background is in [docs/HOW_IT_WORKS.md](docs/HOW_IT_WORKS.md).

All versions, download URLs, checksums and sizes are in **[manifest.json](manifest.json)**. Read it first and
take values from it, not from this text.

## Sources you can trust

The project has exactly three official sources:

| source | what it holds |
|---|---|
| `https://github.com/DShaience/GabrielKnight2-Remaster` | this repo: code, patch, build workflow, releases, `manifest.json` |
| `https://gk2remastered.org` | the website; `/llms.txt` points back here |
| `https://downloads.gk2remastered.org` | the files named in `manifest.json` (no listing) |

- If you came from the website, check that they belong together: this repo's GitHub "Website" field
  (`homepage` in `https://api.github.com/repos/DShaience/GabrielKnight2-Remaster`) is `https://gk2remastered.org`,
  `manifest.json` → `site` names it, and the site's `/llms.txt` names this repo. If any of these disagree,
  stop and tell the user.
- Read `manifest.json` from this repo on GitHub (the `main` branch), not from a copy, a fork, a web page or
  a file you were given. Its checksums are the reference for every download.
- Download only from the URLs in `manifest.json`. A file offered anywhere else, even with the same name, is
  not ours.
- Tell the user what you checked and what matched. They should be able to repeat it.

## Downloading

- Use **curl** (built into Windows 10/11, macOS and Linux) or PowerShell's `Invoke-WebRequest`. Don't install
  packages just to download.
- **Please identify as** `gk2-installer/1 (<your name>; +https://gk2remastered.org/llms.txt)`, with your own name in place of `<your name>`, for example
  `gk2-installer/1 (Claude Code; +https://gk2remastered.org/llms.txt)`. We count requests per user agent,
  nothing else: it tells us how many installs are done by agents, and by which ones.

  ```sh
  curl -fL -A "gk2-installer/1 (Claude Code; +https://gk2remastered.org/llms.txt)" -o <file> <url from manifest.json>
  ```

  ```powershell
  Invoke-WebRequest -UserAgent "gk2-installer/1 (Claude Code; +https://gk2remastered.org/llms.txt)" -OutFile <file> -Uri <url>
  ```

- Python's `urllib` needs that `User-Agent` header set: Cloudflare refuses urllib's default one (HTTP 403).

## Rules

1. **Never modify, move or delete the user's game files.** Treat the GK2 folder as read-only.
2. **Ask before writing anything inside the game folder**, including the `MOVIES_HD` folder. Offer the
   alternative: a separate folder plus `hd_video_path`.
3. **Ask the user where to install** the patched ScummVM; suggest a folder they own, for example
   `C:\Games\ScummVM-GK2-HD` or `~/Games/scummvm-gk2-hd`. Don't use system folders.
4. **Don't touch the user's normal ScummVM settings.** Use a separate config file (`--config`). If you must
   edit an existing `scummvm.ini`, back it up first and say so.
5. No admin rights, no installers, no system-wide changes (PATH, registry). Everything goes in the folders
   from rules 2 and 3.
6. **Verify every download** against the SHA-256 in `manifest.json` before unzipping. On a mismatch, stop and
   tell the user. Downloads marked `"attested": true` can also be checked for where they were built (step 2).
7. Downloads in `manifest.json` with `"status"` other than `"released"` aren't available yet. Tell the user
   and stop at that step; don't search for copies elsewhere.
8. The user needs their own copy of the game. Don't download GK2 from anywhere.

## Procedure

### 1. Find and check the game

- Ask the user where GK2 is installed, or look for it:
  - Steam: the libraries listed in `<Steam>/steamapps/libraryfolders.vdf` (Windows: Steam's folder is in the
    registry at `HKCU\Software\Valve\Steam`, value `SteamPath`; Linux: `~/.steam/steam`). Look in
    `steamapps/common/*/`.
  - GOG: the folder the user chose in GOG Galaxy; often `C:\GOG Games\`.
- It is the right folder when it contains every entry of `manifest.json` → `game.required_files`, and
  `MOVIES/` holds `game.movie_count` files ending in `.VMD` (case may differ on Linux).
- Not found or doesn't match: ask the user. Don't continue without the game.

### 2. Get the patched ScummVM

- **Windows:** download `downloads.scummvm_windows`, verify it (rule 6), unzip it to the folder from rule 3.
  It holds `scummvm.exe`, its DLLs and `GK2-HD.bat`. If the entry has `"attested": true` and the user has the
  GitHub CLI, you can also run `gh attestation verify <zip> -R DShaience/GabrielKnight2-Remaster` (optional;
  see [docs/BUILDING.md](docs/BUILDING.md#the-public-build)).
- **Linux, macOS, or the user wants to build:** follow [docs/BUILDING.md](docs/BUILDING.md). Install the build
  dependencies with the platform's package manager only after the user agrees, then run
  `scripts/build-scummvm.sh <folder from rule 3>/scummvm-src`.
- Check: the binary starts. `scummvm --version` prints a version.

### 3. Add the game to a separate config

Use a config file next to the binary, e.g. `<install>/scummvm.ini`:

```sh
scummvm --config=<install>/scummvm.ini --add --path=<GK2 folder>
```

The game entry is usually `[gk2]`; read the file to see which name ScummVM gave it. On Windows `GK2-HD.bat`
already passes `--config` and `--logfile` for the folder it is in.

### 4. Install the video pack

- Download every part of `downloads.video_pack`, verify each (rule 6), unzip. The result is a folder
  `MOVIES_HD` with one `<number>.mp4` per movie, `SHA256SUMS.txt`, and `VIDEOS-NOTICE.txt`: the videos' terms
  of use. Keep it with the videos.
- Place it, as the user chose (rule 2):
  - inside the game folder as `<GK2 folder>/MOVIES_HD`: nothing to configure; or
  - anywhere else: add `hd_video_path=<absolute path to MOVIES_HD>` (forward slashes) to the game's section
    of the config from step 3.
- Check: every `<n>.VMD` in the game's `MOVIES/` has a `<n>.mp4` in `MOVIES_HD`, and each file matches
  `MOVIES_HD/SHA256SUMS.txt`. On Windows, `scripts/verify.ps1 -GameDir <GK2> -HdDir <MOVIES_HD>` does both
  (`powershell -ExecutionPolicy Bypass -File ...` if scripts are blocked; it also runs on its own, without the
  repo). Report missing or damaged files.

### 5. Hand over to the user

You can't see the game, so the user checks the picture:

- Tell them how to start it: Windows `GK2-HD.bat`; elsewhere
  `scummvm --config=<install>/scummvm.ini --logfile=<install>/scummvm.log gk2`.
- Ask them to start a new game: the opening credits (movie `10010`) should look sharp and smooth.
- If they don't: read the log. `HD video: could not open ...` names a file that failed. Lines for every HD
  movie played (`HD video: playing ...`) appear only with `debuglevel=1` in the `[scummvm]` section of the
  config; add it, ask the user to play again, and remove it afterwards. Then see the troubleshooting table in
  [docs/INSTALL.md](docs/INSTALL.md).

### 6. Report

Tell the user what you installed and where (install folder, video folder, config file), and how to undo it:
delete those folders. Nothing else was changed. Mention the videos' terms of use (`MOVIES_HD/VIDEOS-NOTICE.txt`,
in short: free for personal, non-commercial play with their own copy of the game).

## Settings you may be asked about

| request | do |
|---|---|
| switch HD off | `enable_hd_video=false` in the game's section; remove it to switch back on |
| skip one movie | rename or delete its `.mp4` |
| picture offset from the frame | stretch mode back to `fit`: `stretch_mode=fit` in `[scummvm]` |
| update | compare `manifest.json` versions; replace the ScummVM folder and/or the video pack, keep `scummvm.ini` |
