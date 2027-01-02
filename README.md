# Return to Rittersburg

**Gabriel Knight 2: The Beast Within, remastered in HD from first scene to last.**

**[gk2remastered.org](https://gk2remastered.org)** · [Download](https://gk2remastered.org/download/) · [Install](docs/INSTALL.md) · [Check the downloads](docs/BUILDING.md#the-public-build)

*The Beast Within: A Gabriel Knight Mystery* (1995) tells its story in 763 full-motion video clips, about
6.8 hours, at 308×167 pixels, 256 colours and about 10 frames per second. This project remasters every
clip to **1326×720 at 24 fps** and plays them in the game through a small patch to
[ScummVM](https://www.scummvm.org/). The game itself is unchanged: same scenes, same audio, same saves.

**Released on 1 January 2027.** Download it from **[gk2remastered.org/download](https://gk2remastered.org/download/)**:
the HD video pack 1.2.0 and the patched ScummVM 0.1.1 for Windows. It's free; you need your own copy of the game.

## Before and after

![A close-up of a face: the original, enlarged, beside the remaster](docs/media/2890_closeup.jpg)

*Movie 2890, frame 1250. In the original the eyes, the stubble and the earring are a few blurred pixels.*

![People at a bar in the background of a wide shot: the original, enlarged, above the remaster](docs/media/1150_bar.jpg)

*Movie 1150, frame 130. In the original the people in the background are smudges; in the remaster every face
can be told apart.*

![A page of cursive handwriting: the original, enlarged, above the remaster](docs/media/6670_notebook.jpg)

*Movie 6670, frame 230. In the original the cursive is a blur; in the remaster the first entry can be read
word for word.*

<details>
<summary>What the first entry says <b>[spoiler alert]</b></summary>

"Ich habe aus den Zeitungen erfahren, dass die entflohenen Zoowölfe eine Menge Schaden angerichtet haben."
("I learned from the newspapers that the escaped zoo wolves have done a lot of damage.")

</details>

## Downloads

| what | for | where |
|---|---|---|
| HD video pack 1.2.0 (`MOVIES_HD`, 763 movies, 4.6 GB) | everyone | [download page](https://gk2remastered.org/download/) |
| Patched ScummVM 0.1.1, Windows 64-bit (114 MB) | playing on Windows | [download page](https://gk2remastered.org/download/), or the [release](https://github.com/DShaience/GabrielKnight2-Remaster/releases/latest) |
| `verify.ps1` | checking the video pack after unzipping (optional) | the [release](https://github.com/DShaience/GabrielKnight2-Remaster/releases/latest); the same file as [scripts/verify.ps1](scripts/verify.ps1) |
| Source patch + build script | Linux, macOS, or building it yourself | in this repo, see [docs/BUILDING.md](docs/BUILDING.md) |

Exact files, checksums and sizes: [manifest.json](manifest.json). Each download has a `.sha256` file next to it.

The Windows build is made in public by this repo's [workflow](.github/workflows/build-windows.yml) and
signed, so anyone can check that the download was made from this code: see
[docs/BUILDING.md](docs/BUILDING.md#the-public-build).

## Official sources

Only three: this repo, the website [gk2remastered.org](https://gk2remastered.org), and the download host
`downloads.gk2remastered.org`. They name each other: the repo's website field and `manifest.json` point to
the site, and the site's [llms.txt](https://gk2remastered.org/llms.txt) and download page point here. Every
download's SHA-256 is in [manifest.json](manifest.json); the Windows build is built and signed in public
([how to check](docs/BUILDING.md#the-public-build)).

## Install

### Recommended: let your coding agent do it

Point your coding agent (Claude Code, Codex, Cursor, ...) at this repo and ask it to install the remaster.
It follows [AGENTS.md](AGENTS.md): finds your game, downloads and checks the files, sets everything up in
folders you approve, and never touches your game files.

### By hand, in five steps

1. Have GK2 installed (we tested the Steam release).
2. Unzip the patched ScummVM anywhere and start `GK2-HD.bat`.
3. **Add Game...** and choose the GK2 folder.
4. Unzip the video pack and put `MOVIES_HD` inside the game folder (or anywhere, with `hd_video_path`).
   Optional: check it with `verify.ps1`.
5. Start a new game: the opening credits play in HD.

Details, settings and troubleshooting: [docs/INSTALL.md](docs/INSTALL.md).

## How it works

The patch adds an HD overlay to ScummVM's SCI engine. When the game opens a movie, the overlay plays the HD
file with the same number on top of it. The original movie keeps running underneath as the clock, so its
audio, the game scripts and the timing are untouched, and the HD picture can't drift. Without an HD file the
original plays. More in [docs/HOW_IT_WORKS.md](docs/HOW_IT_WORKS.md), including how to make your own
replacement files.

## How the movies were made

Every one of the 763 movies was remastered shot by shot: there was no single setting for all of them. Where
the source was beyond saving, the shot was fixed by hand. The St. George's Books shop sign in movie 1170, for
example, was redrawn and set back into the shot.

## Limitations

- Inside the movie area the HD picture covers the mouse cursor.
- The in-scene actor animations (Robot files) aren't remastered, only the movies.
- Tested on Windows 11 with ScummVM's OpenGL renderer and the default `fit` stretch mode.

## Credits and licence

Built on [ScummVM](https://www.scummvm.org/) and [FFmpeg](https://ffmpeg.org/).

The patch and the scripts in this repo are under the GPL-3.0 (see [LICENSE](LICENSE)), like ScummVM.

The HD videos are not under the GPL. They have their own terms, in [VIDEOS-NOTICE.txt](VIDEOS-NOTICE.txt), which
also ships inside the video pack. In short: the original footage belongs to its rights holders; the remaster work
is ours, free for personal, non-commercial play with your own copy of the game; please link to the download page
rather than re-uploading; any commercial use, by anyone, needs our written permission.

The Windows download is an **unofficial build of ScummVM**, modified by this project (one patch to the SCI
engine). It is not made or supported by the ScummVM team: please report problems
[here](https://github.com/DShaience/GabrielKnight2-Remaster/issues), not to ScummVM. Its complete source is
the ScummVM commit in [manifest.json](manifest.json), the patch and the build script in this repo, and the
source packages of the bundled libraries (FFmpeg, SDL and their dependencies), published as
`ScummVM-GK2-HD-<version>-win64-library-sources.zip` next to the build.

This is an unofficial fan project, not affiliated with Sierra, Activision or the game's authors. This repo
contains no game data, and the video pack only the remastered videos, which play only with the game itself:
you need your own copy of the game.
