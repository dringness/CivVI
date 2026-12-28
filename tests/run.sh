#!/usr/bin/env bash
# Runs the installer against throwaway folders. Never touches a real Civ VI folder.
# Usage: tests/run.sh          quick, with small stand-in mods
#        tests/run.sh --real   also downloads the real mods (about 175 MB)
set -uo pipefail
REPO=$(cd "$(dirname "$0")/.." && pwd)
T=$(mktemp -d); SRV=""; trap 'kill $SRV 2>/dev/null; rm -rf "$T"' EXIT
FAILS=0 PASSES=0
ok() { if eval "$2"; then PASSES=$((PASSES+1)); echo "  pass: $1"; else FAILS=$((FAILS+1)); echo "  FAIL: $1"; sed 's/^/      /' "$T/out"; fi; }
code() { sed -n 's/.*MATCH CODE: //p' "$T/out"; }
fp() (cd "$1"; export LC_ALL=C; find "$2" -type f ! -name .DS_Store -print0 | xargs -0 shasum -a 256 | sort -k2 | shasum -a 256 | cut -d' ' -f1)
G="Sid Meier's Civilization VI"; S="Library/Application Support"; F=civvi_2p_placeholder

# A local web server stands in for GitHub. Two package versions, one remote mod with two commits.
mkdir -p "$T/www/me/mod/tar.gz" "$T/r"
for c in c1 c2; do
  mkdir -p "$T/r/$c/Remote"; echo "$c" > "$T/r/$c/Remote/a.sql"; mkdir "$T/r/$c/Remote/Sub [x]"; echo q > "$T/r/$c/Remote/Sub [x]/e b.lua"
  printf '<Mod id="remote-guid" version="1">\n' > "$T/r/$c/Remote/r.modinfo"
  (cd "$T/r/$c" && cp -R Remote "mod-$c" && tar -czf "$T/www/me/mod/tar.gz/$c" "mod-$c")
done
pkg() { # NAME VERSION COMMIT
  mkdir -p "$T/$1/mods"; cp -R "$REPO/tests/fixture/$F" "$T/$1/mods/"; echo "$2" > "$T/$1/VERSION"
  printf '# c\n\nRemote me/mod %s 1 %s\n' "$3" "$(fp "$T/r/$3" Remote)" > "$T/$1/mods.list"; printf '# c\n111 Needed Mod\n' > "$T/$1/workshop.list"
}
drafts() { mkdir -p "$T/$1/drafts/Draft"; echo notes > "$T/$1/drafts/README.md"; echo "$2" > "$T/$1/drafts/Draft/a.sql"; }
pkg v1 1.0 c1; drafts v1 d1; mkdir "$T/v1/mods/dropped mod"; echo x > "$T/v1/mods/dropped mod/a.sql"
pkg v2 2.0 c2; drafts v2 d2; echo '<!-- v2 -->' >> "$T/v2/mods/$F/text.xml"
pkg bad 3.0 c1; sed -i.bak 's/ 1 .*/ 1 0000/' "$T/bad/mods.list"
cp -R "$T/v2" "$T/www/CivVI-main"; (cd "$T/www" && tar -czf p.tgz CivVI-main)
PORT=$((20000 + RANDOM % 20000)); python3 -m http.server "$PORT" --bind 127.0.0.1 --directory "$T/www" >"$T/web" 2>&1 & SRV=$!; sleep 1
export CIVVI_MODS_URL="http://127.0.0.1:$PORT"

suite() { # NAME USER_FOLDER
  echo "== $1"; local h="$T/$1" c1 c2 c3 c4; local civ="$h/$2"; local M="$civ/Mods" D="$civ/CivVI-2P-installer"
  local lib="$h/second library"; local W="$lib/steamapps/workshop/content/289070"
  run() { HOME="$h" bash "$REPO/install.sh" "$@" > "$T/out" 2>&1; }
  mkdir -p "$h"
  ok "refuses clearly when the game is not found" '! run install --source "$T/v1" && grep -q "Start the game once" "$T/out"'
  mkdir -p "$M/friend_mod" "$M/$F" "$civ/Saves"; echo f > "$M/friend_mod/f"; echo mine > "$M/$F/mine"; echo save > "$civ/Saves/old.Civ6Save"
  ok "check before install says not installed" '! run check && grep -q "not installed" "$T/out"'
  ok "fresh install, own and downloaded mods" 'run install --source "$T/v1" && diff -r "$T/v1/mods/$F" "$M/$F" && diff -r "$T/r/c1/Remote" "$M/Remote" && [ -f "$M/dropped mod/a.sql" ]'; c1=$(code)
  ok "says the game is not installed" 'grep -q "does not seem to be installed" "$T/out"'
  ok "asks for the missing Workshop mod" 'grep -q "Needed Mod: https.*id=111" "$T/out"'
  ok "existing same named mod is backed up outside Mods" '[ -f "$D/backups/original/$F/mine" ]'
  ok "unmanaged mod is untouched and reported" '[ -f "$M/friend_mod/f" ] && grep -q "^  friend_mod" "$T/out"'
  mkdir -p "$h/$S/Steam/steamapps" "$W/111"; touch "$lib/steamapps/appmanifest_289070.acf"; echo w1 > "$W/111/w"
  printf '"libraryfolders"\n{\n "1"\n {\n  "path"\t\t"%s"\n }\n}\n' "$lib" > "$h/$S/Steam/steamapps/libraryfolders.vdf"
  ok "finds game and Workshop mod in a second Steam library" 'run install --source "$T/v1" && ! grep -q "does not seem\|ONE MORE" "$T/out"'; c2=$(code)
  ok "Workshop mod is part of the match code" '[ -n "$c1" ] && [ "$c1" != "$c2" ]'
  echo w2 > "$W/111/w"; ok "a different Workshop version changes the code" 'run check && [ "$(code)" != "$c2" ]'; echo w1 > "$W/111/w"
  mkdir "$W/222"; echo '  <Mod id="remote-guid" version="9">' > "$W/222/r.modinfo"
  ok "warns about a second Workshop copy" 'run check && grep -A9 "Workshop copy" "$T/out" | grep -q "^  Remote"'; rm -r "$W/222"
  touch "$M/Remote/.DS_Store"; ok "system files do not change the code" 'run check && [ "$(code)" = "$c2" ]'
  : > "$T/web"; ok "reinstall skips downloads that are current" 'run install --source "$T/v1" && [ "$(code)" = "$c2" ] && ! grep -q mod/tar.gz "$T/web"'
  ok "a normal install leaves the drafts out" '[ ! -e "$M/Draft" ] && ! grep -qi "play test" "$T/out"'
  rm "$M/Remote/.DS_Store"; cp -R "$M" "$T/before"
  ok "play test adds the drafts and keeps the rest" 'run playtest --source "$T/v1" && diff -r "$T/v1/drafts/Draft" "$M/Draft" && [ ! -e "$M/README.md" ] && [ -f "$M/Remote/a.sql" ] && grep -q "Version 1.0 play test" "$T/out"'; c4=$(code)
  ok "play test has its own code, and check agrees" '[ -n "$c4" ] && [ "$c4" != "$c2" ] && run check && [ "$(code)" = "$c4" ] && grep -q "play test" "$T/out"'
  ok "play test updates the drafts" 'run playtest --source "$T/v2" && grep -q d2 "$M/Draft/a.sql" && [ "$(code)" != "$c4" ] && run playtest --source "$T/v1" && [ "$(code)" = "$c4" ]'
  ok "a normal install takes the drafts out again" 'run install --source "$T/v1" && [ "$(code)" = "$c2" ] && diff -r "$T/before" "$M"'
  ok "play test without drafts changes nothing" '! run playtest --source "$T/bad" && grep -q "no play test mods" "$T/out" && diff -r "$T/before" "$M"'
  ok "wrong download changes nothing" '! run install --source "$T/bad" && grep -q "not the exact version" "$T/out" && diff -r "$T/before" "$M"'
  ok "failed download changes nothing" '! CIVVI_MODS_URL="http://127.0.0.1:1" run install --source "$T/v2" && grep -q "Download failed" "$T/out" && diff -r "$T/before" "$M"'
  ok "broken package changes nothing" '! run install --source "$T/www" && diff -r "$T/before" "$M"'; rm -rf "$T/before"
  echo tamper >> "$M/Remote/a.sql"
  ok "check catches a changed file" '! run check && grep -q "changed or is missing" "$T/out"'
  ok "update, piped from a download like the real command" 'HOME="$h" CIVVI_PACKAGE_URL="http://127.0.0.1:$PORT/p.tgz" bash < "$REPO/install.sh" > "$T/out" 2>&1 && diff -r "$T/r/c2/Remote" "$M/Remote" && diff -r "$T/v2/mods/$F" "$M/$F" && [ ! -e "$M/dropped mod" ]'; c3=$(code)
  ok "update keeps the edited copy" 'grep -q tamper "$D"/backups/edited-*/Remote/a.sql'
  ok "update changes the code" '[ -n "$c3" ] && [ "$c2" != "$c3" ]'
  ok "uninstall restores the original, leaves other mods and saves" 'run uninstall && [ "$(ls "$M" | tr "\n" ,)" = "$F,friend_mod," ] && [ "$(cat "$M/$F/mine")" = mine ] && [ "$(cat "$civ/Saves/old.Civ6Save")" = save ]'
  ok "second uninstall is harmless" 'run uninstall && grep -q "not installed" "$T/out"'
  rm -rf "$civ"; mkdir -p "$civ"
  ok "clean Mac gives the same code" 'run install --source "$T/v2" && [ "$(code)" = "$c3" ]'
  ok "uninstall leaves no trace on a clean Mac, also after a play test" 'run playtest --source "$T/v2" && [ -d "$M/Draft" ] && run uninstall && [ -z "$(ls -A "$M")" ] && [ ! -e "$D" ]'
}
suite "outer folder" "$S/$G"
suite "inner folder" "$S/$G/$G"

if [ "${1:-}" = --real ]; then
  echo "== real mods"; unset CIVVI_MODS_URL; h="$T/real"; M="$h/$S/$G/$G/Mods"; mkdir -p "$(dirname "$M")"
  run() { HOME="$h" bash "$REPO/install.sh" "$@" > "$T/out" 2>&1; }
  ok "install" 'run install --source "$REPO" && [ -f "$M/BetterBalancedGame/BetterBalancedGame.modinfo" ] && [ -d "$M/BetterBalancedMaps/Platforms/MacOS" ]'
  ok "licenses are included" '[ -f "$M/BetterBalancedGame/LICENSE" ] && [ -f "$M/BetterBalancedMaps/license.txt" ] && [ -f "$M/BetterBalancedMaps/notice.txt" ]'
  sed -n '/Done/,$p' "$T/out" | sed 's/^/      /'
  ok "check" 'run check'
  ok "play test installs all of our drafts" 'run playtest --source "$REPO" && for d in "$REPO"/drafts/*/; do diff -r "$d" "$M/$(basename "$d")" || return 1; done && run check'
  ok "update repairs only the damaged mod" 'echo x >> "$M/BetterBalancedGame/LICENSE"; run install --source "$REPO" && grep -q "BetterBalancedMaps is already" "$T/out" && run check'
  ok "uninstall" 'run uninstall && [ -z "$(ls -A "$M")" ]'
fi
echo; echo "$PASSES passed, $FAILS failed"; [ "$FAILS" = 0 ]
