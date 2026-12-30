@echo off
rem Starts this ScummVM with its own settings file, apart from any other ScummVM on this PC.
"%~dp0scummvm.exe" --config="%~dp0scummvm.ini" --logfile="%~dp0scummvm.log" %*
