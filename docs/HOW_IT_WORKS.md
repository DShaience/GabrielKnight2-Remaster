# How the HD movies play

GK2 plays its movies as VMD files (`MOVIES/<n>.VMD`, 308×167 pixels, 256 colours, about 10 fps). The patch
adds an **HD overlay** to ScummVM's SCI engine (`engines/sci/graphics/hdvideo32.cpp`). Each time the game
opens a VMD, the overlay looks for a replacement file with the same number and, if there is one, draws it
on top of the VMD.

The original VMD keeps running underneath. It stays the master clock: its audio plays, and the game
scripts, palettes and timing see exactly what they always did. Game logic is untouched, so saves, puzzles
and scene changes behave as in the original.

## Timing

The overlay picks its frame from the VMD's playback position, using each HD frame's own timestamp. Any
frame rate works: native 10 fps, 24 fps (the remaster), 30, 60 or variable. The chosen position never
leaves the interval of the VMD frame currently on screen, so a replacement can't drift from the original,
even after a pause or a slow disk.

## Drawing

The HD frame is scaled (bicubic) straight to the **window's pixels**, at the place where the game draws the
VMD. In a full-screen 1440p window the movie area is about 1850×1000 pixels, so all of the 1326×720 detail
shows. The game itself still renders at 640×480 around it.

## Finding the files

For `MOVIES/10010.VMD` the overlay looks for `10010.mp4`, then `.mkv`, `.mov` and `.webm`, in:

1. the folder in the `hd_video_path` config key, if it is set;
2. otherwise `MOVIES_HD/` inside the game folder.

No file means the original plays. Delete or rename one file to fall back for that movie.

## Config keys

Set per game in `scummvm.ini` (the `[gk2]` section, or whatever the game entry is called):

| key | default | meaning |
|---|---|---|
| `enable_hd_video` | `true` | `false` switches every replacement off |
| `hd_video_path` | `<game folder>/MOVIES_HD` | where the replacements are |

## Making your own replacement files

| property | requirement |
|---|---|
| Name | `<VMD number>.mp4` (or `.mkv`, `.mov`, `.webm`) |
| Content | the same shots in the same order, with the same cuts, as the VMD |
| Duration | the same as the VMD. A slightly different length is stretched proportionally |
| Resolution | anything. Keep the ~1.844:1 aspect of 308×167 (the game shows it at 616×334), or it is stretched |
| Frame rate | anything |
| Codec | anything FFmpeg decodes. H.264 or HEVC, 8 or 10 bit, 4:2:0 are safe |
| Colour | BT.709 if the file is tagged so; untagged files are read as BT.601, which is what ffmpeg writes by default when converting RGB without tags |
| Audio | ignored: the VMD's audio plays |

A VMD has a fixed number of time slots (about 10.08 per second), and some slots carry no new picture (held
shots). Tools that dump the pictures and re-time them at a constant rate will drift. Map your frames to
the VMD's own timestamps.

## Limitations

- The overlay mirrors how ScummVM places the game in the window. It follows the stretch modes `fit` (the
  default, tested), `stretch`, `center` and `pixel-perfect`.
- Inside the movie area the HD frame covers the game's mouse cursor.
- Robot animations (`ROBOT/*.RBT`, the in-scene actors) aren't replaced.
- Opening the ScummVM menu during a movie hides the overlay; it comes back when the menu closes.
