#!/bin/zsh

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
PROJECT_PATH="$ROOT_DIR/Date Calculator.xcodeproj"
SCHEME="Date Calculator"
DERIVED_DATA_PATH="$ROOT_DIR/.DerivedData/AppStoreScreenshots"
OUTPUT_DIR="$ROOT_DIR/AppStoreSubmission/generated-screenshots"
BUNDLE_ID="com.jianping.Date-Calculator"
APP_PATH="$DERIVED_DATA_PATH/Build/Products/Debug-iphonesimulator/Date Calculator.app"
SIMULATOR_NAME="DateCal App Store 14 Plus"
DEVICE_TYPE_CANDIDATES=(
  "iPhone 14 Plus"
  "iPhone 12 Pro Max"
)

mkdir -p "$OUTPUT_DIR"

latest_runtime_id() {
  xcrun simctl list runtimes available \
    | sed -nE 's/.*(com\.apple\.CoreSimulator\.SimRuntime\.iOS-[0-9-]+).*/\1/p' \
    | tail -n 1
}

find_existing_device() {
  xcrun simctl list devices available \
    | sed -nE "s/^[[:space:]]*${SIMULATOR_NAME// /[[:space:]]+}[[:space:]]+\\(([A-F0-9-]+)\\)[[:space:]]+\\((Booted|Shutdown)\\)$/\\1/p" \
    | head -n 1
}

create_device() {
  local runtime_id="$1"
  local device_name

  for device_name in "${DEVICE_TYPE_CANDIDATES[@]}"; do
    if xcrun simctl create "$SIMULATOR_NAME" "$device_name" "$runtime_id" >/tmp/datecal-simctl-create.log 2>&1; then
      cat /tmp/datecal-simctl-create.log
      return 0
    fi
  done

  cat /tmp/datecal-simctl-create.log
  return 1
}

SIMULATOR_ID="$(find_existing_device || true)"

if [[ -z "$SIMULATOR_ID" ]]; then
  RUNTIME_ID="$(latest_runtime_id)"
  if [[ -z "$RUNTIME_ID" ]]; then
    echo "No available iOS simulator runtime found." >&2
    exit 1
  fi

  create_device "$RUNTIME_ID"
  SIMULATOR_ID="$(tr -d '\n' </tmp/datecal-simctl-create.log)"
fi

if [[ -z "$SIMULATOR_ID" ]]; then
  echo "Unable to locate or create a simulator for App Store screenshots." >&2
  exit 1
fi

cleanup() {
  xcrun simctl terminate "$SIMULATOR_ID" "$BUNDLE_ID" >/dev/null 2>&1 || true
  xcrun simctl status_bar "$SIMULATOR_ID" clear >/dev/null 2>&1 || true
}

trap cleanup EXIT

xcrun simctl boot "$SIMULATOR_ID" >/dev/null 2>&1 || true
xcrun simctl bootstatus "$SIMULATOR_ID" -b

xcrun simctl status_bar "$SIMULATOR_ID" override \
  --time 9:41 \
  --dataNetwork wifi \
  --wifiBars 3 \
  --cellularMode active \
  --cellularBars 4 \
  --batteryState charged \
  --batteryLevel 100

xcodebuild build \
  -project "$PROJECT_PATH" \
  -scheme "$SCHEME" \
  -destination "platform=iOS Simulator,id=$SIMULATOR_ID" \
  -derivedDataPath "$DERIVED_DATA_PATH" \
  CODE_SIGNING_ALLOWED=NO \
  ONLY_ACTIVE_ARCH=YES

xcrun simctl uninstall "$SIMULATOR_ID" "$BUNDLE_ID" >/dev/null 2>&1 || true
xcrun simctl install "$SIMULATOR_ID" "$APP_PATH"

capture_screenshot() {
  local scenario="$1"
  local filename="$2"

  xcrun simctl terminate "$SIMULATOR_ID" "$BUNDLE_ID" >/dev/null 2>&1 || true
  SIMCTL_CHILD_DATECAL_SCREENSHOT_SCENARIO="$scenario" \
    xcrun simctl launch "$SIMULATOR_ID" "$BUNDLE_ID" >/dev/null
  sleep 2
  xcrun simctl io "$SIMULATOR_ID" screenshot "$OUTPUT_DIR/$filename"
}

capture_screenshot "offset_after" "01-offset-after.png"
capture_screenshot "offset_before" "02-offset-before.png"
capture_screenshot "days_between" "03-days-between.png"

sips -g pixelWidth -g pixelHeight "$OUTPUT_DIR"/*.png
