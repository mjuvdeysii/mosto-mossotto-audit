#!/usr/bin/env bash
# Moss & Otto (摸索台灯) — Public Standalone Binary Privacy & Zero-Network Verifier
# License: MIT
#
# Verifies any compiled Mossling.ipa, Mossling.app, or MosslingWidgetExtension.appex
# using standard macOS Apple Developer tools (otool, nm, codesign, PlistBuddy, shasum)
# with zero source-code access required.
#
# Usage:
#   bash verify_mossotto_ipa.sh /path/to/Mossling.ipa
#   bash verify_mossotto_ipa.sh /path/to/Mossling.app

set -euo pipefail

if [[ $# -lt 1 ]]; then
  echo "Usage: bash $0 <path-to-Mossling.ipa | Mossling.app | MosslingWidgetExtension.appex>"
  exit 1
fi

INPUT_PATH="$1"
TMP_EXTRACT=""
cleanup() {
  if [[ -n "$TMP_EXTRACT" && -d "$TMP_EXTRACT" ]]; then
    rm -rf "$TMP_EXTRACT"
  fi
}
trap cleanup EXIT

APP_DIR=""
APPEX_DIR=""

if [[ "$INPUT_PATH" == *.ipa && -f "$INPUT_PATH" ]]; then
  TMP_EXTRACT="$(mktemp -d)"
  unzip -q "$INPUT_PATH" -d "$TMP_EXTRACT"
  APP_DIR="$(find "$TMP_EXTRACT/Payload" -maxdepth 1 -name "*.app" | head -n 1)"
  APPEX_DIR="$(find "$APP_DIR/PlugIns" -maxdepth 1 -name "*.appex" 2>/dev/null | head -n 1 || true)"
elif [[ "$INPUT_PATH" == *.app && -d "$INPUT_PATH" ]]; then
  APP_DIR="$INPUT_PATH"
  APPEX_DIR="$(find "$APP_DIR/PlugIns" -maxdepth 1 -name "*.appex" 2>/dev/null | head -n 1 || true)"
elif [[ "$INPUT_PATH" == *.appex && -d "$INPUT_PATH" ]]; then
  APPEX_DIR="$INPUT_PATH"
else
  echo "ERROR: Could not open .ipa, .app, or .appex at: $INPUT_PATH"
  exit 1
fi

FAILURES=0
pass() { printf "PASS  %s\n" "$1"; }
fail() { printf "FAIL  %s -> %s\n" "$1" "$2"; FAILURES=$((FAILURES + 1)); }

echo "=================================================================="
echo " Moss & Otto (Mosto Works) — Independent Binary Privacy Audit"
echo "=================================================================="

if [[ -n "$APP_DIR" ]]; then
  APP_BIN_NAME="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleExecutable' "$APP_DIR/Info.plist" 2>/dev/null || echo Mossling)"
  APP_BIN="$APP_DIR/$APP_BIN_NAME"
  if [[ ! -f "$APP_BIN" ]]; then
    echo "ERROR: Missing main app executable at $APP_BIN"
    exit 1
  fi
  echo "Main App Bundle      : $(basename "$APP_DIR")"
  echo "Main App SHA-256     : $(shasum -a 256 "$APP_BIN" | awk '{print $1}')"
fi

if [[ -n "$APPEX_DIR" && -d "$APPEX_DIR" ]]; then
  EXT_BIN_NAME="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleExecutable' "$APPEX_DIR/Info.plist" 2>/dev/null || basename "$APPEX_DIR" .appex)"
  EXT_BIN="$APPEX_DIR/$EXT_BIN_NAME"
  if [[ -f "$EXT_BIN" ]]; then
    echo "Widget Extension     : $(basename "$APPEX_DIR")"
    echo "Widget SHA-256       : $(shasum -a 256 "$EXT_BIN" | awk '{print $1}')"
  fi
fi
echo "------------------------------------------------------------------"

# 1. Main App Mach-O linked frameworks & symbols
if [[ -n "$APP_DIR" ]]; then
  APP_LIBS="$(otool -L "$APP_BIN")"
  if echo "$APP_LIBS" | grep -E "AdSupport|AppTrackingTransparency|WebKit|SafariServices|Social|GameKit|Firebase|AppsFlyer|Mixpanel|Amplitude|Sentry" >/dev/null 2>&1; then
    fail "app.otool_zero_tracking_ad_and_web_frameworks" "Forbidden framework linked"
  else
    pass "app.otool_zero_tracking_ad_and_web_frameworks"
  fi

  APP_SYMS="$(nm -u "$APP_BIN" 2>/dev/null || true)"
  if echo "$APP_SYMS" | grep -E "NSURLSession|NSURLConnection|nw_connection|SCNetworkReachability|CFSocket|CFStreamCreatePairWithSocket|_socket$|_connect$" >/dev/null 2>&1; then
    fail "app.nm_zero_network_and_socket_symbols" "Forbidden network/socket symbol imported"
  else
    pass "app.nm_zero_network_and_socket_symbols"
  fi

  # Entitlements: no network client/server, no iCloud
  APP_ENT="$(codesign -d --entitlements :- "$APP_DIR" 2>/dev/null || true)"
  if echo "$APP_ENT" | grep -E "com\.apple\.security\.network\.client|com\.apple\.security\.network\.server|com\.apple\.developer\.icloud" >/dev/null 2>&1; then
    fail "app.codesign_zero_network_and_icloud_entitlements" "Unexpected network/iCloud entitlement"
  else
    pass "app.codesign_zero_network_and_icloud_entitlements"
  fi

  # Info.plist hardening checks
  FILE_SHARING="$(/usr/libexec/PlistBuddy -c 'Print :UIFileSharingEnabled' "$APP_DIR/Info.plist" 2>/dev/null || echo missing)"
  OPEN_IN_PLACE="$(/usr/libexec/PlistBuddy -c 'Print :LSSupportsOpeningDocumentsInPlace' "$APP_DIR/Info.plist" 2>/dev/null || echo missing)"
  if [[ "$FILE_SHARING" == "false" && "$OPEN_IN_PLACE" == "false" ]]; then
    pass "app.plist_file_sharing_disabled"
  else
    fail "app.plist_file_sharing_disabled" "UIFileSharingEnabled=$FILE_SHARING LSSupportsOpeningDocumentsInPlace=$OPEN_IN_PLACE"
  fi

  if /usr/libexec/PlistBuddy -c 'Print :NSPhotoLibraryUsageDescription' "$APP_DIR/Info.plist" >/dev/null 2>&1; then
    fail "app.plist_no_full_photo_library_read" "Unexpected NSPhotoLibraryUsageDescription"
  else
    pass "app.plist_no_full_photo_library_read"
  fi

  # Privacy Manifest (App)
  if [[ -f "$APP_DIR/PrivacyInfo.xcprivacy" ]] && \
     grep -A1 "<key>NSPrivacyTracking</key>" "$APP_DIR/PrivacyInfo.xcprivacy" | grep -q "<false/>" && \
     grep -A1 "<key>NSPrivacyCollectedDataTypes</key>" "$APP_DIR/PrivacyInfo.xcprivacy" | grep -q "<array/>"; then
    pass "app.privacy_manifest_zero_tracking_zero_collection"
  else
    fail "app.privacy_manifest_zero_tracking_zero_collection" "Missing or non-compliant PrivacyInfo.xcprivacy"
  fi
fi

# 2. Widget Extension Mach-O linked frameworks, symbols & privacy manifest
if [[ -n "$APPEX_DIR" && -f "${EXT_BIN:-}" ]]; then
  EXT_LIBS="$(otool -L "$EXT_BIN")"
  if echo "$EXT_LIBS" | grep -E "CFNetwork|Network\.framework|WebKit|SafariServices|StoreKit|AdSupport|AppTrackingTransparency|GameKit|Social" >/dev/null 2>&1; then
    fail "widget.otool_zero_network_and_tracking_frameworks" "Forbidden framework linked in widget"
  else
    pass "widget.otool_zero_network_and_tracking_frameworks"
  fi

  EXT_SYMS="$(nm -u "$EXT_BIN" 2>/dev/null || true)"
  if echo "$EXT_SYMS" | grep -E "NSURLSession|NSURLConnection|nw_connection|SCNetworkReachability|CFSocket|CFStreamCreatePairWithSocket|_socket$|_connect$" >/dev/null 2>&1; then
    fail "widget.nm_zero_network_and_socket_symbols" "Forbidden network/socket symbol in widget"
  else
    pass "widget.nm_zero_network_and_socket_symbols"
  fi

  if [[ -f "$APPEX_DIR/PrivacyInfo.xcprivacy" ]] && \
     grep -A1 "<key>NSPrivacyTracking</key>" "$APPEX_DIR/PrivacyInfo.xcprivacy" | grep -q "<false/>" && \
     grep -A1 "<key>NSPrivacyCollectedDataTypes</key>" "$APPEX_DIR/PrivacyInfo.xcprivacy" | grep -q "<array/>"; then
    pass "widget.privacy_manifest_zero_tracking_zero_collection"
  else
    fail "widget.privacy_manifest_zero_tracking_zero_collection" "Missing or non-compliant widget PrivacyInfo.xcprivacy"
  fi
fi

echo "------------------------------------------------------------------"
if [[ "$FAILURES" -eq 0 ]]; then
  echo "RESULT: ALL CHECKS PASSED (0 failures)"
  exit 0
else
  echo "RESULT: $FAILURES CHECK(S) FAILED"
  exit 1
fi
