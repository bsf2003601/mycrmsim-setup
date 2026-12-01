---
name: imessage-setup
description: Set up a Mac as a myCRMSIM iMessage line from start to finish, and health-check it. Claude checks and fixes the Mac from its own shell, drives the myCRMSIM dashboard with Claude in Chrome, and walks the owner through the iPhone and the macOS permission prompts. Use when asked to "set up iMessage", "connect a Mac for iMessage", "add an iMessage line", "is the iMessage Mac ok", or "why is my Mac inactive".
---

# myCRMSIM iMessage line setup (Mac)

Source guides, read them first. If a guide and this file disagree, the guide wins, and tell the owner what changed:

- Set up an iMessage line: https://docs.mycrmsim.com/guides/imessage-setup (with its steps: requirements, install, keep awake, assign, HighLevel)
- Mac offline or iMessages stuck: https://docs.mycrmsim.com/guides/mac-offline

## What is proven and what is not

- **Proven:** `scripts/mac_health_check.sh` on a MacBook Pro, macOS 26.6, gateway app 0.9.78 (1 Dec 2026). It reads every check correctly.
- **Not yet run end to end:** every step below. Treat each as a first attempt: run it, verify with the check next to it, and fall back to the owner doing it by hand.

Say this to the owner before starting.

## Where Claude Code must run

This skill works **on the gateway Mac itself**: Claude Code runs in a terminal on that Mac. A Mac in another room or a cloud Mac: install Claude Code there, or reach it with `ssh` from Claude Code (the owner sets up the ssh login; Claude never types its password). The iPhone is always done by hand: Claude cannot drive an iPhone.

## Rules

1. **Ask before every write.** Each step that changes the Mac or a dashboard gets a one-line "about to do X, ok?" and waits for a yes. The owner can give one yes for the whole run.
2. **The owner types every password and token.** Never type, read aloud, copy, store or log the Mac's password, the Apple ID or its password, a two-factor code, or the iMessage Auth Token. The owner clicks **Copy** on the token and pastes it into the app themselves. If the token is visible in a screenshot, do not repeat it.
3. **Never send a message without the owner approving the exact words and the recipient.** The test goes to the owner's own iPhone.
4. **Never print Apple IDs, phone numbers or contact names.** Never open or query `~/Library/Messages/chat.db`: it holds the owner's private messages.
5. **Verify after each step.** A command returning no error is not proof.
6. **One Apple ID is one line.** Warn the owner: about 50 new contacts a day per Apple ID is the safe ceiling. iMessage is for conversations, not bulk sends. Bulk goes to Android SMS lines.
7. A Mac that stays plugged in only. Do not turn sleep off on a laptop the owner carries around: ask first.
8. When done, run `${CLAUDE_PLUGIN_ROOT}/scripts/mac_health_check.sh` and show the PASS, WARN and FAIL lines.

## Phase 0: before the Mac

With Claude in Chrome, on the myCRMSIM dashboard:

1. The sub-account is on **Subaccount SIM**. If not, the owner connects HighLevel first (they click through HighLevel's sign-in).
2. The plan has a free iMessage line: **Devices › iMessage Devices › Add Device** must not say **Quantity Limit Reached**. If it does, stop: the owner adds a line to the plan. Never open billing pages.

On the Mac, run `${CLAUDE_PLUGIN_ROOT}/scripts/mac_health_check.sh` once to see the starting point. Read the macOS line: 12.4 or newer is needed.

## Phase 1: the steps

| # | Step | Who | How | Verify |
|---|---|---|---|---|
| 1 | iPhone: Messages in iCloud | Owner, by hand | Settings, their name, iCloud, Messages, **Messages in iCloud** on. | owner confirms |
| 2 | iPhone: SMS fallback | Owner, by hand | Settings, Apps, Messages: **Send as Text Message** on. **Text Message Forwarding**: turn this Mac on. Optional if the owner will never text Android contacts from this line. | owner confirms; later the Mac can send to an Android number |
| 3 | Mac: sign in to Messages | Owner | Claude opens it: `open -a Messages`. The owner signs in with the line's Apple ID. Messages, Settings, iMessage: **Enable Messages in iCloud** ticked, **Start new conversations from** the phone number, email addresses unticked. | owner confirms; the app's **Signed in to Messages** row turns green later |
| 4 | Mac: test Messages alone | Owner | Send one iMessage from the Mac's Messages to the owner's other phone and reply. Do this before installing: if Messages itself can't send, the gateway can't either. | message and reply show on the Mac |
| 5 | Get the token | Claude in Chrome | Dashboard: **Devices › iMessage Devices › Add Device**. If asked **How do you want to send iMessage?**, click **Use a Mac**. Keep the **iMessage Gateway Setup** window open. Do not copy or read out the token. | the window shows the download link and the token |
| 6 | Download and install the app | Claude, with a yes | See **Step 6 in detail** below. | health check: `gateway app installed in Applications` |
| 7 | Terms and sign-in | Owner | The owner reads the **Terms of Use**, ticks the box and clicks **Continue** (Claude does not accept terms for them). On **Welcome Back**, the owner clicks **Copy** on the dashboard and pastes the token into **TOKEN**, then **Sign In**. | the dashboard shows **New device connected!** and the Mac appears on **iMessage Devices** |
| 8 | Setup list | Owner, Claude guiding | In the app's **Set up this Mac**: tick **Voice notes** or **Calling** only if wanted, then **Continue**. For each row the owner clicks the row's button and answers the macOS prompt: **Signed in to Messages**, **Full Disk Access** (System Settings, Privacy & Security, Full Disk Access, the app on; quit and reopen when asked), **Control Messages** (click **OK**), **Notifications**, **Open at login**. **Auto-fix** runs every one-click fix. | every Setup row green; no red *required steps are missing* banner |
| 9 | Stay awake | Claude, with a yes, owner types the password | Preferred: the app's **Setup › Stay awake 24/7 › Turn sleep off**. Or in the owner's own terminal: `sudo pmset -a sleep 0 disksleep 0 displaysleep 0 standby 0 autopoweroff 0 powernap 0 hibernatemode 0`. Claude never types the sudo password. On a desktop Mac also: System Settings, Energy, **Start up automatically after a power failure** and **Wake for network access** on. | `pmset -g` shows `sleep 0` and `disksleep 0`; health check sleep rows PASS |
| 10 | Come back after a restart | Owner, by hand | System Settings, Users & Groups, **Automatically log in as** this user. Greyed out: FileVault must go off first (Privacy & Security), which is the owner's call: say that it leaves the disk unencrypted. | health check: `automatic login after a restart is set` |
| 11 | Check the dashboard row | Claude in Chrome | **iMessage Devices**: **Status Active-S**, **Last Ping** green, **iMessage ID** shows an Apple ID (do not read it out; **Not detected** on older apps is fine). **Subaccount** is empty until Step 12. | as listed |
| 12 | Assign to the sub-account | Claude in Chrome, with a yes | **Subaccount SIM**, the sub-account's **iMessage** column, **+** next to **Connected iMessage**, **Assign new iDevice**, **User** (ask the owner: a HighLevel user, or **No User**) and **Device** (this Mac, by the name shown in Step 11), **Assign**. The first Mac becomes the **Default**. Write down the sub-account name: Step 15 must use it. | *"iMessage device assigned successfully"*; in the app **Waiting for Workspace** goes away |
| 13 | Message routing | Claude in Chrome, with a yes | The sub-account's **Message Routing**: **iMessage** in the top row; **SMS** in a lower row if there is an Android line. Read the order back to the owner, then **Save**. | the saved order matches |
| 14 | HighLevel provider | Owner, or Claude in Chrome with a yes | In the HighLevel sub-account: Settings, Phone System, Additional Settings, **Telephony Provider**: **SMS, WhatsApp & iMessage** (recommended). The plain **iMessage** provider skips routing: only for a sub-account with a Mac and nothing else. | the tab shows the chosen provider |
| 15 | Test | Owner + Claude | Run the **HighLevel connector check** below first. Then the owner approves one test to their own iPhone, sent as **SMS** from **that** sub-account (routing picks iMessage). The owner replies. | arrives as a blue bubble from this line's number; the reply shows in the HighLevel conversation |

For any by-hand step, give the owner the taps in one short numbered list and wait.

### Step 6 in detail: download and install

The download link (**this link** in the Add Device window, or `https://getimessage.mysmsgateway.app` for the standard build) does not say what kind of file it serves. It can be a disk image, a zip or an installer package. **Never assume `.dmg`:** `hdiutil attach` on a zip fails with `attach failed - image not recognized`.

1. Tell the owner the link and that the file is about 50 MB, and get a yes. Make a new empty folder and download into it without an extension:

   ```bash
   mkdir -p ~/mycrmsim-download && cd ~/mycrmsim-download
   curl -fL -o gateway-download "<link>"
   ```

2. Find out what it is: `file gateway-download`.

3. Install by type:

   | `file` says | Install |
   |---|---|
   | `zlib compressed data`, `bzip2 compressed data`, `lzfse`, `Apple Disk Image` or plain `data` (a `.dmg`) | `hdiutil attach gateway-download -nobrowse -readonly`, read the mount point it prints, `ditto "<mount>/<name>.app" "/Applications/<name>.app"`, then `hdiutil detach "<mount>"` |
   | `Zip archive data` | `ditto -x -k gateway-download ./unzipped`, then `ditto "unzipped/<name>.app" "/Applications/<name>.app"` |
   | `xar archive` (a `.pkg`) | `open gateway-download` after renaming it to `gateway.pkg`. The macOS installer opens: the owner clicks through it and types the Mac's password. Never run `sudo installer` for them |
   | `HTML document` or a few KB | The link served a web page, not the app. Ask the owner to open **this link** in Safari on this Mac and download it there |

   `<name>` is whatever `.app` is inside: list it with `ls`, do not guess. If an older copy is already in Applications, quit the app first (ask), then replace it.

4. Remove the quarantine flag only if macOS refuses to open it and the owner agrees: `xattr -dr com.apple.quarantine "/Applications/<name>.app"`. Normally the owner just clicks **Open** on macOS's "downloaded from the internet" prompt.

5. Open it from Applications: `open "/Applications/<name>.app"`. Then run the health check: the app must be in Applications, not Downloads, or updates and permissions do not stick.

6. Delete `~/mycrmsim-download` once the app opens (ask first).

### ⚠️ HighLevel connector check — do this before Step 15

> **IMPORTANT.** The HighLevel (LeadConnector) connector Claude uses must be connected to **the same sub-account this Mac is assigned to in Step 12**. A message goes out from the Mac assigned to the sub-account it is sent from. Sent through another sub-account, the test leaves from another line and proves nothing about this Mac.
>
> 1. List the sub-accounts the connector reaches (`list_locations`). Say them to the owner.
> 2. If the Step 12 sub-account is there, use its location id for every call in Step 15.
> 3. If it isn't, stop and tell the owner: **"Connect the HighLevel connector to <sub-account> before the test: claude.ai, Settings, Connectors, HighLevel, then pick <sub-account> on HighLevel's sign-in screen."** The owner does this; Claude never signs in.
> 4. Look up the test contact and read its **Send From** field. It must be Automatic, or name this Mac's line. If it names another line, ask the owner to clear it.
> 5. On a sub-account with several Macs, a message goes out from the Mac of the user who sends it (or the contact's assigned user in a workflow), else the Default. Say which Mac should send before the test.

## Phase 2: close out

1. Run `${CLAUDE_PLUGIN_ROOT}/scripts/mac_health_check.sh`. Show the lines.
2. Dashboard row: Active-S, Last Ping green. Open **Show stats** (Device Vitals): **FDA Status** not denied, **ChatDB Status** not unavailable, **WebSocket** true, **Power Status** not on battery, **Mac User** equals **Active Mac User**.
3. Remind the owner of the Apple ID limit (Rule 6), and that **Queue Controls** has **Daily Unique Contact Limit**, **Max per hour** and **New-contact warm-up** for a new line.
4. Report which steps worked as written and which needed the owner's hand, with the macOS version and app version, so the next run knows.

## Health check later

Run `${CLAUDE_PLUGIN_ROOT}/scripts/mac_health_check.sh` on the Mac any time: before a batch, or when the dashboard shows **Inactive**. It reads only, needs no sudo, and never prints the Apple ID. Then match the dashboard against the **Mac offline or iMessages stuck** guide:

| Dashboard shows | First thing to check |
|---|---|
| **Inactive** while the Mac is on | Sending paused in **Queue Controls**? Health check sleep rows? App running? |
| **Active-H** for a long time | The Mac's network, firewall or VPN blocks the live connection. Messages still send, once a minute. |
| Inactive every morning | Sleep rows and automatic login in the health check; **Open at login** in the app's Setup. |
| Almost everything going **via SMS** or failing at once | The Apple ID may be limited by Apple. Tell the owner to pause sending in **Queue Controls** first, then check the Apple ID. Never sign in to Apple for them. |
| App shows **Welcome Back** | Logged out. The owner clicks **Regenerate Token** (shows only while Inactive) and pastes it into the app. |

Fixes on the Mac that only need a click go through the app's **Setup**, **Auto-fix**, or the dashboard's **Restart app**: always with the owner's yes.

## Using Claude in Chrome on the dashboard

- Screenshot before and after each change, and tell the owner what changed in one line.
- Use the menu names from the guide. If a menu is missing or renamed, stop and ask.
- Never click anything that deletes a device, unassigns a Mac, or regenerates a token, unless the owner asked for exactly that.
- Do not open billing pages.
