#!/usr/bin/env bash
set -Eeuo pipefail

mkdir -p emulator-test-output
adb version > emulator-test-output/adb-version.txt 2>&1 || true
adb devices -l > emulator-test-output/adb-devices-before.txt 2>&1 || true

APK="$(find "$GITHUB_WORKSPACE/artifacts" -type f -name '*.apk' -print -quit)"
if [[ -z "$APK" ]]; then
  echo "APK not found. Workspace contents:"
  find "$GITHUB_WORKSPACE" -maxdepth 5 -type f | head -n 120
  exit 1
fi

adb start-server
for attempt in $(seq 1 60); do
  STATE="$(adb -s emulator-5554 get-state 2>/dev/null || true)"
  if [[ "$STATE" == "device" ]]; then
    BOOTED="$(adb -s emulator-5554 shell getprop sys.boot_completed 2>/dev/null | tr -d '\r' || true)"
    [[ "$BOOTED" == "1" ]] && break
  else
    adb reconnect offline >/dev/null 2>&1 || true
  fi
  sleep 5
done

adb -s emulator-5554 get-state > emulator-test-output/adb-state.txt
adb -s emulator-5554 shell getprop sys.boot_completed > emulator-test-output/boot-completed.txt
test "$(tr -d '\r' < emulator-test-output/adb-state.txt)" = "device"
test "$(tr -d '\r' < emulator-test-output/boot-completed.txt)" = "1"

adb devices -l > emulator-test-output/adb-devices-ready.txt 2>&1

# Android may report boot complete before PackageManager is ready. Probe it,
# then retry installation when transient emulator service pipes disconnect.
INSTALLED=0
for attempt in $(seq 1 8); do
  if adb -s emulator-5554 shell cmd package list packages >/dev/null 2>&1; then
    if adb -s emulator-5554 install -r "$APK"; then
      INSTALLED=1
      break
    fi
  fi
  echo "PackageManager/install attempt $attempt failed; waiting for emulator services."
  adb -s emulator-5554 shell getprop sys.boot_completed >> emulator-test-output/boot-rechecks.txt 2>&1 || true
  adb -s emulator-5554 shell dumpsys activity services >> emulator-test-output/service-rechecks.txt 2>&1 || true
  sleep 12
done
if [[ "$INSTALLED" -ne 1 ]]; then
  adb -s emulator-5554 logcat -d -t 5000 > emulator-test-output/install-failure-logcat.txt 2>&1 || true
  echo "APK installation failed after PackageManager readiness retries."
  exit 1
fi
adb logcat -c
adb -s emulator-5554 shell monkey -p org.loki.echoesofaether 1

# Do not treat a live PID as proof that the Godot scene has initialized.
# Wait for the explicit marker emitted at the end of the main scene's _ready().
READY=0
for attempt in $(seq 1 150); do
  adb -s emulator-5554 logcat -d -t 5000 > emulator-test-output/startup-logcat.txt 2>&1 || true
  if grep -Fq "EOA_BOOT_READY" emulator-test-output/startup-logcat.txt; then
    READY=1
    break
  fi
  PID="$(adb -s emulator-5554 shell pidof org.loki.echoesofaether 2>/dev/null | tr -d '\r' || true)"
  # The launcher activity can be scheduled before Android creates the app PID.
  # Keep polling through this normal startup gap instead of failing immediately.
  sleep 2
done

PID="$(adb -s emulator-5554 shell pidof org.loki.echoesofaether | tr -d '\r' || true)"
printf '%s\n' "$PID" > emulator-test-output/process-id.txt
if [[ -z "$PID" || "$READY" -ne 1 ]]; then
  adb -s emulator-5554 logcat -d -t 8000 > emulator-test-output/logcat.txt 2>&1 || true
  echo "Godot main scene did not report EOA_BOOT_READY within the startup window."
  exit 1
fi

# Dismiss an emulator launcher ANR dialog if it stole focus during startup.
adb -s emulator-5554 shell dumpsys window windows > emulator-test-output/window-before-capture.txt 2>&1 || true
if grep -qi "Application Not Responding" emulator-test-output/window-before-capture.txt; then
  adb -s emulator-5554 shell input keyevent 4
  sleep 5
fi
# Warm up gameplay rendering before measuring frame pacing.
adb -s emulator-5554 shell dumpsys gfxinfo org.loki.echoesofaether reset >/dev/null 2>&1 || true
sleep 15

# Activity dump formats vary by Android version; retain the dump for diagnosis
# without failing solely because a particular Activity label is absent.
adb shell dumpsys activity activities > emulator-test-output/activity.txt 2>&1 || true
adb shell dumpsys window windows > emulator-test-output/window.txt 2>&1 || true
grep -Ei 'mResumedActivity|topResumedActivity|ResumedActivity|mCurrentFocus|mFocusedApp' emulator-test-output/activity.txt emulator-test-output/window.txt > emulator-test-output/foreground-activity.txt || true

adb exec-out screencap -p > emulator-test-output/launch-screen.png
test -s emulator-test-output/launch-screen.png
timeout 30s adb -s emulator-5554 shell dumpsys meminfo org.loki.echoesofaether > emulator-test-output/meminfo.txt 2>&1 || true
adb -s emulator-5554 shell dumpsys gfxinfo org.loki.echoesofaether > emulator-test-output/gfxinfo.txt 2>&1 || true
adb -s emulator-5554 shell dumpsys cpuinfo | grep -F 'org.loki.echoesofaether' > emulator-test-output/cpuinfo.txt || true
adb -s emulator-5554 logcat -d -t 8000 > emulator-test-output/logcat.txt
if grep -Ei 'FATAL EXCEPTION|Fatal signal|SCRIPT ERROR|Failed to load script|Unable to load' emulator-test-output/logcat.txt; then
  echo 'Android emulator reported a fatal, script, or resource-load error.'
  exit 1
fi
grep -E 'TOTAL PSS|TOTAL RSS' emulator-test-output/meminfo.txt || true
grep -E 'Total frames rendered|Janky frames|90th percentile|95th percentile|99th percentile' emulator-test-output/gfxinfo.txt || true
