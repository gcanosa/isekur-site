#!/bin/sh
# Regenerates the site screenshots (homepage and docs) into ../../img (see README.md).
# Needs: ../../../iSekur built, ../../../sekurircd built, /opt/homebrew/bin/tmux,
# a cached playwright-core (PWC) and an installed Chromium (CHROME).
set -e
cd "$(dirname "$0")"
: "${PWC:=$(ls -d ~/.npm/_npx/*/node_modules/playwright-core | tail -1)}"
: "${CHROME:=$(ls -d ~/Library/Caches/ms-playwright/chromium-*/chrome-mac-arm64/Google\ Chrome\ for\ Testing.app/Contents/MacOS/Google\ Chrome\ for\ Testing | tail -1)}"
export PWC CHROME
mkdir -p out
for t in mirc rose-pine ayu neon catppuccin-latte dracula; do  # one ircd each: CHATHISTORY would replay earlier runs
  python3 scene.py chat $t
  python3 ans2html.py chat-$t.ans $t > t.html && node render.js t.html out/chat-$t.png
done
python3 scene.py ui
python3 ans2html.py theme-picker.ans dayfox > t.html && node render.js t.html out/theme-picker.png
python3 ans2html.py settings.ans catppuccin-mocha > t.html && node render.js t.html out/settings.png
python3 scene.py docs  # the docs section's terminal shots
python3 scene.py first  # doc-first-*: adding and saving the first network
python3 scene.py layout  # doc-layout: the tabs down the left side
python3 scene.py windows  # doc-servers, doc-login, doc-logs, doc-logs-find, doc-keys, doc-bans (seeds a few days of logs first)
for f in doc-*.ans; do python3 ans2html.py $f tokyonight > t.html && node render.js t.html out/${f%.ans}.png; done
touch web.hold
python3 scene.py web > web.out 2>&1 &
while ! grep -q READY web.out 2>/dev/null; do sleep 1; done
node web.js
rm -f web.hold; wait
node og.js
cp out/*.png ../../img/
rm -rf out *.ans t.html web.out raw.log /tmp/iskshot
