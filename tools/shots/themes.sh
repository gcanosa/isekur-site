#!/bin/sh
# Theme screenshots for the /theme picker: every built-in theme and every catalog one, into
# ../../../isekur-themes/screenshots/<name>.png (same scene as the homepage). Name themes to redo only those.
# Needs what run.sh needs; CHROME can also be the installed Google Chrome.
set -e
cd "$(dirname "$0")"
: "${PWC:=$(ls -d ~/.npm/_npx/*/node_modules/playwright-core | tail -1)}"
: "${CHROME:=/Applications/Google Chrome.app/Contents/MacOS/Google Chrome}"
ISEKUR="${ISEKUR:-$(cd ../../../iSekur && pwd)}"
CATALOG="$(cd ../../../isekur-themes && pwd)"
export PWC CHROME
mkdir -p out "$CATALOG/screenshots"
[ $# -gt 0 ] || set -- $(cd "$ISEKUR/themes" && ls *.theme | sed 's/\.theme$//') $(cd "$CATALOG/themes" && ls *.theme | sed 's/\.theme$//')
for t; do  # one ircd each: CHATHISTORY would replay earlier runs
  f="$ISEKUR/themes/$t.theme"
  [ -f "$f" ] || f="$CATALOG/themes/$t.theme"
  SHOT_THEME_DIR="$(dirname "$f")" python3 scene.py chat "$t"
  python3 ans2html.py "chat-$t.ans" "$f" > t.html
  SHOT_SCALE=1.25 node render.js t.html "$CATALOG/screenshots/$t.png"
  rm "chat-$t.ans"
  echo "$t"
done
rm -rf out t.html raw.log pids /tmp/iskshot
