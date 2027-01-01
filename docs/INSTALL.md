# Installing

You need three things: your own copy of Gabriel Knight 2, the patched ScummVM and the HD video pack. Your
game files are never changed; everything below can be undone by deleting two folders.

> Rather not read this? Point your coding agent at [AGENTS.md](../AGENTS.md) and ask it to install the
> remaster.

## 1. The game

Install *The Beast Within: A Gabriel Knight Mystery* (GK2). We tested the Steam release; the GOG release has
the same files and should work. The game folder holds `RESSCI.000` and a `MOVIES` folder with 763 `.VMD`
files.

## 2. The patched ScummVM

- **Windows:** download `ScummVM-GK2-HD-<version>-win64.zip` from the [downloads](../README.md#downloads) and
  unzip it anywhere, for example `C:\Games\ScummVM-GK2-HD`.
- **Linux, macOS:** build it, see [BUILDING.md](BUILDING.md).

It is a separate copy of ScummVM with only the SCI engine. Your normal ScummVM, if you have one, stays as
it is.

On Windows, start it with **`GK2-HD.bat`** in that folder. The bat keeps this copy's settings in
`scummvm.ini` next to it, apart from your normal ScummVM settings. Saved games go to ScummVM's usual save
folder, so they are shared with a normal ScummVM.

## 3. Add the game

In ScummVM click **Add Game...**, choose the GK2 folder and confirm. ScummVM recognises it as *Gabriel
Knight 2*.

## 4. The video pack

Download the pack from the [downloads](../README.md#downloads) and unzip it. You get a folder `MOVIES_HD`
with 763 `.mp4` files, about 5 GB. Put it in one of two places:

- **inside the game folder** (`<GK2 folder>\MOVIES_HD`). Nothing else to set: this is where the patch looks
  by default.
- **anywhere else**, if you'd rather keep the game folder as it is. Then tell ScummVM where it is: close
  ScummVM, open `scummvm.ini` (next to `GK2-HD.bat`), and in the game's section (`[gk2]`) add a line

  ```ini
  hd_video_path=D:/Games/GK2-HD/MOVIES_HD
  ```

  Forward slashes work on every system.

Optional: `scripts/verify.ps1` checks the pack against the published checksums and tells you which movies
are missing.

## 5. Play

Start the game and begin a new one. The opening credits should play sharp and smooth: that's the HD
overlay. **Alt+Enter** toggles full screen. In a larger window you see more of the detail.

## Settings

- To switch HD off: in the game's section of `scummvm.ini`, add `enable_hd_video=false`. Remove the line to
  switch it on again. To skip one movie, delete or rename its file.
- **Stretch mode** (Options → Graphics): keep the default `fit`. `stretch`, `center` and `pixel-perfect` work
  too.
- **Graphics mode:** we tested OpenGL.

## Uninstall

Delete the ScummVM-GK2-HD folder and the `MOVIES_HD` folder. Nothing else was installed.

## Troubleshooting

| what you see | try |
|---|---|
| The movies play in the old low resolution | Check where `MOVIES_HD` is (step 4) and that its files are named like `10010.mp4`. `scummvm.log` next to `GK2-HD.bat` names any HD file that couldn't be opened (`HD video: could not open ...`). To see every HD movie played as well, close ScummVM, add `debuglevel=1` under `[scummvm]` in `scummvm.ini`, and play again: each one logs `HD video: playing ...`. No such line for a movie means its HD file wasn't found |
| The HD picture is offset from the game frame | Set the stretch mode back to `fit` |
| ScummVM says a DLL is missing | Unzip the whole folder again; the DLLs must stay next to `scummvm.exe` |
| The game isn't recognised | Choose the folder that holds `RESSCI.000` |

If it still doesn't work, open an issue with your `scummvm.log` and what you tried.
