#!/usr/bin/env bash
# CivVI two player package installer for Civilization VI from Steam on Mac.
# Usage: install.sh [install|playtest|check|uninstall] [--mods-dir PATH] [--source PATH]
# "install" also updates. "playtest" does the same and adds our untested mods from drafts/;
# a plain "install" afterwards takes them out again. Works with the bash 3.2 that ships with macOS.
set -euo pipefail

PACKAGE_URL="${CIVVI_PACKAGE_URL:-https://codeload.github.com/dringness/CivVI/tar.gz/refs/heads/main}"
MODS_URL="${CIVVI_MODS_URL:-https://codeload.github.com}"
GAME="Sid Meier's Civilization VI"
SUPPORT="$HOME/Library/Application Support"
STEAM="$SUPPORT/Steam"
WORK=""

say() { printf '%s\n' "$*"; }
die() { printf 'ERROR: %s\n' "$*" >&2; exit 1; }
cleanup() {
  if [ -n "$WORK" ]; then rm -rf "$WORK"; fi
}
sha() { shasum -a 256 | cut -d' ' -f1; }

# fingerprint BASE NAME...: one hash over the paths and contents of those folders.
fingerprint() (
  cd "$1"; shift
  export LC_ALL=C
  find "$@" -type f ! -name .DS_Store ! -name '._*' -print0 | xargs -0 shasum -a 256 | sort -k2 | sha
)

# A list file without its comments and blank lines.
entries() {
  if [ -f "$1" ]; then sed -e '/^[[:space:]]*#/d' -e '/^[[:space:]]*$/d' "$1"; fi
}

# Game version 1.0.12.54 writes to a second folder of the same name inside the first, so the
# inner one wins when it exists. Most web guides show only the outer one.
find_mods_dir() {
  if [ -d "$SUPPORT/$GAME/$GAME" ]; then printf '%s/Mods' "$SUPPORT/$GAME/$GAME"
  elif [ -d "$SUPPORT/$GAME" ]; then printf '%s/Mods' "$SUPPORT/$GAME"
  else die "Could not find Civilization VI. Start the game once, quit it, then run this again."
  fi
}

steam_libraries() {
  local vdf="$STEAM/steamapps/libraryfolders.vdf"
  say "$STEAM"
  if [ -f "$vdf" ]; then sed -n 's/.*"path"[[:space:]]*"\(.*\)".*/\1/p' "$vdf"; fi
}

# The user folder (saves, settings, Mods) survives uninstalling the game, so finding it
# does not prove the game is installed. Steam keeps one manifest per installed game.
steam_has_game() {
  local lib
  while IFS= read -r lib; do
    if [ -f "$lib/steamapps/appmanifest_289070.acf" ]; then return 0; fi
  done < <(steam_libraries)
  return 1
}

# Folder that holds this Workshop mod, or nothing when the player is not subscribed.
workshop_base() {
  local lib d
  while IFS= read -r lib; do
    d="$lib/steamapps/workshop/content/289070"
    if [ -n "$(ls -A "$d/$1" 2>/dev/null)" ]; then say "$d"; return; fi
  done < <(steam_libraries)
}

# Names of the mods this installer put in place, one per line.
installed_names() {
  local f
  for f in "$DATA/installed"/*; do
    if [ -f "$f" ]; then basename "$f"; fi
  done
}

# True when this mod is in place exactly as it was installed.
intact() { [ -f "$DATA/installed/$1" ] && [ -d "$MODS/$1" ] && [ "$(fingerprint "$MODS" "$1")" = "$(cat "$DATA/installed/$1")" ]; }

# Remove one mod this installer owns. A copy the player edited is kept in backups.
remove_owned() {
  local n="$1"
  if intact "$n"; then
    mv "$MODS/$n" "$WORK/old-$n"
  elif [ -d "$MODS/$n" ]; then
    mkdir -p "$DATA/backups/edited-$STAMP"
    mv "$MODS/$n" "$DATA/backups/edited-$STAMP/$n"
    say "  $n had been edited. Your copy is in: $DATA/backups/edited-$STAMP"
  fi
  rm -f "$DATA/installed/$n"
}

restore_original() {
  if [ -d "$DATA/backups/original/$1" ] && [ ! -e "$MODS/$1" ]; then
    mv "$DATA/backups/original/$1" "$MODS/$1"
    say "  Restored your earlier copy of $1"
  fi
}

# fetch URL FOLDER: download a GitHub archive and unpack it as FOLDER.
fetch() {
  # curl 8.14.1 on macOS exits 0 after a failed download when --retry is set, so check for the file too.
  { curl -fL --progress-bar --retry 2 "$1" -o "$WORK/archive.tgz" && [ -s "$WORK/archive.tgz" ]; } || die "Download failed. Your installed mods were not changed. Check your internet connection and try again."
  mkdir -p "$2"
  tar -xzf "$WORK/archive.tgz" -C "$2" --strip-components 1 || die "The download was damaged. Your installed mods were not changed. Try again."
  rm -f "$WORK/archive.tgz"
}

do_install() {
  local pkg="$SOURCE" d n repo commit size want version all="" own=mods from
  if [ -z "$pkg" ]; then
    say "Downloading the mod list..."
    pkg="$WORK/package"; fetch "$PACKAGE_URL" "$pkg"
  fi
  [ -f "$pkg/VERSION" ] || die "The package is incomplete. Your installed mods were not changed."
  version=$(tr -d '[:space:]' < "$pkg/VERSION")
  if [ "$PLAYTEST" = 1 ]; then
    [ -d "$pkg/drafts" ] || die "The package has no play test mods. Your installed mods were not changed."
    version="$version play test"; own="mods drafts"
  fi

  # Get and verify everything beside the Mods folder first, so any failure changes nothing.
  mkdir "$WORK/new" "$WORK/want"
  for from in $own; do # our own mods, stored in the package
    for d in "$pkg/$from"/*/; do
      [ -d "$d" ] || continue
      n=$(basename "$d")
      [ ! -e "$WORK/new/$n" ] || die "The package has $n twice. Your installed mods were not changed."
      fingerprint "$pkg/$from" "$n" > "$WORK/want/$n"
      cp -R "$pkg/$from/$n" "$WORK/new/$n"
    done
  done
  while read -r n repo commit size want; do # other authors' mods, from their own GitHub
    say "$want" > "$WORK/want/$n"
    if intact "$n" && [ "$(cat "$DATA/installed/$n")" = "$want" ]; then continue; fi
    say "Downloading $n ($size MB)..."
    fetch "$MODS_URL/$repo/tar.gz/$commit" "$WORK/new/$n"
  done < <(entries "$pkg/mods.list")
  for d in "$WORK/new"/*/; do
    [ -d "$d" ] || continue
    n=$(basename "$d")
    [ "$(fingerprint "$WORK/new" "$n")" = "$(cat "$WORK/want/$n")" ] || die "$n is not the exact version this package expects. Your installed mods were not changed."
  done
  all=$(ls "$WORK/want")
  [ -n "$all" ] || die "The package has no mods in it. Your installed mods were not changed."

  mkdir -p "$MODS" "$DATA/installed" "$DATA/backups/original"
  while IFS= read -r n; do # mods dropped from the package since last time
    if [ ! -f "$WORK/want/$n" ]; then remove_owned "$n"; restore_original "$n"; say "  Removed $n (not part of this install)"; fi
  done < <(installed_names)

  while IFS= read -r n; do
    if [ ! -d "$WORK/new/$n" ]; then say "  $n is already up to date"; continue; fi
    if [ -f "$DATA/installed/$n" ]; then
      remove_owned "$n"
    elif [ -e "$MODS/$n" ]; then
      if [ -e "$DATA/backups/original/$n" ]; then
        mkdir -p "$DATA/backups/original-$STAMP"; mv "$MODS/$n" "$DATA/backups/original-$STAMP/$n"
      else
        mv "$MODS/$n" "$DATA/backups/original/$n"
      fi
      say "  Backed up your existing $n"
    fi
    cp "$WORK/want/$n" "$DATA/installed/$n"
    mv "$WORK/new/$n" "$MODS/$n"
    say "  Installed $n"
  done <<EOF
$all
EOF
  say "$version" > "$DATA/version"
  entries "$pkg/workshop.list" > "$DATA/workshop"
  say ""
  say "Done. Version $version is installed in: $MODS"
  if [ "$PLAYTEST" = 1 ]; then say "This includes our untested mods. The install line without \"playtest\" takes them out again."; fi
  if [ "$FOUND" = 1 ] && ! steam_has_game; then
    say "Note: Civilization VI does not seem to be installed through Steam on this Mac. The mods are in place for when it is."
  fi
  report
}

# The match code covers the package mods and the Workshop mods, so one comparison settles it.
report() {
  local n id name base guid sum="" others="" missing="" doubles=""
  while IFS= read -r n; do
    sum="$sum$n $(cat "$DATA/installed/$n")
"
    guid=$(cat "$MODS/$n"/*.modinfo 2>/dev/null | sed -n 's/.*<Mod id="\([^"]*\)" version.*/\1/p' | sed -n 1p) || guid=""
    while IFS= read -r base; do
      base="$base/steamapps/workshop/content/289070"
      if [ -n "$guid" ] && [ -d "$base" ] && grep -rqsi --include='*.modinfo' "^[[:space:]]*<Mod id=\"$guid\" version" "$base"; then doubles="$doubles  $n
"; fi
    done < <(steam_libraries | sort -u)
  done < <(installed_names)
  while read -r id name; do
    base=$(workshop_base "$id")
    if [ -n "$base" ]; then sum="$sum$id $(fingerprint "$base" "$id")
"
    else sum="$sum$id missing
"; missing="$missing  $name: https://steamcommunity.com/sharedfiles/filedetails/?id=$id
"; fi
  done < "$DATA/workshop"
  for n in "$MODS"/*/; do
    n=$(basename "$n")
    if [ -d "$MODS/$n" ] && [ ! -f "$DATA/installed/$n" ]; then others="$others  $n
"; fi
  done
  sum=$(printf %s "$sum" | sha | tr a-f A-F)
  say ""
  if [ -n "$missing" ]; then
    say "ONE MORE STEP: subscribe to these on Steam, let them download, then run this again:"
    say "$missing"
  fi
  say "  MATCH CODE: ${sum:0:4}-${sum:4:4}"
  say ""
  say "Both players must see the same match code before you start a game."
  if [ -n "$doubles" ]; then
    say "You also have a Steam Workshop copy of these. Unsubscribe from it on Steam so only one copy loads:"
    printf '%s' "$doubles"
  fi
  if [ -n "$others" ]; then
    say "You also have mods this package does not manage. Turn them off, or make sure both players have them:"
    printf '%s' "$others"
  fi
}

do_check() {
  local n
  [ -f "$DATA/version" ] || die "The package is not installed yet. Run the install command first."
  while IFS= read -r n; do
    intact "$n" || die "$n was changed or is missing. Run the install command again to repair it."
  done < <(installed_names)
  say "Version $(cat "$DATA/version") is installed and undamaged."
  report
}

do_uninstall() {
  local n
  if [ -z "$(installed_names)" ]; then say "The package is not installed. Nothing to remove."; return; fi
  while IFS= read -r n; do
    remove_owned "$n"; say "  Removed $n"; restore_original "$n"
  done < <(installed_names)
  rm -f "$DATA/version" "$DATA/workshop"
  # rmdir only removes empty folders, so any remaining backups survive.
  rmdir "$DATA/installed" "$DATA/backups/original" "$DATA/backups" 2>/dev/null || true
  say "Done. The package is uninstalled. Steam Workshop mods stay until you unsubscribe."
  if [ -d "$DATA/backups" ]; then say "Your backups are in: $DATA/backups"; fi
}

main() {
  local action=install
  MODS="" SOURCE="" FOUND=0 PLAYTEST=0
  while [ $# -gt 0 ]; do
    case "$1" in
      install|update) action=install ;;
      playtest) action=install; PLAYTEST=1 ;;
      check|uninstall) action=$1 ;;
      --mods-dir) [ $# -ge 2 ] || die "--mods-dir needs a path"; MODS=${2%/}; shift ;;
      --source) [ $# -ge 2 ] || die "--source needs a path"; SOURCE=${2%/}; shift ;;
      *) die "Unknown option: $1. Use install, playtest, check or uninstall." ;;
    esac
    shift
  done
  if [ -z "$MODS" ]; then MODS=$(find_mods_dir); FOUND=1; fi
  [ -d "$(dirname "$MODS")" ] || die "This folder does not exist: $(dirname "$MODS")"
  # Records and backups sit beside Mods, never inside it, so the game cannot load a backup as a mod.
  DATA="$(dirname "$MODS")/CivVI-2P-installer"
  STAMP=$(date +%Y%m%d-%H%M%S)
  trap cleanup EXIT
  mkdir -p "$DATA"
  WORK=$(mktemp -d "$DATA/work.XXXXXX")
  "do_$action"
  cleanup; WORK=""
  rmdir "$DATA" 2>/dev/null || true
}

# Kept on the last line so a half finished download runs nothing.
main "$@"
