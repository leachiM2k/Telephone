#!/usr/bin/env zsh
#
# Build, sign, package and notarize Telephone as a distributable .pkg.
#
# Prerequisites (one-time):
#
#   1. A "Developer ID Application" AND a "Developer ID Installer"
#      certificate in your login keychain. Both come from your Apple
#      Developer account and are different from the "Apple Development"
#      certificate used for local runs.
#
#   2. Stored notarytool credentials:
#        xcrun notarytool store-credentials telephone-notary \
#            --apple-id you@example.com \
#            --team-id 7X82XWJLCY \
#            --password <app-specific-password>
#
# Override any value by exporting the matching environment variable before
# running this script.

set -euo pipefail
cd "$(dirname "$0")"

SCHEME="${SCHEME:-Telephone}"
CONFIGURATION="${CONFIGURATION:-Release}"
TEAM_ID="${TEAM_ID:-7X82XWJLCY}"
APP_IDENTITY="${APP_IDENTITY:-Developer ID Application: YOUR NAME (${TEAM_ID})}"
INSTALLER_IDENTITY="${INSTALLER_IDENTITY:-Developer ID Installer: YOUR NAME (${TEAM_ID})}"
NOTARY_PROFILE="${NOTARY_PROFILE:-telephone-notary}"

APP_NAME="Telephone"
BUNDLE_ID="com.tlphn.Telephone"
DERIVED="${DERIVED:-build_release}"
OUT_DIR="${OUT_DIR:-Builds}"

APP_PATH="${DERIVED}/Build/Products/${CONFIGURATION}/${APP_NAME}.app"
UNSIGNED_PKG="${OUT_DIR}/${APP_NAME}-unsigned.pkg"
SIGNED_PKG="${OUT_DIR}/${APP_NAME}.pkg"

echo "==> Building ${SCHEME} (${CONFIGURATION}) with Developer ID signing"
xcodebuild \
    -project "${APP_NAME}.xcodeproj" \
    -scheme "${SCHEME}" \
    -configuration "${CONFIGURATION}" \
    -derivedDataPath "${DERIVED}" \
    CODE_SIGN_STYLE=Manual \
    CODE_SIGN_IDENTITY="${APP_IDENTITY}" \
    DEVELOPMENT_TEAM="${TEAM_ID}" \
    PROVISIONING_PROFILE_SPECIFIER="" \
    OTHER_CODE_SIGN_FLAGS="--timestamp" \
    clean build

[[ -d "${APP_PATH}" ]] || { echo "ERROR: ${APP_PATH} not found." >&2; exit 1; }

mkdir -p "${OUT_DIR}"

# Sync mounts (File Provider, WorkDrive, iCloud Drive) may not have the
# app's bytes materialized on disk, which makes codesign/pkgbuild fail with
# "host has no guest with the requested attributes". Stage to local disk
# first to force materialization and strip quarantine xattrs.
STAGE_DIR="$(mktemp -d -t telephone-pkg)"
trap 'rm -rf "${STAGE_DIR}"' EXIT
echo "==> Staging app to ${STAGE_DIR}"
ditto "${APP_PATH}" "${STAGE_DIR}/${APP_NAME}.app"
xattr -cr "${STAGE_DIR}/${APP_NAME}.app"

echo "==> Verifying app signature"
codesign --verify --deep --strict --verbose=2 "${STAGE_DIR}/${APP_NAME}.app"

VERSION="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' \
    "${STAGE_DIR}/${APP_NAME}.app/Contents/Info.plist")"

echo "==> Building component package (version ${VERSION})"
pkgbuild \
    --install-location "/Applications" \
    --component "${STAGE_DIR}/${APP_NAME}.app" \
    --identifier "${BUNDLE_ID}.pkg" \
    --version "${VERSION}" \
    "${UNSIGNED_PKG}"

echo "==> Signing package with ${INSTALLER_IDENTITY}"
productsign --sign "${INSTALLER_IDENTITY}" "${UNSIGNED_PKG}" "${SIGNED_PKG}"
rm -f "${UNSIGNED_PKG}"

echo "==> Notarizing (this can take a few minutes)"
xcrun notarytool submit "${SIGNED_PKG}" --keychain-profile "${NOTARY_PROFILE}" --wait

echo "==> Stapling notarization ticket"
xcrun stapler staple "${SIGNED_PKG}"

echo "==> Done: ${SIGNED_PKG}"
