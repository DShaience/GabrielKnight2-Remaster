ScummVM with the Gabriel Knight 2 HD movie patch
================================================

This is an UNOFFICIAL build of ScummVM, not made or supported by the ScummVM team.
Please report problems here, not to ScummVM:
https://github.com/DShaience/GabrielKnight2-Remaster/issues

Start GK2-HD.bat. Add the GK2 folder with "Add Game...", then put the HD video pack
(MOVIES_HD, from https://gk2remastered.org/download/) inside the game folder. Full guide:
https://github.com/DShaience/GabrielKnight2-Remaster/blob/main/docs/INSTALL.md

Settings are kept in scummvm.ini in this folder, the log in scummvm.log.
To uninstall, delete this folder.

Licence and changes
-------------------
This is ScummVM (GPL-3.0, see COPYING.txt), modified by DShaience in December 2026:
one patch adds an HD video overlay to the SCI engine (new files
engines/sci/graphics/hdvideo32.cpp and .h; changes in engines/sci/graphics/video32.cpp
and .h and engines/sci/module.mk). Only the SCI engine is built in.
Built with MSYS2 (UCRT64). BUILD.txt says which commit it was built from, and where.
Where to get the complete source: see SOURCE.txt.
