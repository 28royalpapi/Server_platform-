#!/usr/bin/env bash
set -euo pipefail

APP="artifacts/Server-Android-debug.apk"
TEST="apps/android-caller/app/build/outputs/apk/androidTest/debug/app-debug-androidTest.apk"
test -s "$APP"
test -s "$TEST"

adb install "$APP"
adb install "$TEST"

PACKAGE="com.server.caller.debug"
RUNNER="com.server.caller.debug.test/androidx.test.runner.AndroidJUnitRunner"

# Grant only the Android role and permissions that the Receiver explicitly asks for.
adb shell cmd role add-role-holder --user 0 android.app.role.CALL_SCREENING "$PACKAGE"
adb shell pm grant "$PACKAGE" android.permission.READ_CONTACTS
adb shell pm grant "$PACKAGE" android.permission.POST_NOTIFICATIONS

# Simulate a cellular voice path with Wi-Fi and mobile data unavailable.
adb shell svc wifi disable
adb emu gsm voice home
adb emu gsm data off
adb shell settings put global airplane_mode_on 0

run_test() {
  local method="$1"
  local output
  output="$(adb shell am instrument -w -e class "com.server.caller.OfflineWakeReceiverSmokeTest#${method}" "$RUNNER" 2>&1)" || {
    printf '%s\n' "$output"
    return 1
  }
  printf '%s\n' "$output"
  grep -Fq "OK (1 test)" <<<"$output" || {
    echo "FAIL: instrumentation method ${method} did not report OK (1 test)." >&2
    return 1
  }
}

run_test seedKnownServerCallerAndVerifyLocalMatch
adb emu gsm call +2348012345678
sleep 3
run_test gsmWakeCallProducesServerNotification
adb emu gsm cancel +2348012345678 || true

adb emu gsm call +2348098765432
sleep 3
run_test gsmWakeCallFromDifferentServerCallerProducesServerNotification
adb emu gsm cancel +2348098765432 || true

echo "PASS: all three offline wake instrumentation tests passed for the single Server app."
