@echo off
rem Windows: double-click this file to share The Sloth Slap Game on your home network.
rem Anyone on the same Wi-Fi can then play it in their web browser.
rem Only the game files are shared (read-only), and sharing stops by itself after 3 hours.
rem To host a Wi-Fi game: open http://localhost:8000 on THIS computer, then Campaign -> Host Wi-Fi Game.
rem Only use this on your own home Wi-Fi, not on public Wi-Fi (cafes, hotels, airports).
rem Needs Python 3 (free from python.org). Just playing needs nothing.
rem (Mac: share-on-network.command. Linux: share-on-network.sh.)
title The Sloth Slap Game - sharing on Wi-Fi
cd /d "%~dp0"
py -3 --version >nul 2>&1
if not errorlevel 1 (
  py -3 tools\share_server.py --port 8000 --hours 3
  goto done
)
python --version >nul 2>&1
if not errorlevel 1 (
  python tools\share_server.py --port 8000 --hours 3
  goto done
)
echo.
echo   Sharing on Wi-Fi needs Python 3, which is free:
echo   https://www.python.org/downloads/
echo   (when installing, tick "Add python.exe to PATH"), then double-click this file again.
echo.
echo   You don't need Python just to play: double-click "Play The Sloth Slap Game.html".
:done
echo.
pause
