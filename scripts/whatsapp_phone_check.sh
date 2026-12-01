#!/usr/bin/env bash
# Read-only check of the Android phone that owns a myCRMSIM WhatsApp line.
# The WhatsApp session runs on myCRMSIM's servers; the phone only has to keep
# WhatsApp installed, online and not out of storage. Changes nothing.
# Never prints the device serial or phone numbers.
set -u
fail=0
ok()   { echo "PASS  $*"; }
warn() { echo "WARN  $*"; }
bad()  { echo "FAIL  $*"; fail=1; }

command -v adb >/dev/null || { echo "FAIL  adb is not installed on this computer"; exit 2; }
state="$(adb get-state 2>&1 | tr -d '\r')"
case "$state" in
  device) ok "phone connected and authorized" ;;
  *unauthorized*) bad "phone is 'unauthorized': unlock it and tap Allow"; exit 1 ;;
  *) bad "no phone found over adb ($state)"; exit 1 ;;
esac
sh() { adb shell "$@" 2>/dev/null | tr -d '\r'; }

echo "INFO  Android $(sh getprop ro.build.version.release), $(sh getprop ro.product.manufacturer) $(sh getprop ro.product.model)"

pkgs="$(sh pm list packages)"
found=0
for p in com.whatsapp com.whatsapp.w4b; do
  if echo "$pkgs" | grep -qx "package:$p"; then
    found=1
    name="WhatsApp"; [ "$p" = "com.whatsapp.w4b" ] && name="WhatsApp Business"
    ok "$name installed ($(sh dumpsys package "$p" | grep -m1 versionName | xargs))"
  fi
done
[ "$found" = 1 ] || bad "neither WhatsApp nor WhatsApp Business is installed: the linked session stops without it"

# Storage: a nearly full phone makes WhatsApp slow and drops the linked session.
free_line="$(sh dumpsys diskstats | grep -m1 '^Data-Free')"
pct="$(echo "$free_line" | sed -n 's/.*= *\([0-9]*\)% free.*/\1/p')"
if [ -z "$pct" ]; then warn "could not read free storage"
elif [ "$pct" -lt 5 ]; then bad "only ${pct}% storage free: clear WhatsApp media (Settings, Storage and data, Manage storage)"
elif [ "$pct" -lt 15 ]; then warn "${pct}% storage free: clear WhatsApp media soon"
else ok "${pct}% storage free"; fi

[ "$(sh settings get global airplane_mode_on)" = "1" ] && bad "airplane mode is ON: the phone is offline" || ok "airplane mode is off"
[ "$(sh settings get global auto_time)" = "1" ] && ok "date and time set automatically" \
  || warn "automatic date and time is off: a wrong clock can break WhatsApp's connection"

echo "NOTE  the phone may be off once linked, but a phone offline for a long time ends the session. Check the number on WhatsApp Devices: WA Status Active, Last State CONNECTED."
exit $fail
