#!/bin/zsh
# Construit mSLICE.app : ffmpeg / ffprobe embarqués (Contents/Helpers), serveur MCP mslice-mcp (Contents/MacOS), extension Finder (PlugIns), signature locale stable, installation.
#   DEV=1        : édition de développement « mSLICE DEV.app » (bundle id …dev, données à part), dans le dossier du projet, non installée.
#   NO_INSTALL=1 : ne pas installer.   UNIVERSAL=1 : arm64 + x86_64 (publication).   VERSION=x.y.z : version.
set -euo pipefail
cd "$(dirname "$0")"
TOOLS=/Volumes/SKYRIM/TOOLS
VERSION="${VERSION:-$( (git tag --list 'v[0-9]*' --sort=-v:refname 2>/dev/null || true) | head -1 | sed 's/^v//')}"
VERSION="${VERSION:-0.1.0}"
BUILD="$(git rev-list --count HEAD 2>/dev/null || echo 1)"
if [ -n "${DEV:-}" ]; then APP="mSLICE DEV.app"; ID="fr.stephan.mslice.dev"; NAME="mSLICE DEV"; SCHEME="mslice-dev"; OPT=(-Onone -g); else APP="mSLICE.app"; ID="fr.stephan.mslice"; NAME="mSLICE"; SCHEME="mslice"; OPT=(-O); fi
DEST="${MSLICE_INSTALL_DIR:-$HOME/Applications/Applications Personnelles}"

# fichiers communs : Socle et mise à jour automatique, recopiés à chaque build
[ -f "$TOOLS/DESIGN/Socle/swift/Socle.swift" ] && cp "$TOOLS/DESIGN/Socle/swift/Socle.swift" Sources/Socle.swift
for f in Updater.swift UpdaterView.swift; do [ -f "/Volumes/OWC 6To/TAF/DEV/_TOOLS/shared/$f" ] && cp "/Volumes/OWC 6To/TAF/DEV/_TOOLS/shared/$f" Sources/$f; done
[ -f "$TOOLS/DESIGN/Socle/swift/InterfaceZoom.swift" ] && cp "$TOOLS/DESIGN/Socle/swift/InterfaceZoom.swift" Sources/InterfaceZoom.swift
./ffmpeg/build_ffmpeg.sh
FF="$HOME/Library/Caches/mSLICE-ffmpeg/out/bin"

rm -rf "${APP:?}" build
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources" "$APP/Contents/Helpers" build
# L'édition de développement n'embarque pas l'extension Finder (FINDER=1 pour l'essayer) : macOS l'enregistre dès qu'on lance l'appli,
# et elle apparaissait sous le même nom « mSLICE » que celle de l'appli installée.
EXT="$APP/Contents/PlugIns/FinderExt.appex"; [ -n "${DEV:-}" ] && [ -z "${FINDER:-}" ] && EXT=""
[ -n "$EXT" ] && mkdir -p "$EXT/Contents/MacOS"
ARCHS=(arm64); [ -n "${UNIVERSAL:-}" ] && ARCHS=(arm64 x86_64)
# noyau sans interface partagé avec le serveur MCP (mslice-mcp)
CORE=(Sources/Tools.swift Sources/MediaInfo.swift Sources/Model.swift Sources/Exporter.swift Sources/L10n.swift Sources/L10nAgent.swift Sources/SessionStore.swift Sources/Silence.swift Sources/AgentCore.swift Sources/AgentBridge.swift Sources/Proxies.swift Sources/L10nFind.swift Sources/L10nDialogues.swift Sources/L10nPlural.swift Sources/L10nTour.swift Sources/Analysis/*.swift)
for arch in $ARCHS; do
  swiftc $OPT -swift-version 5 -target $arch-apple-macos14.0 -o build/mSLICE-$arch Sources/*.swift Sources/Analysis/*.swift
  swiftc $OPT -swift-version 5 -target $arch-apple-macos14.0 -parse-as-library -application-extension -module-name FinderExt -framework FinderSync \
    -Xlinker -e -Xlinker _NSExtensionMain -o build/FinderExt-$arch FinderExt/*.swift
  swiftc $OPT -swift-version 5 -target $arch-apple-macos14.0 -o build/mslice-mcp-$arch $CORE Sources/MCP/main.swift
done
if [ ${#ARCHS[@]} -gt 1 ]; then
  lipo -create build/mSLICE-arm64 build/mSLICE-x86_64 -output "$APP/Contents/MacOS/mSLICE"
  [ -n "$EXT" ] && lipo -create build/FinderExt-arm64 build/FinderExt-x86_64 -output "$EXT/Contents/MacOS/FinderExt"
  lipo -create build/mslice-mcp-arm64 build/mslice-mcp-x86_64 -output "$APP/Contents/MacOS/mslice-mcp"
else
  cp build/mSLICE-arm64 "$APP/Contents/MacOS/mSLICE"; [ -z "$EXT" ] || cp build/FinderExt-arm64 "$EXT/Contents/MacOS/FinderExt"
  cp build/mslice-mcp-arm64 "$APP/Contents/MacOS/mslice-mcp"
fi
cp "$FF/ffmpeg" "$FF/ffprobe" "$APP/Contents/Helpers/"

sed -e "s/__ID__/$ID/g" -e "s/__NAME__/$NAME/g" -e "s/__VERSION__/$VERSION/g" -e "s/__BUILD__/$BUILD/g" -e "s/__SCHEME__/$SCHEME/g" Resources/Info.plist > "$APP/Contents/Info.plist"
[ -z "$EXT" ] || sed -e "s/__ID__/$ID/g" -e "s/__VERSION__/$VERSION/g" -e "s/__BUILD__/$BUILD/g" -e "s/__SCHEME__/$SCHEME/g" Resources/Finder-Info.plist > "$EXT/Contents/Info.plist"
[ -f assets/mSLICE.icns ] && cp assets/mSLICE.icns "$APP/Contents/Resources/AppIcon.icns"
for l in Resources/*.lproj; do cp -R "$l" "$APP/Contents/Resources/"; done
cp -R Resources/fonts "$APP/Contents/Resources/"          # police très lisible (OFL)
# licences des composants embarqués (ffmpeg LGPL, LAME, mpg123, Opus, libvpx) et de l'appli
mkdir -p "$APP/Contents/Resources/Licenses"; cp licenses/* LICENSE THIRD_PARTY_LICENSES.md "$APP/Contents/Resources/Licenses/"
# réseau DeepFilterNet3 (débruitage des voix) : modèle Core ML compilé dans les ressources
chmod -R u+w Resources/models 2>/dev/null || true
xcrun coremlcompiler compile Resources/models/DeepFilterNet3.mlpackage "$APP/Contents/Resources/" >/dev/null
[ -d "$APP/Contents/Resources/DeepFilterNet3.mlmodelc" ] || { echo "Compilation du modèle DeepFilterNet3 échouée" >&2; exit 1; }
rm -rf build

# Signature : tout (ffmpeg, extension), puis l'extension avec ses droits (sandbox), puis l'appli pour sceller l'extension finale.
SIGN="/Volumes/OWC 6To/TAF/DEV/_TOOLS/sign_app.sh"
if [ -x "$SIGN" ]; then
  "$SIGN" "$APP"
  [ -z "$EXT" ] || SIGN_ENTITLEMENTS="$PWD/Resources/Finder.entitlements" SIGN_NO_DEEP=1 "$SIGN" "$EXT"
  SIGN_NO_DEEP=1 "$SIGN" "$APP"
else codesign --force --deep -s - "$APP"; fi
# l'édition de développement (dans le dossier du projet) ne doit pas s'ajouter à « Ouvrir avec » : on la désenregistre
if [ -n "${DEV:-}" ] || [ -n "${NO_INSTALL:-}" ]; then          # la copie du dossier du projet (développement ou publication) ne doit pas s'ajouter à « Ouvrir avec »
  /System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -u "$PWD/$APP" >/dev/null 2>&1 || true
  pluginkit -r "$PWD/$APP/Contents/PlugIns/FinderExt.appex" >/dev/null 2>&1 || true      # son extension Finder ne doit pas doubler celle de l'appli installée
fi
echo "OK : $APP"

if [ -z "${DEV:-}" ] && [ -z "${NO_INSTALL:-}" ]; then
  mkdir -p "$DEST"
  osascript -e "tell application id \"$ID\" to quit" 2>/dev/null || true
  rm -rf "${DEST:?}/${APP:?}"
  cp -R "$APP" "$DEST/"
  echo "Installée : $DEST/$APP"
fi
