---
name: whatsapp-setup
description: Set up a WhatsApp number as a myCRMSIM WhatsApp line from start to finish, warm it up, and check or fix it when it disconnects. Claude drives the myCRMSIM dashboard (and the app's page inside HighLevel) with Claude in Chrome; the owner scans one QR code with the phone. Use when asked to "set up WhatsApp", "connect a WhatsApp number", "add a WhatsApp line", "warm up the WhatsApp number", or "WhatsApp is disconnected".
---

# myCRMSIM WhatsApp line setup

Source guides, read them first. If a guide and this file disagree, the guide wins, and tell the owner what changed:

- Set up a WhatsApp number: https://docs.mycrmsim.com/guides/whatsapp-setup
- Warm up a WhatsApp number: https://docs.mycrmsim.com/guides/whatsapp-warm-up
- WhatsApp number disconnected or messages failing: https://docs.mycrmsim.com/guides/whatsapp-troubleshooting

## How a WhatsApp line differs from SMS and iMessage

Nothing is installed on the phone. The number is a **linked device**, like WhatsApp Web: the owner scans a QR code once, and the WhatsApp session then runs on myCRMSIM's servers. After linking, the phone can be off. So:

- Almost all the work is on the **dashboard**, with Claude in Chrome.
- The phone part is one QR scan, always by the owner. Claude cannot scan it.
- `adb` is optional: on an Android phone, `scripts/whatsapp_phone_check.sh` reads whether WhatsApp is installed and the phone's storage, which is a common cause of dropped sessions. iPhones: by hand only.

## What is proven and what is not

- **Not yet run end to end:** every step below. Treat each as a first attempt, verify with the check next to it, and fall back to the owner doing it by hand.

Say this to the owner before starting.

## Rules

1. **Ask before every write.** Each dashboard change gets a one-line "about to do X, ok?" and waits for a yes. The owner can give one yes for the whole run.
2. **The owner logs in and scans.** Never type a password, never read out or copy a QR code or a pairing link, never open WhatsApp Web anywhere: a second WhatsApp Web session throws the gateway's session off (**CONFLICT**).
3. **Never send a message without the owner approving the exact words and the recipient.** The test goes to the owner's own other phone.
4. **Never print phone numbers or contact names** beyond what the owner already said.
5. **Verify after each step.** A click that shows no error is not proof.
6. **Warm-up first on a new number.** WhatsApp bans fresh numbers that message many new contacts straight away. Recommend the warm-up for any number that is new, re-registered, long unused or back from a restriction. Never suggest bulk sends to cold lists.
7. **Never click Force Logout or Delete to "reset" a number.** They remove the row and its sub-account assignment. Only on the owner's explicit request for that number.
8. Do not open billing pages.

## Phase 0: before linking

With Claude in Chrome, on the myCRMSIM dashboard:

1. The sub-account is on **Subaccount SIM**. If not, the owner connects HighLevel first (they click through HighLevel's sign-in).
2. **Devices › WhatsApp Devices › Add Device** must not say **Quantity Limit Reached** (every line in use) or **No Quantity Assigned** (a sub-account admin with no lines given). If it does, stop and tell the owner.
3. Ask the owner: personal WhatsApp or WhatsApp Business (both work), Android or iPhone, and how long the number has been on WhatsApp. A new number gets the warm-up in Step 7.
4. Android, optional: plug the phone in with USB debugging on (see the `gateway-health` skill, "Connect") and run `${CLAUDE_PLUGIN_ROOT}/scripts/whatsapp_phone_check.sh`.

## Phase 1: the steps

Two ways to link. Pick with the owner:

- **From the dashboard** (Steps 1 to 6): any account owner. Linking and assigning are separate steps.
- **From inside HighLevel** (Step 1H): a sub-account admin, on the app's page in the HighLevel sidebar. The number is assigned to that sub-account the moment it links: skip Steps 4 and 5.

| # | Step | Who | How | Verify |
|---|---|---|---|---|
| 1 | Get the QR code | Claude in Chrome | **Devices › WhatsApp Devices › Add Device**. **Login Method**: **Immediate Connect** when the phone is with the owner (the pairing page opens in a new tab), or **Send Link to Email** when the phone is elsewhere (ask the owner for the address, or leave it empty to send to themselves). **Continue with WhatsApp**. | the pairing page shows a QR code (it can take up to two minutes) |
| 1H | Or link from HighLevel | Claude in Chrome, owner is a sub-account admin | HighLevel sub-account, the app's page in the left sidebar, **Devices** tab, **WhatsApp**, **Connect WhatsApp** (or **Connect another number**). The QR code appears after *"Asking the gateway for a code…"*. Expired: **New code**. | the QR code is on screen |
| 2 | Scan | Owner, by hand | On the phone, WhatsApp: **Android** ⋮, **Linked devices**; **iPhone** Settings, **Linked devices**. **Link a device**, unlock, point the camera at the code. Codes last about two minutes: if it reads **QR Expired — Refresh**, click it for a new one. | dashboard shows *"New device connected!"*; pairing page says **Already Connected** (HighLevel: green **Connected**) |
| 3 | Check and name | Claude in Chrome, with a yes | On **WhatsApp Devices**: **WA Status Active**, **Last State CONNECTED**. Click the number or **Edit** and give it the name the owner chooses (for example *Front Desk WhatsApp*). A red **Assign** tag means it isn't on a sub-account yet. | name shows; Active and CONNECTED |
| 4 | Assign to the sub-account | Claude in Chrome, with a yes | **Subaccount SIM**, the sub-account's **WhatsApp** column, **+** next to **Connected WhatsApp**, **Assign new WhatsApp Device**, **User** (ask the owner: a HighLevel user, or **No User**) and **Device** (this number), **Assign**. Write down the sub-account name: Step 9 must use it. | *"WhatsApp device assigned successfully"*; the **Assign** tag is gone |
| 5 | Default number | Claude in Chrome | On a sub-account with several numbers, check which row is **Default** and read it to the owner. The default answers for every user without their own number, so it must be a working number. | owner confirms |
| 6 | Message routing | Claude in Chrome, with a yes | The sub-account's **Message Routing**: **WhatsApp** in the top row, **SMS** or **iMessage** in a lower row if the sub-account has one, so contacts without WhatsApp still get the message. Read the order back, then **Save**. | the saved order matches |
| 7 | Warm-up | Claude in Chrome, with a yes | On the number's row, **Number warm-up** (the sliders icon). For a new number: **Inbound first** on (nothing sends until someone messages the number), **New-contact warm-up** on with the default **2, 3, 5, 8, 12, 18, 25** over 7 days, **Start date (UTC)** today, **Daily limit outside the schedule** as the owner wants (0 means unlimited). **Save**. An old, active number can skip this: ask. | *"Warm-up saved"*; the **Warm-up** column shows **Day 1/7** or **Waiting for the first inbound message** |
| 8 | HighLevel provider | Owner, or Claude in Chrome with a yes | In the HighLevel sub-account: Settings, Phone System, Additional Settings, **Telephony Provider**: **SMS, WhatsApp & iMessage**. | the tab shows the provider |
| 9 | Test | Owner + Claude | Run the **HighLevel connector check** below first. With **Inbound first** on, the owner first messages the WhatsApp number from another phone, or nothing goes out. Then one test to that other phone, sent as **SMS** from **that** sub-account (routing picks WhatsApp). The owner replies. | arrives in WhatsApp from this number; the reply shows in the HighLevel conversation |
| 10 | Groups (optional) | Claude in Chrome, with a yes | Only if the owner wants WhatsApp groups in the inbox: HighLevel, the app's page, **Devices › WhatsApp**, **Groups**, **Refresh**, then **CRM sync** on per group the owner names. | *"Synced N groups"*; chosen groups switched on |

For any by-hand step, give the owner the taps in one short numbered list and wait.

### ⚠️ HighLevel connector check — do this before Step 9

> **IMPORTANT.** The HighLevel (LeadConnector) connector Claude uses must be connected to **the same sub-account this number is assigned to in Step 4** (or linked from in Step 1H). A message goes out from the number assigned to the sub-account it is sent from. Sent through another sub-account, the test leaves from another line and proves nothing about this number.
>
> 1. List the sub-accounts the connector reaches (`list_locations`). Say them to the owner.
> 2. If the Step 4 sub-account is there, use its location id for every call in Step 9.
> 3. If it isn't, stop and tell the owner: **"Connect the HighLevel connector to <sub-account> before the test: claude.ai, Settings, Connectors, HighLevel, then pick <sub-account> on HighLevel's sign-in screen."** The owner does this; Claude never signs in.
> 4. Look up the test contact. Its number must have a country code (+1…, +44…), or WhatsApp fails with *invalid phone number*. Read its **Send From** field: Automatic, or this number. A contact's Send From beats everything else.
> 5. On a sub-account with several numbers, a message goes out from the number of the user who sends it (or the contact's assigned user in a workflow), else the **Default**. Say which number should send before the test.

## Phase 2: close out

1. **WhatsApp Devices** row: **WA Status Active**, **Last State CONNECTED**, a recent **Last Probe OK**, a name, a sub-account, and the warm-up state.
2. Remind the owner: keep WhatsApp installed and the number active on the phone; the phone can be off, but a phone offline for a long time ends the session. Don't open WhatsApp Web elsewhere with this number.
3. Pace: about one text a minute per number, 3 to 5 minutes between media messages. The gateway does not pace for them. No links in a first message.
4. Report which steps worked as written and which needed the owner's hand.

## When the number disconnects or messages fail

Read the row on **Devices › WhatsApp Devices** and follow the troubleshooting guide in this order. Each action that changes something needs the owner's yes.

| Row shows | Do |
|---|---|
| **WA Status Active**, **Last State CONNECTED**, but messages fail | Another number on the sub-account (the default, or the sender's own) may be down: check every number assigned to it. |
| **Last State OPENING / PAIRING / TIMEOUT** | The phone isn't answering. Ask the owner to check the phone is on and online. The gateway retries by itself. |
| **Last State CONFLICT** | WhatsApp Web is open somewhere else with this number. Ask the owner to close it. |
| **Last State TOS_BLOCK / SMB_TOS_BLOCK** | WhatsApp has restricted the number. Tell the owner to stop sending at once and take WhatsApp out of Message Routing. Appeals happen only in the WhatsApp app, by the owner. |
| Messages stall, status still Active | **View Session** (screen icon): a popup on screen? **Close popup**. Still stuck: **Refresh** (restart the session, up to two minutes). |
| **WA Status Disconnected**, or the session shows a QR code | **Use QR Code** on the row, the owner scans again (Step 2). The number keeps its sub-account, name and warm-up. Never Force Logout or Delete to reset it. |
| Messages to new contacts wait or fail | The warm-up may be holding them: read the **Warm-up** column. **Waiting for the first inbound message** means nobody has messaged the number yet. |

On Android, also run `${CLAUDE_PLUGIN_ROOT}/scripts/whatsapp_phone_check.sh`: a nearly full phone is a common reason for dropped sessions. The fix is the owner's: WhatsApp, Settings, Storage and data, Manage storage; and **Media auto-download** off.

Failure reasons and what they mean:

| Reason | Meaning |
|---|---|
| *no whatsapp connection found for location* | No number assigned to the sub-account (Step 4). |
| *whatsapp client not ready* | The number that should send is disconnected, restarting or waiting for a scan. |
| *invalid phone number* | The contact's number has no country code, or starts with 0. |
| *WhatsApp number does not exist* | The contact isn't on WhatsApp. Send by SMS. |

Messages sent while a number is disconnected fail at once. They are not queued: send them again once it's back.

## Using Claude in Chrome on the dashboard

- Screenshot before and after each change, and tell the owner what changed in one line.
- Use the menu names from the guide. If a menu is missing or renamed, stop and ask.
- Never click Force Logout, Delete, Detach or Auto Refresh unless the owner asked for exactly that.
- The QR code and pairing link are for the owner's phone only: do not copy, describe or repeat them.
