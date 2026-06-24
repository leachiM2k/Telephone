# Building Telephone

Fork-spezifische Anleitung für einen lokalen Build auf Apple Silicon (arm64).
Voraussetzung: Xcode + Command Line Tools, `autoconf` (`brew install autoconf`).

## 1. Dependencies bauen

Einmalig — die fertigen Static-Libs landen unter `ThirdParty/` und sind gitignored.
Die Build-Befehle stehen ausführlich in [`README.md`](README.md). Kurzüberblick:

| Library     | Version  | Quelle |
| ----------- | -------- | ------ |
| Opus        | 1.5.2    | https://downloads.xiph.org/releases/opus/ |
| LibreSSL    | 4.3.1    | https://ftp.openbsd.org/pub/OpenBSD/LibreSSL/ |
| PJSIP       | 2.15.1   | https://github.com/pjsip/pjproject |

PJSIP-Patches in `ThirdParty/PJSIP/patches/` müssen **vor** `./configure` angewendet
werden (`patch -p0 -i <patch>`). Wichtig: PJSIP mit `--enable-libwebrtc-aec3
CXXFLAGS='... -std=c++17 ...'` konfigurieren, sonst fällt die Echo Cancellation
auf das langsame Speex zurück.

## 2. Telephone.app bauen

```bash
cd /Users/rotmanov/git/sipgate/Telephone

xcodebuild -project Telephone.xcodeproj -target Telephone \
  -configuration Release -arch arm64 \
  CODE_SIGN_IDENTITY="" \
  CODE_SIGNING_REQUIRED=NO \
  CODE_SIGNING_ALLOWED=NO \
  DEVELOPMENT_TEAM="" \
  build
```

Output: `build/Release/Telephone.app`.

Für einen Debug-Build den `-configuration Release` durch `-configuration Debug`
ersetzen — Output landet dann unter `build/Debug/`.

## 3. Sandbox-Signing (wichtig!)

Ohne diesen Schritt sieht die App eine leere, eigene Preferences-Domain statt
dem Container der App-Store-Version, und du startest mit nackten Settings.

```bash
APP=build/Release/Telephone.app

# Embedded Frameworks und XPC-Service ad-hoc signieren
for f in "$APP"/Contents/Frameworks/*.framework "$APP"/Contents/XPCServices/*.xpc; do
  codesign --force --sign - "$f"
done

# Main App mit Sandbox-Entitlements signieren.
# KEIN --options runtime — Hardened Runtime + ad-hoc Signing blockt via Library
# Validation das Laden der ebenfalls ad-hoc-signierten Frameworks.
codesign --force --sign - \
  --entitlements Telephone/Telephone.entitlements \
  "$APP"
```

Verifizieren:

```bash
codesign -d --entitlements - "$APP" 2>&1 | grep app-sandbox
# → [Key] com.apple.security.app-sandbox  [Bool] true
```

## 4. Starten

```bash
open build/Release/Telephone.app
```

Falls beim ersten Start ein Gatekeeper-Dialog erscheint: Rechtsklick im Finder
→ "Öffnen" → "Trotzdem öffnen". Folgestarts gehen dann direkt.

Da der Self-Build die Bundle-ID `com.tlphn.Telephone` mit der App-Store-Version
teilt und ebenfalls sandboxed läuft, sehen beide denselben
`~/Library/Containers/com.tlphn.Telephone/`-Container. Accounts, History und
Settings sind synchron — egal welche Variante du startest.

Beim ersten Sandbox-Start einer neu signierten Version kann macOS einmalig
Mikrofon-/Audio-Permissions neu abfragen — einfach genehmigen.

## Troubleshooting

**Crash beim Start, "Library not loaded" / "different Team IDs":**
Schritt 3 wurde mit `--options runtime` gemacht. Lass die Flag weg.

**Settings sind leer obwohl Schritt 3 lief:**
Prüfen, ob die App-Sandbox-Entitlement wirklich eingebettet ist:
`codesign -d --entitlements - $APP | grep app-sandbox`.
Wenn nicht: nochmal Schritt 3.

**Build-Fehler "no signing certificate":**
Die `CODE_SIGN_*=""` und `DEVELOPMENT_TEAM=""` Argumente an `xcodebuild`
nicht vergessen — sonst sucht Xcode das Original-Developer-Cert (B5WSA37RY8).

**`xcodebuild` linkt nicht gegen die neuen Libraries:**
Sicherstellen, dass `ThirdParty/{Opus,LibreSSL,PJSIP}/lib/*.a` existieren
und arm64 sind: `lipo -info ThirdParty/PJSIP/lib/libpjsua-arm-apple-darwin.a`.
