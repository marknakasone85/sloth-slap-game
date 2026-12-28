#!/bin/sh
# Builds the downloadable game: sloth-slap-game.zip, which plays on Mac, Windows and Linux by
# double-clicking "Play The Sloth Slap Game.html" (no internet or installs needed), plus the
# Wi-Fi sharing starters for all three. GitHub builds it after every push to main and puts it
# on the "download" release (.github/workflows/download.yml), so the README's download link
# always has the newest version. Run it yourself to try the zip:
#   tools/make-download.sh [out.zip]        (default: dist/sloth-slap-game.zip)
set -e
cd "$(dirname "$0")/.."
out="${1:-dist/sloth-slap-game.zip}"
case "$out" in /*) ;; *) out="$PWD/$out" ;; esac

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
d="$tmp/sloth-slap-game"
mkdir -p "$d/img" "$d/tools"
cp -R index.html css js "$d/"                                            # the game
cp img/favicon-32.png img/icon-192.png img/apple-touch-icon.png "$d/img/"  # its icons
cp download/* "$d/"                              # "Play The Sloth Slap Game.html", "HOW TO PLAY.txt"
cp share-on-network.command share-on-network.bat share-on-network.sh "$d/"  # Wi-Fi: Mac, Windows, Linux
cp tools/share_server.py "$d/tools/"
cp LICENSE "$d/LICENSE.txt"                      # free to play and share, all rights reserved
chmod +x "$d/share-on-network.command" "$d/share-on-network.sh"
find "$d" -name .DS_Store -delete

mkdir -p "$(dirname "$out")"
rm -f "$out"
(cd "$tmp" && zip -qr -X "$out" sloth-slap-game)
echo "Made $out ($(du -h "$out" | cut -f1 | tr -d ' '))"
