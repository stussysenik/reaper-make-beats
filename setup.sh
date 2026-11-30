#!/usr/bin/env bash
# Reproduce the beat-lab stack on a fresh Mac. Safe to run twice.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
RES="$HOME/Library/Application Support/REAPER"
VST3="$HOME/Library/Audio/Plug-Ins/VST3"
AU="$HOME/Library/Audio/Plug-Ins/Components"
PRESETS="$HOME/Documents/Blind Producers Plugins/Atlas/Community/Banks/Beatbox"
TMP="$(mktemp -d "${TMPDIR:-/tmp}/beatlab.XXXXXX")"
trap 'rm -rf "$TMP"' EXIT

log() { printf '\n== %s\n' "$*"; }
die() { printf 'error: %s\n' "$*" >&2; exit 1; }
have() { command -v "$1" >/dev/null 2>&1; }
get() { curl -fL --retry 3 -sS "$1" -o "$2"; }
verify() { [ "$(shasum -a 256 "$1" | awk '{print $1}')" = "$2" ] || die "checksum mismatch: $1"; }

[ "$(uname -s)" = "Darwin" ] || die "macOS only"
[ -d /Applications/REAPER.app ] || die "install REAPER first: reaper.fm/download.php"
for c in curl shasum unzip tar; do have "$c" || die "missing command: $c"; done
have bsdtar || die "missing command: bsdtar"
mkdir -p "$RES/UserPlugins" "$RES/ColorThemes" "$RES/Effects" "$VST3" "$AU"

log "ReaPack"
DYLIB="$RES/UserPlugins/reaper_reapack-arm64.dylib"
if [ -f "$DYLIB" ]; then
  echo "already installed"
else
  get "https://github.com/cfillion/reapack/releases/download/v1.2.6/reaper_reapack-arm64.dylib" "$TMP/reapack.dylib"
  verify "$TMP/reapack.dylib" c7670f3b2e405b9037d49b1941a4d8c3762fff326cecc0c58ac4faeca171f07b
  cp "$TMP/reapack.dylib" "$DYLIB"
fi

log "ReaPack repositories"
cat > "$TMP/remotes" <<'EOF'
[remotes]
remote0=ReaPack|https://reapack.com/index.xml|1|2
remote1=ReaTeam Scripts|https://github.com/ReaTeam/ReaScripts/raw/master/index.xml|1|2
remote2=ReaTeam JSFX|https://github.com/ReaTeam/JSFX/raw/master/index.xml|1|2
remote3=ReaTeam Extensions|https://github.com/ReaTeam/Extensions/raw/master/index.xml|1|2
remote4=X-Raym Scripts|https://github.com/X-Raym/REAPER-ReaScripts/raw/master/index.xml|1|2
remote5=ReaperTips|https://github.com/Reapertips/ReaScripts/raw/master/index.xml|1|2
remote6=reaper-keys|https://raw.githubusercontent.com/gwatcha/reaper-keys/master/index.xml|1|2
remote7=Tilr|https://github.com/tiagolr/tilr_jsfx/raw/master/index.xml|1|2
remote8=Saike Tools|https://github.com/JoepVanlier/JSFX/raw/main/index2.xml|1|2
remote9=Tukan|https://github.com/TukanStudios/TUKAN_STUDIOS_PLUGINS/raw/main/index2.xml|1|2
size=10
EOF
if [ -f "$RES/reapack.ini" ]; then
  awk 'BEGIN{s=0} /^\[remotes\]/{s=1;next} /^\[/{s=0} !s' "$RES/reapack.ini" > "$TMP/ini"
  cat "$TMP/remotes" >> "$TMP/ini"
  mv "$TMP/ini" "$RES/reapack.ini"
else
  cp "$TMP/remotes" "$RES/reapack.ini"
fi

install_valhalla() {
  name="$1"; url="$2"; sha="$3"; vol="$4"
  log "$name"
  if [ -e "$VST3/$vol.vst3" ]; then echo "already installed"; return; fi
  get "$url" "$TMP/$name.dmg"
  verify "$TMP/$name.dmg" "$sha"
  hdiutil attach "$TMP/$name.dmg" -nobrowse -quiet
  pkg="$(find "/Volumes/$vol.pkg" -maxdepth 2 -name '*.pkg' | head -1)"
  [ -n "$pkg" ] || die "no pkg inside $vol.pkg"
  sudo installer -pkg "$pkg" -target /
  hdiutil detach "/Volumes/$vol.pkg" -quiet
}

install_valhalla "Supermassive" \
  "https://valhallaproduction.s3.us-west-2.amazonaws.com/supermassive/ValhallaSupermassiveOSX_6_0_1v2.dmg" \
  a300c8b400c5dbfa5387b7300468afc06d21367ea9d5f5932099170d417ee8a8 \
  ValhallaSupermassive
install_valhalla "FreqEcho" \
  "https://valhallaproduction.s3.us-west-2.amazonaws.com/freqecho/ValhallaFreqEchoOSX_1_2_8.dmg" \
  7e8681bd90fe7c1ef5b82a87c5d90bd1051980c256b0bd9424ea9cbfc53a9bdc \
  ValhallaFreqEcho
install_valhalla "SpaceModulator" \
  "https://valhallaproduction.s3.us-west-2.amazonaws.com/spacemod/ValhallaSpaceModulatorOSX_1_2_8.dmg" \
  12033f7f35e97e6e06e3852e42f50caff17165bc6e79696d6837d61b34858598 \
  ValhallaSpaceModulator

log "Atlas"
if [ -d "$VST3/Atlas.vst3" ]; then
  echo "already installed"
else
  get "https://github.com/BlindProducers/atlas/releases/download/v2.0.0.5/Atlas-2.0.0.5-macOS-VST3.zip" "$TMP/atlas.zip"
  verify "$TMP/atlas.zip" d653c6c8e637cf3842f7019c3a98156477eaa70ee509d529e6b6b4b38e00ed33
  unzip -q "$TMP/atlas.zip" -d "$TMP/atlas"
  bundle="$(find "$TMP/atlas" -name 'Atlas.vst3' -type d | head -1)"
  [ -n "$bundle" ] || die "Atlas.vst3 not found in release zip"
  cp -R "$bundle" "$VST3/"
fi

log "JSFX"
get "https://github.com/tiagolr/tilr_jsfx/archive/refs/heads/master.tar.gz" "$TMP/tilr.tgz"
mkdir -p "$RES/Effects/Community-tilr"
tar -xzf "$TMP/tilr.tgz" -C "$RES/Effects/Community-tilr"
get "https://github.com/JoepVanlier/JSFX/archive/refs/heads/master.tar.gz" "$TMP/saike.tgz"
mkdir -p "$RES/Effects/Community-Saike"
tar -xzf "$TMP/saike.tgz" -C "$RES/Effects/Community-Saike"
printf 'JSFX files: %s\n' "$(find "$RES/Effects/Community-tilr" "$RES/Effects/Community-Saike" -name '*.jsfx' | wc -l | tr -d ' ')"

log "iLogic theme"
get "https://www.dropbox.com/s/9su2evfejxx9b17/I%20LOGIC%20V3.rar?dl=1" "$TMP/ilogic.rar"
bsdtar -xf "$TMP/ilogic.rar" -C "$TMP" "I Logic V3 WC.ReaperThemeZip"
cp "$TMP/I Logic V3 WC.ReaperThemeZip" "$RES/ColorThemes/"
INI="$RES/reaper.ini"
if grep -q '^lasttheme=' "$INI"; then
  sed -i '' 's#^lasttheme=.*#lasttheme=I Logic V3 WC.ReaperThemeZip#' "$INI"
else
  sed -i '' '/^\[reaper\]/a\
lasttheme=I Logic V3 WC.ReaperThemeZip' "$INI"
fi

log "Atlas presets"
for row in \
  "89 Bass BS_-_Classic_Brostep_01" \
  "93 Bass BS_-_Crazy_Growl_01" \
  "240 Bass The_OG_Growl" \
  "2040 Bass BS_-_Brostep_Time" \
  "1858 Lead noisy_bigroom_lead" \
  "1890 Keys Books_That_Smell_of_Leather" \
  "1869 Sequence Arp_Wurlspeak"; do
  set -- $row
  mkdir -p "$PRESETS/$2"
  [ -f "$PRESETS/$2/$3.atp" ] || get "https://atlas.blindproducers.org/presets/$1/download/" "$PRESETS/$2/$3.atp"
done
echo "CoolPiano skipped: 1.1G of samples, not lightweight"

log "Demo"
python3 -c 'import numpy, scipy' 2>/dev/null || die "install deps: python3 -m pip install numpy scipy"
python3 "$ROOT/make_demo.py"
if have ffmpeg; then
  ffmpeg -y -loglevel error -i "$ROOT/demo.wav" -codec:a libmp3lame -b:a 192k "$ROOT/demo.mp3"
  ffmpeg -y -loglevel error -i "$ROOT/demo.wav" -filter_complex "showspectrumpic=s=1200x480:legend=0" -frames:v 1 "$ROOT/demo-spectrum.png"
fi

log "Done"
echo "Open REAPER, then File > Open project > $ROOT/beat-lab.rpp"
echo "In ReaPack: Extensions > ReaPack > Synchronize packages"
