#!/usr/bin/env bash
# Read-only health check for a Mac running the myCRMSIM iMessage gateway app.
# Run it ON the gateway Mac (or over ssh to it). Changes nothing, needs no sudo.
# Never prints the Apple ID, phone numbers or user names.
# Usage: scripts/mac_health_check.sh
#        MAC_APP_ID=other.bundle.id scripts/mac_health_check.sh   (white-label builds)
#        GATEWAY_LATEST=0.9.80 scripts/mac_health_check.sh        (warn when older)
set -u
APP_ID="${MAC_APP_ID:-mysmsGateway.mysmsGateway}"
fail=0
ok()   { echo "PASS  $*"; }
warn() { echo "WARN  $*"; }
bad()  { echo "FAIL  $*"; fail=1; }
note() { echo "NOTE  $*"; }

[ "$(uname -s)" = "Darwin" ] || { echo "FAIL  this is not a Mac"; exit 2; }

# macOS version: the app needs Monterey 12.4 or newer.
ver="$(sw_vers -productVersion)"
model="$(sysctl -n hw.model 2>/dev/null)"
echo "INFO  macOS $ver on $model"
major="${ver%%.*}"; rest="${ver#*.}"; minor="${rest%%.*}"; [ "$rest" = "$ver" ] && minor=0
if [ "$major" -gt 12 ] || { [ "$major" -eq 12 ] && [ "$minor" -ge 4 ]; }; then
  ok "macOS $ver is 12.4 or newer"
else
  bad "macOS $ver is older than 12.4: the gateway app needs Monterey 12.4 or newer"
fi

# The app: find it by bundle id, then check it lives in /Applications.
app=""
for d in /Applications "$HOME/Applications" "$HOME/Downloads" "$HOME/Desktop"; do
  for a in "$d"/*.app; do
    [ -f "$a/Contents/Info.plist" ] || continue
    if [ "$(defaults read "$a/Contents/Info.plist" CFBundleIdentifier 2>/dev/null)" = "$APP_ID" ]; then app="$a"; break 2; fi
  done
done
if [ -z "$app" ]; then
  bad "gateway app ($APP_ID) not found. Install it from the Add Device window, or set MAC_APP_ID for a white-label build"
else
  appver="$(defaults read "$app/Contents/Info.plist" CFBundleShortVersionString 2>/dev/null)"
  case "$app" in
    /Applications/*) ok "gateway app installed in Applications ($(basename "$app"), version $appver)" ;;
    *) bad "gateway app is in $(dirname "$app"), not Applications: updates and permissions only stick in Applications" ;;
  esac
  if [ -n "${GATEWAY_LATEST:-}" ] && [ "$appver" != "$GATEWAY_LATEST" ]; then
    warn "gateway app is $appver, not $GATEWAY_LATEST (the latest you set in GATEWAY_LATEST)"
  fi
  if pgrep -f "$app/Contents/MacOS/" >/dev/null; then ok "gateway app is running"
  else bad "gateway app is not running: open it"; fi
fi

pgrep -x Messages >/dev/null && ok "Messages app is running" || warn "Messages app is not running (the gateway app normally opens it)"

# The app has to run in the account that is on screen.
console="$(stat -f %Su /dev/console 2>/dev/null)"
[ "$console" = "$(id -un)" ] && ok "this check runs in the logged-in Mac account" \
  || warn "this check runs in a different Mac account from the one on screen: run it in the gateway app's account"

# Sleep settings. A sleeping Mac stops sending and receiving.
pm="$(pmset -g 2>/dev/null)"
val() { echo "$pm" | awk -v k="$1" '$1==k {print $2; exit}'; }
for k in sleep disksleep standby autopoweroff powernap; do
  v="$(val "$k")"
  if [ -z "$v" ] || [ "$v" = "0" ]; then ok "$k is off"
  else bad "$k is $v: the Mac can go to sleep. Use the app's Setup, Stay awake 24/7, Turn sleep off"; fi
done
v="$(val displaysleep)"; [ -z "$v" ] || [ "$v" = "0" ] && ok "displaysleep is off" || warn "displaysleep is $v (the guide turns it off too)"
[ "$(val lowpowermode)" = "1" ] && warn "Low Power Mode is on" || ok "Low Power Mode is off"
# Desktop Macs only: laptops have no autorestart setting.
case "$(val autorestart)" in
  1) ok "starts up by itself after a power failure" ;;
  0) warn "does not start up after a power failure (System Settings, Energy, Start up automatically after a power failure)" ;;
esac

# Power and lid.
if pmset -g batt | grep -q "AC Power"; then ok "on mains power"
else bad "running on battery: plug the Mac in"; fi
if ioreg -r -k AppleClamshellState -d 4 2>/dev/null | grep -q '"AppleClamshellState" = Yes'; then
  bad "the laptop lid is closed: a closed lid sleeps the Mac"
fi

# Coming back after a restart.
if defaults read /Library/Preferences/com.apple.loginwindow autoLoginUser >/dev/null 2>&1; then
  ok "automatic login after a restart is set"
else
  warn "automatic login is not set: after a power cut the Mac waits at the login screen (Users & Groups, Automatically log in as)"
fi
fdesetup status 2>/dev/null | grep -q "FileVault is On" \
  && warn "FileVault is on: macOS does not allow automatic login with it on" || ok "FileVault is off"

note "not readable without the owner: Messages signed in to the right Apple ID, Full Disk Access, Control Messages, Open at login. Check the app's Setup list: every row green."
exit $fail
