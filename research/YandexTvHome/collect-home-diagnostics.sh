#!/bin/bash
# macOS Bash 3.2. Уже авторизованный ТВ. Не открывает экраны, не читает logcat.
set -u
umask 077
export LC_ALL=C
if [ "$#" -gt 1 ]; then echo 'bash collect-home-diagnostics.sh [serial]' >&2; exit 2; fi
if [ "$#" -eq 1 ]; then export ANDROID_SERIAL="$1"; fi
adb_bin=$(command -v adb || :)
if [ -z "$adb_bin" ]; then adb_bin="$HOME/Documents/adb/platform-tools/adb"; fi
if [ ! -x "$adb_bin" ]; then echo 'Не найден adb в PATH или ~/Documents/adb/platform-tools/' >&2; exit 1; fi
if [ "$("$adb_bin" get-state 2>/dev/null)" != device ]; then
  echo 'Укажите один уже авторизованный ТВ, при необходимости передайте serial первым аргументом.' >&2
  exit 1
fi
profile=$("$adb_bin" shell am get-current-user 2>/dev/null | tr -d '\r\n')
case "$profile" in ''|*[!0-9]*) echo 'Не определён пользователь Android' >&2; exit 1;; esac
out=$(mktemp ./home-diagnostics.XXXXXX) || exit 1
exec 3>>"$out" || exit 1
# Каждая строка проходит локальный фильтр. Нефильтрованные дампы не сохраняются.
sample() {
  local mode="$1" title="$2" rc
  shift 2
  printf '\n[%s] %s\n' "$(date -u '+%Y-%m-%dT%H:%M:%SZ')" "$title" >&3
  "$adb_bin" shell "$@" 2>/dev/null | awk -v mode="$mode" '
    function emit(x){print x; n++}
    function launcher(x){
      if(index(x,"com.yandex.tv.home/") || x=="com.yandex.tv.home") return "Yandex Home"
      if(index(x,"com.spocky.projengmenu/") || x=="com.spocky.projengmenu") return "Projectivy"
      if(index(x,"com.android.tv.settings/")) return "Android TV Settings"
      if(index(x,"com.yandex.tv.settings/")) return "Yandex TV Settings"
      if(index(x,"android/com.android.internal.app.ResolverActivity")) return "Android Resolver"
      if(index(x,"com.droidlogic.android.tv/")) return "DroidLogic Live TV"
      if(index(x,"com.yandex.tv.live/")) return "Yandex Live TV"
      return "other"
    }
    {sub(/\r$/, "")}
    mode=="switch" && /^(0|1|true|false)$/ {emit($0)}
    mode=="version" && $1~/^versionCode=[0-9]+$/ {
      for(j=1;j<=NF;j++)if($j~/^(versionCode|minSdk|targetSdk)=[0-9]+$/)emit($j)
    }
    mode=="version" && $1~/^versionName=[0-9]+([.][0-9]+)*$/ && length($1)<40 {emit($1)}
    mode=="sdk" && /^[0-9]+$/ {emit($0)}
    mode=="ram" && /^(MemTotal|MemAvailable|SwapFree|SwapTotal):/ && $2~/^[0-9]+$/ {emit($1 " " $2 " KiB")}
    mode=="api" && /^[[:space:]]*[0-9]+[[:space:]]+(tv_input|hdmi_control|audio|media_session|bluetooth_manager|wifi|connectivity|power|role|accessibility|display):/ {emit($2 " listed")}
    mode=="feature" && /^feature:android\.(software\.(leanback|live_tv)|hardware\.(hdmi\.cec|type\.television|bluetooth|wifi|ethernet))$/ {emit($0)}
    mode=="resolve" && /^[[:space:]]*[A-Za-z0-9_.]+\/[A-Za-z0-9_.$]+$/ {emit(launcher($1))}
    mode=="resolve" && /^No activit/ {emit("no match")}
    mode=="focus" && /mResumedActivity:|topResumedActivity=/ {emit(launcher($0))}
    mode=="ps" && $1~/^[0-9]+$/ && $2~/^[0-9]+$/ && $3~/^(com\.yandex\.(tv\.(home|services|services\.platform|settings)|io\.sdk)|com\.android\.tv\.settings|com\.spocky\.projengmenu)$/ {emit($3 " PID=" $1 " RSS_KiB=" $2)}
    mode=="cpu" && $1~/^[0-9.]+%$/ && $2~/^[0-9]+\/(com\.yandex\.(tv\.(home|services|services\.platform|settings)|io\.sdk)|com\.android\.tv\.settings|com\.spocky\.projengmenu):$/ {emit($2 " " $1)}
    mode=="cpu" && /^CPU usage from [0-9]+ms to [0-9]+ms/ {emit("window " $4 " to " $6 " " ($7=="ago"?"ago":""))}
    mode=="mem" && /^[[:space:]]*(Java Heap|Native Heap|Graphics|Code|Stack|Private Other|System|TOTAL|TOTAL PSS):[[:space:]]+[0-9]+/ {
      key=$0; sub(/:.*/, "", key); sub(/^[[:space:]]*/,"",key)
      v=$0; sub(/^[^:]*:[[:space:]]*/,"",v); sub(/[^0-9].*/,"",v)
      emit(key " " v " KiB")
    }
    mode=="frames" && /^(Total frames rendered|Janky frames|50th percentile|90th percentile|95th percentile|99th percentile|Number Missed Vsync|Number Slow UI thread|Number Slow bitmap uploads|Number Slow issue draw commands):[ 0-9.()%ms]+$/ {emit($0)}
    END {if(!n)print "Нет подходящих данных (возможны ограничения доступа или иной формат)."}
  ' >&3
  rc="${PIPESTATUS[*]}"
  if [ "$rc" != '0 0' ]; then printf 'Ошибка запроса или фильтра (%s)\n' "$rc" >&3; fi
}
sample sdk SDK getprop ro.build.version.sdk
for pkg in com.yandex.tv.home com.yandex.tv.services com.yandex.tv.services.platform com.yandex.tv.settings com.android.tv.settings com.spocky.projengmenu; do
  sample version "$pkg / версия" dumpsys package "$pkg"
done
sample api 'Службы Android' service list
sample feature 'Функции Android' pm list features
sample resolve 'HOME, кандидаты' cmd package query-activities --components --user "$profile" -a android.intent.action.MAIN -c android.intent.category.HOME
sample resolve 'HOME, выбор' cmd package resolve-activity --brief --user "$profile" -a android.intent.action.MAIN -c android.intent.category.HOME
sample switch 'ro.CVT_EN_COMMON_HOME_INTENT (гипотеза CVTE)' getprop ro.CVT_EN_COMMON_HOME_INTENT
sample resolve 'HOME + COMMON_HOME (сравнение)' cmd package resolve-activity --brief --user "$profile" -a android.intent.action.MAIN -c android.intent.category.HOME -c android.intent.category.COMMON_HOME
sample resolve 'TV_SOURCE_PLAYBACK (только разрешение действия)' cmd package resolve-activity --brief --user "$profile" -a yandex.intent.action.TV_SOURCE_PLAYBACK
for a in HOME_SETTINGS ACCESSIBILITY_SETTINGS ACCESSIBILITY_TV_OEM_LINK SETTINGS; do
  sample resolve "$a" cmd package resolve-activity --brief --user "$profile" -a "android.settings.$a"
done
for i in 1 2 3; do
  printf '\n=== Снимок %s ===\n' "$i" >&3
  sample focus 'Активный экран' dumpsys activity activities
  sample ps 'Основные процессы' ps -A -o PID,RSS,NAME
  sample cpu 'CPU, окно Android' dumpsys cpuinfo
  sample ram 'Оперативная память' cat /proc/meminfo
  for pkg in com.yandex.tv.home com.spocky.projengmenu; do
    sample mem "$pkg / память" dumpsys meminfo -s "$pkg"
    sample frames "$pkg / кадры" dumpsys gfxinfo "$pkg"
  done
  if [ "$i" -lt 3 ]; then sleep 5; fi
done
exec 3>&-
printf 'Отчёт на Mac: %s\nПеред передачей просмотрите его.\n' "$out"
