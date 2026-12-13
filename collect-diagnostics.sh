#!/bin/bash
# macOS Bash 3.2. Только чтение, используется уже авторизованное подключение.
set -u
umask 077
command -v adb >/dev/null || { echo "Не найден adb из Android Platform Tools" >&2; exit 1; }
if [ "$#" -gt 1 ]; then echo "bash $0 [serial]" >&2; exit 2; fi
if [ "$#" -eq 1 ]; then export ANDROID_SERIAL="$1"; fi
[ "$(adb get-state)" = device ] || { echo "Нет единственного доступного ТВ. Укажите serial." >&2; exit 1; }
user=$(adb shell am get-current-user | tr -d '\r\n')
case "$user" in ''|*[!0-9]*) echo "Не удалось определить пользователя" >&2; exit 1;; esac
file=$(mktemp "./tv-diagnostics.XXXXXX") || exit 1
exec 3>>"$file" || exit 1
section() {
  printf '\n=== %s | %s ===\n' "$(date -u '+%Y-%m-%dT%H:%M:%SZ')" "$*" >&3
  adb shell "$@" >&3 2>&1 || echo "[Ошибка запроса $?, сбор продолжен]" >&3
}
snapshot() {
  section "dumpsys role | grep -A 3 'android.app.role.HOME'"
  section "dumpsys package preferred | grep -B 10 -A 2 'category.HOME'"
  for extra in '' '-c android.intent.category.DEFAULT'; do
    for op in query-activities resolve-activity; do
      section "cmd package $op --brief --user $user -a android.intent.action.MAIN -c android.intent.category.HOME $extra"
    done
  done
  section "dumpsys activity activities | grep -E 'mResumedActivity|mFocusedActivity|mLockTaskModeState|mCurrentUser'"
  section "dumpsys window windows | grep -E 'mCurrentFocus|mFocusedApp'"
}
echo "Android user $user" >&3
for key in ro.product.device ro.product.model ro.build.display.id ro.build.version.sdk ro.build.version.incremental; do
  section getprop "$key"
done
for pkg in com.yandex.tv.services.platform com.yandex.tv.services com.yandex.tv.home com.spocky.projengmenu com.android.tv.settings com.yandex.tv.settings; do
  section "dumpsys package $pkg | grep -E 'versionCode=|versionName=|codePath=|pkgFlags=|User $user:|AccessibilityService|AccessibilitySettingsActivity|lastUpdateTime='"
done
section "dumpsys device_policy | grep -iE 'device owner|profile owner|admin=|com.yandex.tv.services.platform|persistent preferred|locktask'"
section "dumpsys package | grep -i -A 15 'persistent preferred activities'"
section settings get global device_provisioned
section settings --user "$user" get secure user_setup_complete
section "dumpsys accessibility | grep -Ei 'currentUserId|Bound services|Enabled services|Crashed services|installedServiceCount|spocky'"
for action in HOME_SETTINGS ACCESSIBILITY_SETTINGS ACCESSIBILITY_TV_OEM_LINK; do
  section cmd package resolve-activity --brief --user "$user" -a "android.settings.$action"
done
snapshot
if [ -t 0 ]; then
  printf 'Для сравнения нажмите HOME на пульте один раз, дождитесь экрана и нажмите Enter здесь. Можно пропустить, введя s: '
  if read -r answer && [ -z "$answer" ]; then echo "После ручного теста HOME" >&3; snapshot; fi
fi
section "logcat -d -b system -b main -t 2500 -v threadtime -s ActivityTaskManager:I ActivityManager:I BrickController:V PackageManager:I | grep -Ei 'HOME|spocky|BrickController|AccessibilitySettingsActivity|preferred activity' | sed -E 's/dat=[^ ]+/dat=REDACTED/g' | tail -100"
section "logcat -d -b crash -t 600 -v threadtime -s AndroidRuntime:E | grep -E 'com.android.tv.settings|Receiver not registered|unregisterReceiver|unregisterSomeReceivers|AccessibilitySettingsActivity' | tail -60"
exec 3>&-
echo "Отчёт $file. Перед передачей проверьте строки журналов и имена приложений."
