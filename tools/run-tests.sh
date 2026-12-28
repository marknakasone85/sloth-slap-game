#!/bin/bash
# Runs the automated tests for The Sloth Slap Game with macOS's built-in JavaScript engine
# (no browser or installs needed).
#   tools/run-tests.sh          quick run (a few minutes)
#   tools/run-tests.sh --full   also plays every sloth on every map (much longer)
cd "$(dirname "$0")/.." || exit 1
JSC=/System/Library/Frameworks/JavaScriptCore.framework/Versions/Current/Helpers/jsc
[ -x "$JSC" ] || { echo "JavaScriptCore (jsc) not found - these tests need macOS."; exit 1; }

echo "Syntax check of every game file..."
bad=0
for f in $(find js -name '*.js'); do
  out=$("$JSC" -e "try { new Function(readFile('$f')); } catch (e) { print('$f: ' + e); }")
  [ -n "$out" ] && { echo "  $out"; bad=1; }
done
[ $bad -eq 0 ] && echo "  all files OK"

full=""
[ "$1" = "--full" ] && full="var FULL_RUN = true;"
failed=0
for t in menus touch sloths weapons battle coop solo; do
  echo ""
  echo "== $t =="
  out=$("$JSC" -e "$full" tools/tests/harness.js "tools/tests/test_$t.js" 2>&1)
  echo "$out"
  echo "$out" | grep -qE "FAIL|Exception|Error:" && failed=1
done

# The downloadable zip (tools/make-download.sh): every file the game loads, the starters and
# the Wi-Fi sharing for Mac, Windows and Linux.
echo ""
echo "== download zip =="
ztmp=$(mktemp -d)
if sh tools/make-download.sh "$ztmp/game.zip" >/dev/null; then
  have=$(unzip -Z1 "$ztmp/game.zip")
  need=$( (grep -o -E '(src|href)="(js|css|img)/[^"]+"' index.html | sed -E 's/^[a-z]+="//; s/"$//'; \
    printf '%s\n' "Play The Sloth Slap Game.html" "HOW TO PLAY.txt" LICENSE.txt share-on-network.command share-on-network.bat share-on-network.sh tools/share_server.py) )
  missing=""
  while IFS= read -r f; do
    printf '%s\n' "$have" | grep -qxF "sloth-slap-game/$f" || missing="$missing [$f]"
  done <<EOF2
$need
EOF2
  runnable=$(unzip -Z "$ztmp/game.zip" | grep -E 'share-on-network\.(command|sh)$' | grep -c '^-rwx')
  crlf=$(unzip -p "$ztmp/game.zip" sloth-slap-game/share-on-network.bat | grep -c "$(printf '\r')$")
  if [ -z "$missing" ] && [ "$runnable" -eq 2 ] && [ "$crlf" -gt 10 ]; then
    echo "  PASS  the zip has the game ($(printf '%s\n' "$need" | wc -l | tr -d ' ') files checked), runnable Mac/Linux starters, a Windows .bat with CRLF"
  else
    echo "  FAIL  download zip: missing$missing / runnable starters $runnable of 2 / .bat CRLF lines $crlf"; failed=1
  fi
else
  echo "  FAIL  tools/make-download.sh did not make the zip"; failed=1
fi
rm -rf "$ztmp"
echo ""
if [ $failed -eq 0 ] && [ $bad -eq 0 ]; then echo "ALL TESTS PASSED"; else echo "SOME TESTS FAILED"; exit 1; fi
