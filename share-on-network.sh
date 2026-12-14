#!/bin/sh
# Linux: shares The Sloth Slap Game on your home network. In a terminal in the game folder run:
#   sh share-on-network.sh
# Anyone on the same Wi-Fi can then play it in their web browser.
# Only the game files are shared (read-only), and sharing stops by itself after 3 hours.
# To host a Wi-Fi game: open http://localhost:8000 on THIS computer, then Campaign -> Host Wi-Fi Game.
# Only use this on your own home Wi-Fi, not on public Wi-Fi (cafes, hotels, airports).
# (Mac: share-on-network.command. Windows: share-on-network.bat.)

cd "$(dirname "$0")" || exit 1
for py in python3 python; do
  if command -v "$py" >/dev/null 2>&1; then
    exec "$py" tools/share_server.py --port 8000 --hours 3
  fi
done
echo ""
echo "  Sharing on Wi-Fi needs Python 3, for example:  sudo apt install python3"
echo "  You don't need it just to play: open \"Play The Sloth Slap Game.html\" (or index.html)."
echo ""
exit 1
