# mycrmsim-setup

Claude Code plugin for setting up and health-checking myCRMSIM gateway lines:

- **Android SMS line:** an Android phone running the SMS Gateway app. Claude drives the phone over USB with adb.
- **iMessage line:** a Mac running the iMessage gateway app. Claude works in the Mac's own terminal.
- **WhatsApp line:** a WhatsApp number linked by QR code. Nothing is installed on the phone: the session runs on myCRMSIM's servers, so the work is on the dashboard.

On both, Claude drives the myCRMSIM dashboard and HighLevel with Claude in Chrome, asks before every change, and leaves every password, token and login to the owner.

Based on George Roros's [mycrmsim-android-setup](https://github.com/ai-agents-for-agencies-coaches/mycrmsim-android-setup) (MIT).

**Proven on the devices listed in section 9. Steps marked UNTESTED in the skills have not been run end to end on every device.**

## 1. Scope

| | Android SMS line | iMessage line | WhatsApp line |
| --- | --- | --- | --- |
| Setup from start to finish | `gateway-setup` skill, the 17 steps of the [Android setup guide](https://support.mycrmsim.com/article/setting-up-your-android-device-with-mycrmsim-sms-gateway) | `imessage-setup` skill, the 15 steps of the [iMessage setup guide](https://docs.mycrmsim.com/guides/imessage-setup) | `whatsapp-setup` skill, the 10 steps of the [WhatsApp setup guide](https://docs.mycrmsim.com/guides/whatsapp-setup), with warm-up |
| Read-only health check | `gateway-health` skill, `scripts/health_check.sh` | `scripts/mac_health_check.sh` | the dashboard row (see the skill); Android phone: `scripts/whatsapp_phone_check.sh` |
| Watch a batch of texts | `scripts/watch_gateway.sh`, `scripts/recheck_status.py` | Dashboard **Device Vitals** (see the skill) | Dashboard **WA Status**, **Last State** |
| Fix a dropped line | `gateway-health` skill | `imessage-setup` skill, "Health check later" | `whatsapp-setup` skill, "When the number disconnects" |
| Undo the setup | `gateway-undo` skill | not yet | not yet |

Out of scope: bulk sending, storing credentials, rooting a phone, signing in to Apple, and any change to billing.

## 2. Requirements

| Requirement | Android | iMessage | WhatsApp |
| --- | --- | --- | --- |
| Claude Code | on any computer the phone plugs into | **on the gateway Mac itself** (or reaching it over ssh) | any computer |
| Claude in Chrome, owner signed in to the myCRMSIM dashboard and HighLevel | yes | yes | yes |
| HighLevel connector in Claude, connected to the sub-account the line is assigned to | for the test | for the test | for the test |
| A free line on the myCRMSIM plan | Android device | iMessage line | WhatsApp line |
| `adb` and a USB cable that carries data | yes | no | optional, Android phone check only |
| The device | Android phone with a SIM | Mac on macOS 12.4 or newer, on mains power and internet 24/7 | Android or iPhone with WhatsApp or WhatsApp Business, in the owner's hand for one QR scan |
| Apple ID for the line, and an iPhone on the same Apple ID | no | yes (iPhone optional, needed for SMS fallback) | no |
| HighLevel private integration token in `GHL_TOKEN`, Python 3 | `scripts/recheck_status.py` only | no | no |

Android package name: `com.mysmsgateway.v2` (override with `GATEWAY_PKG`). Mac bundle id: `mysmsGateway.mysmsGateway` (override with `MAC_APP_ID` for a white-label build).

## 3. Install

In Claude Code, on the computer the phone plugs into, or on the gateway Mac:

```text
/plugin marketplace add bsf2003601/mycrmsim-setup
/plugin install mycrmsim-setup@mycrmsim-setup
```

Restart Claude Code after installing. If the older `mycrmsim-android-setup` plugin is installed, remove it first so the skills don't clash:

```text
/plugin uninstall mycrmsim-android-setup@mycrmsim-android-setup
```

## 4. Quick start

### Android SMS line

1. On the phone: turn on USB debugging (section 6) and plug it in, unlocked. Tap **Allow**.
2. In Claude Code: *"check the gateway phone"*. A read-only health check shows where the phone stands.
3. *"set up this Android as a myCRMSIM gateway"*. Claude reads the phone maker and Android version, then works through the 17 steps, asking before each change. The owner does Play Protect, RCS, the QR scan, the in-app switches and anything Claude can't verify.
4. Before the test, Claude checks the HighLevel connector reaches the sub-account the phone's SIM is assigned to. If not, the owner connects it: claude.ai, Settings, Connectors, HighLevel.
5. One test text to the owner's own number, and a reply back. Then the health check again, and USB debugging off.

To put a phone back to normal: *"undo the gateway setup"*.

### iMessage line

1. On the gateway Mac: install Claude Code and this plugin. Plug the Mac in.
2. In Claude Code: *"run the mac health check"*. Read-only. It shows the macOS version, the app, sleep settings, power and automatic login.
3. *"set up this Mac as an iMessage line"*. Claude works through the 15 steps, asking before each change. The owner does the iPhone, signs in to Messages, accepts the app's terms, pastes the token, answers the macOS permission prompts and types the Mac's password.
4. Claude assigns the Mac to the sub-account, puts iMessage first in Message Routing, and checks the HighLevel provider.
5. Before the test, the same connector check as Android. One test to the owner's iPhone, and a reply back. Then the health check again.

### WhatsApp line

1. Have the phone with WhatsApp in hand. Nothing gets installed on it.
2. In Claude Code: *"set up a WhatsApp number"*. Claude opens **Add Device** on the dashboard (or the app's page inside HighLevel) and gets the QR code on screen.
3. The owner scans it: WhatsApp, **Linked devices**, **Link a device**.
4. Claude names the number, assigns it to the sub-account, puts WhatsApp first in Message Routing and, for a new number, turns on the warm-up (**Inbound first** and 2, 3, 5, 8, 12, 18, 25 new contacts over 7 days).
5. Before the test, the same connector check. The owner messages the number first if **Inbound first** is on, then one test and a reply back.

If the number drops later: *"WhatsApp is disconnected"*. Claude reads the row and walks the troubleshooting guide.

## 5. Components

| Path | Type | Writes | Purpose |
| --- | --- | --- | --- |
| `skills/gateway-setup/SKILL.md` | skill | phone and dashboard, with owner approval per step | Android: the 17 guide steps, phone-maker steps (Phase 1b), the connector check, each step verified |
| `skills/gateway-health/SKILL.md` | skill | no | Android: connect over adb, run the health check, watch a batch |
| `skills/gateway-undo/SKILL.md` | skill | phone and dashboard, with owner approval per step | Android: free its SIM in the dashboard, restore the default SMS app, remove the gateway app |
| `skills/imessage-setup/SKILL.md` | skill | Mac and dashboard, with owner approval per step | iMessage: the 15 guide steps, the connector check, the Mac health check and what to do when the Mac shows Inactive |
| `skills/whatsapp-setup/SKILL.md` | skill | dashboard only, with owner approval per step | WhatsApp: link by QR (dashboard or inside HighLevel), assign, routing, warm-up, the connector check, the test, and fixing a disconnected number |
| `scripts/whatsapp_phone_check.sh` | script | no | Android phone behind a WhatsApp line, over adb: WhatsApp or WhatsApp Business installed, free storage, airplane mode, automatic time. Exit 1 on a failure |
| `scripts/health_check.sh` | script | no | Android checks. `PASS`/`WARN`/`FAIL`/`NOTE` per line. Exit 0 when nothing failed, 1 on a failure, 2 when adb is missing |
| `scripts/watch_gateway.sh [seconds]` | script | no | Android: polls every 60 seconds by default, prints one line only when the state changes |
| `scripts/recheck_status.py <ids file>` | script | no | Reads one HighLevel message id per line and prints each status. Exit 1 when any message is `failed` |
| `scripts/mac_health_check.sh` | script | no | iMessage checks, run on the gateway Mac. No sudo. Never prints the Apple ID. Exit 1 on a failure, 2 when not on a Mac |

## 6. Android

### Connecting the phone

1. Settings, About phone, tap **Build number** 7 times (Samsung: under Software information; Xiaomi: **MIUI version** or **OS version**).
2. Settings, Developer options (Xiaomi: Additional settings, Developer options), turn **USB debugging** on.
3. Plug the unlocked phone into the computer. Tap **Allow** on "Allow USB debugging?" and tick "Always allow from this computer".
4. `adb devices` returns `device`.

Known issue: `adb devices` returns `unauthorized` and the Allow prompt never appears. Turning USB debugging off and back on with the phone unlocked made the prompt appear.

### Health checks

| Check | Command | Pass condition |
| --- | --- | --- |
| Authorized | `adb get-state` | `device` |
| App installed | `adb shell pm list packages` | package listed |
| App running | `adb shell pidof com.mysmsgateway.v2` | a process id |
| Default SMS app | `adb shell cmd role get-role-holders android.app.role.SMS` | `com.mysmsgateway.v2` |
| Standby bucket | `adb shell am get-standby-bucket com.mysmsgateway.v2` | `5` (exempt from battery limits) |
| Battery whitelist | `adb shell dumpsys deviceidle whitelist` | package listed |
| Permissions | `adb shell dumpsys package com.mysmsgateway.v2` | SMS, phone state, call log, contacts and notifications show `granted=true` |
| Restricted settings | `adb shell appops get com.mysmsgateway.v2` | `ACCESS_RESTRICTED_SETTINGS: allow` |
| Airplane mode | `adb shell settings get global airplane_mode_on` | `0` |
| Power | `adb shell dumpsys battery` and `adb shell settings get global low_power` | charging, power saving off |

The default SMS app check carries the RCS risk. RCS runs only inside Google Messages and Samsung Messages. When the gateway holds the SMS role, neither app can take an inbound reply.

The script also prints a `NOTE` for makers whose own battery managers put apps to sleep (Samsung, Xiaomi, Oppo, Realme, OnePlus, Vivo, Huawei, Honor). Those switches can't be read over adb.

### Setup procedure

Step numbers match the myCRMSIM guide. After every step the skill runs the verification listed. When it does not pass, the skill asks the owner to do that step by hand.

| Guide step | Actor | Method | Verification |
| --- | --- | --- | --- |
| Prerequisite: HighLevel connected, sub-account added | Claude in Chrome, owner signs in | myCRMSIM dashboard | sub-account is listed |
| Phone maker and Android version | Claude, adb | `getprop ro.product.manufacturer`, `ro.build.version.release`; extra steps per maker | owner confirms each extra switch |
| 1. Play Protect off | Owner | Play Store, profile icon, Play Protect | `adb shell settings get global package_verifier_user_consent` |
| 2. RCS off | Owner | Messages app settings, as in the guide | SMS role check after step 15 |
| 3 and 4. Download and install | Claude, adb | APK from `https://get.mysmsgateway.app`, then `adb install -r` | package listed |
| 5. Home screen shortcut | skipped | optional in the guide | none |
| 6. Permissions and battery | Claude, adb | `adb shell pm grant` per permission, `adb shell dumpsys deviceidle whitelist +<package>` | `granted=true` lines, whitelist entry |
| 7. Restricted settings, app pausing | Claude, adb | `appops set <package> ACCESS_RESTRICTED_SETTINGS allow`, `AUTO_REVOKE_PERMISSIONS_IF_UNUSED ignore` | `adb shell appops get <package>` |
| 8. Log in on the phone | Owner | scans the QR code shown in step 9 | app shows logged in |
| 9. Add the device | Claude in Chrome | Devices, Android Devices, Add New Device, name it, Save | device row shows Active |
| 10 to 13. SIM assignment | Claude in Chrome | Subaccount SIM, Assign SIMs, Workspace SIM, optional per-user SIMs | Workspace SIM is this phone's SIM |
| 14. Message routing | Claude in Chrome | Message Routing, SMS in the order the owner wants, Save | saved order read back to the owner |
| 15. Default SMS app | Claude, adb | `adb shell cmd role add-role-holder android.app.role.SMS <package>` | role holder is the gateway |
| 16. In-app switches | Owner | Keep Alive in Background on, Sync Received on, SIM choice on dual SIM; Samsung battery (16b) | owner confirms, app still running |
| 17. Test | Owner approves, Claude verifies | connector check, Send From check, one text to the owner's own number | not `failed` after two minutes, arrived from this phone's number, reply shows in the CRM |

### Other phone makers

Only Samsung phones have been tried. Xiaomi, Oppo, Realme, OnePlus, Vivo and Huawei add their own install and battery switches (for example Xiaomi's **Install via USB** and **Autostart**, Oppo's **Disable permission monitoring**). The `gateway-setup` skill lists them per maker in Phase 1b. Those rows are UNTESTED.

## 7. iMessage

### Health checks

Run `scripts/mac_health_check.sh` on the gateway Mac. All checks are read-only and need no sudo.

| Check | How | Pass condition |
| --- | --- | --- |
| macOS version | `sw_vers -productVersion` | 12.4 or newer |
| App installed | bundle id in `/Applications` | found in Applications, not Downloads |
| App running | `pgrep` | running |
| Messages running | `pgrep -x Messages` | running (WARN if not) |
| Logged-in account | `/dev/console` owner | the account running the check |
| Sleep | `pmset -g` | `sleep`, `disksleep`, `standby`, `autopoweroff`, `powernap` all `0`; `displaysleep` 0 (WARN) |
| Low Power Mode | `pmset -g` | off |
| Restart after power failure | `pmset -g` `autorestart` | `1` (desktop Macs only) |
| Power | `pmset -g batt` | AC Power |
| Laptop lid | `ioreg` clamshell state | not closed |
| Automatic login | `com.apple.loginwindow autoLoginUser` | set |
| FileVault | `fdesetup status` | off (automatic login needs it off) |

Not readable from the shell: Messages signed in to the right Apple ID, Full Disk Access, Control Messages and Open at login. The script prints a `NOTE` asking the owner to check that every row in the app's **Setup** list is green. The skill never opens `~/Library/Messages/chat.db`.

### Setup procedure

| # | Step | Actor | Verification |
| --- | --- | --- | --- |
| 1 | iPhone: Messages in iCloud on | Owner | owner confirms |
| 2 | iPhone: Send as Text Message on, Text Message Forwarding to this Mac | Owner | owner confirms |
| 3 | Mac: sign in to Messages, Messages in iCloud, start new conversations from the phone number | Owner (Claude opens Messages) | owner confirms |
| 4 | Mac: one iMessage from Messages to another phone, and a reply | Owner | message and reply show on the Mac |
| 5 | Dashboard: Devices, iMessage Devices, Add Device, Use a Mac | Claude in Chrome | setup window shows the link and the token |
| 6 | Download the app, check what kind of file it is (`file`: dmg, zip or pkg), install it into Applications, open it | Claude, after naming the file and its size | health check: app in Applications |
| 7 | Accept the terms, paste the token, Sign In | Owner | dashboard shows **New device connected!** |
| 8 | The app's Setup list: Full Disk Access, Control Messages, Notifications, Open at login | Owner, Claude guiding | every row green |
| 9 | Stay awake: the app's **Turn sleep off**, or `sudo pmset -a sleep 0 disksleep 0 …` in the owner's terminal | Owner types the password | health check sleep rows PASS |
| 10 | Automatic login after a restart | Owner | health check: automatic login set |
| 11 | Dashboard row: Active-S, Last Ping green | Claude in Chrome | as listed |
| 12 | Subaccount SIM, iMessage column, Assign new iDevice | Claude in Chrome | **Waiting for Workspace** goes away in the app |
| 13 | Message Routing: iMessage in the top row, SMS lower if there is an Android line | Claude in Chrome | saved order read back to the owner |
| 14 | HighLevel Telephony Provider: **SMS, WhatsApp & iMessage** | Owner or Claude in Chrome | provider shown |
| 15 | Test | Owner approves, Claude verifies | connector check, Send From check; blue bubble from this line, reply shows in HighLevel |

Each Apple ID is one line. About 50 new contacts a day per Apple ID is the safe ceiling: iMessage is for conversations, not bulk sends.

## 8. WhatsApp

The number is a linked device, like WhatsApp Web. After the one QR scan the session runs on myCRMSIM's servers and the phone can be off, though a phone offline for a long time ends the session. Health lives on **Devices › WhatsApp Devices**:

| Column | Good | Otherwise |
| --- | --- | --- |
| **WA Status** | Active | Disconnected or QR Code Generated: **Use QR Code** and scan again. The number keeps its sub-account, name and warm-up |
| **Last State** | CONNECTED | TIMEOUT/PAIRING: phone offline. CONFLICT: WhatsApp Web open elsewhere. TOS_BLOCK: restricted by WhatsApp, stop sending |
| **Last Probe OK** | recent | old: **View Session**, then **Refresh** |
| **Warm-up** | Day n/7, Completed, or Not set up on an old number | Waiting for the first inbound message: nobody has messaged the number yet |

Messages sent while a number is disconnected fail at once and are not queued. The skill never uses **Force Logout** or **Delete** to reset a number: they remove its row and sub-account assignment.

## 9. Reference devices

| Device | OS | App | Result |
| --- | --- | --- | --- |
| Samsung Galaxy A14 | Android 15 | 10.9.19 | adb connection, `health_check.sh`, all checks passed; a 56-text run (section 11) |
| Samsung Galaxy A06 (SM-A065F) | Android 16 | 10.9.29 | set up end to end on 1 Dec 2026: install, permissions, battery whitelist, restricted settings, default SMS app, a test text out and a reply back through HighLevel. Every health check passed |
| MacBook Pro (MacBookPro17,1) | macOS 26.6 | 0.9.78 | `mac_health_check.sh` read every check correctly on 1 Dec 2026. The 15 setup steps have not yet been run end to end on a new Mac |
| WhatsApp line | any | cloud session | The `whatsapp-setup` skill has not yet been run end to end |

## 10. Safety constraints

1. Claude asks before every change to a phone, a Mac or a dashboard.
2. The owner does every login. Claude never types, reads out or stores a password, an Apple ID, a two-factor code, a login token, an API key or the contents of a QR code.
3. Claude never accepts terms for the owner and never types a sudo password.
4. No message is sent without the owner approving the exact words and the recipient. The test goes to the owner's own number.
5. Device serials, Apple IDs, phone numbers and contact names are never printed or written to a file. The Messages database is never opened.
6. WhatsApp QR codes and pairing links are never copied or repeated, and Claude never opens WhatsApp Web: a second session knocks the gateway's session off.
7. Claude in Chrome never deletes a device, removes a SIM, unassigns a Mac or a WhatsApp number, force-logs-out a WhatsApp number, regenerates a token, disconnects HighLevel or opens a billing page, unless the owner asks for exactly that.
8. Android: USB debugging is turned off when the work is finished.

## 11. Observed behaviour (Android)

Recorded on the Galaxy A14 during one run of 56 texts on 16 Nov 2026. Texts went through the HighLevel API to the gateway, the first 20 spaced 3 to 5 minutes apart and the rest a random 60 to 90 seconds apart. The phone stayed connected and the gateway app stayed running for the whole run.

| # | Observation | Handling |
| --- | --- | --- |
| 1 | One text failed and the carrier replied "You have been blocked from originating messages to [number]". Only that recipient was affected. Later texts still showed delivered. | Mark the contact do-not-text |
| 2 | One send failed with "All channels failed: SMS: No_service". Cause not determined, either a brief loss of signal or a dead number. | Check signal, retry once by hand |
| 3 | HighLevel reported `sent` about 8 seconds after sending. A `failed` status arrived later for the carrier-blocked text. | Re-read statuses after two minutes with `scripts/recheck_status.py` |
| 4 | Most texts stayed at `sent`. 4 of 56 showed `delivered` when the send log read them. | Treat `sent` as normal and `failed` as the signal |
| 5 | The myCRMSIM Custom Location API key only sends. The documented REST API answered 401 "Invalid or expired access token" because it expects an OAuth token. | Read statuses and replies from HighLevel |
| 6 | `package_verifier_user_consent` read `1` while the gateway app was installed and sending. This is believed to mean Play Protect scanning was on. Not confirmed. | Follow guide step 1 for installs and updates |
| 7 | On the Galaxy A06 a test went out from another sub-account's phone: the HighLevel connector was on a different sub-account. | The connector check before every test |

## 12. License

MIT. See `LICENSE`.
