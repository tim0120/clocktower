# <img src="Resources/AppIcon.png" alt="Gold clock tower" width="72" height="72" align="middle"> Clocktower

Clocktower chimes at regular intervals and shows the time in a macOS notification. Choose the sound, set the interval, and schedule quiet hours from the menu bar.

**[Download for Mac (DMG)](https://github.com/tim0120/clocktower/releases/download/v1.0.1/Clocktower-1.0.1-universal.dmg)** · [ZIP](https://github.com/tim0120/clocktower/releases/download/v1.0.1/Clocktower-1.0.1-universal.zip) · [Release notes and checksums](https://github.com/tim0120/clocktower/releases/latest)

macOS 13 Ventura or later · Apple Silicon and Intel · [MIT license](LICENSE)

<img src="Resources/MenuBar.png" alt="A clock face means chimes are on, a crescent means quiet hours, and pause bars mean chimes are off. All three are shown in light and dark menu bars." width="647">

**Option-click** the tower to turn chimes on or off. Click normally to open the menu. During quiet hours, hover to see when chimes will resume.

## Features

- Lives in the menu bar — no dock icon, no windows in the way
- Sends local notifications with configurable title, body, sound, and interval
- Enabling chimes during quiet hours keeps them silent until quiet hours end
- The tower changes between a clock, crescent, and pause bars. With Reduce Motion enabled, it switches instantly.
- Optional weekday work-window catch-up summaries when you return to your Mac
- Defaults to every 30 minutes with a system sound
- Body template supports `{{time}}` to include the current time
- Optional presentation suppression — skip notifications when the frontmost app is Zoom, Teams, Keynote, etc.
- Preferences window accessible from the menu bar

## Install

1. Open the **DMG** and drag **Clocktower** to **Applications**. If you chose the ZIP, unzip it first and move the app to Applications.
2. Open Clocktower from Applications. Look for the tower in your menu bar and allow notifications when prompted.
3. Click the tower and choose **Preferences**. Try **Send Test Bell** while chimes are enabled and outside quiet hours.

The download is **ad hoc signed** and **has not been notarized by Apple**. If macOS cannot verify the developer, see [Apple’s first-launch guidance](https://support.apple.com/en-us/102445). Proceed only if you trust the download.

To start Clocktower automatically, [add it to Login Items](https://support.apple.com/guide/mac-help/open-items-automatically-when-you-log-in-mh15189/mac).

The download runs as a standalone menu bar app. It omits the optional Control Center extension. If you’re switching from a source build, quit the old copy first and check your preferences and login items afterward. The two builds can use different settings.

## Build from source

Building requires Swift 6 or later. For a local installation that adds Clocktower to your login items, run the following commands.

```sh
git clone https://github.com/tim0120/clocktower.git
cd clocktower
zsh install.sh
```

To build the standalone universal DMG, ZIP and `SHA256SUMS.txt` in `dist/` without installing anything, run `zsh scripts/package-release.sh` from the repository root.

## Uninstall

Quit Clocktower, remove it from Login Items if listed, and move Clocktower.app to the Trash. This keeps your settings.

## Configuration

Use **Preferences → Open JSON** to see the active configuration file. After editing it, choose **Reload Config**.

The standalone app stores `config.json`, `clocktower.log` and its single-instance lock in its sandbox.

```text
~/Library/Containers/com.tim0120.clocktower/Data/Library/Application Support/Clocktower/
```

The source installer can share settings with the Control Center extension through an app group. Use **Preferences → Open Logs** to find the active runtime log for either build.

Default config:

```json
{
  "awayCatchUpEnabled": false,
  "awayCatchUpEndMinutes": 1140,
  "awayCatchUpStartMinutes": 540,
  "awayCatchUpWeekdays": [
    2,
    3,
    4,
    5,
    6
  ],
  "bodyTemplate": "It's {{time}}.",
  "isEnabled": true,
  "intervalMinutes": 30,
  "quietHoursEnabled": false,
  "quietHoursEndMinutes": 540,
  "quietHoursStartMinutes": 1080,
  "soundName": "Tink",
  "suppressWhenPresenting": false,
  "title": "Clocktower"
}
```

| Field | Description |
|-------|-------------|
| `isEnabled` | Master switch for all reminders |
| `intervalMinutes` | Minutes between reminders (minimum 1) |
| `title` | Notification title |
| `bodyTemplate` | Notification body. `{{time}}` is replaced with the current time |
| `soundName` | macOS system sound name, or `null` for default |
| `suppressWhenPresenting` | Skip notifications when a presentation app is the frontmost window |
| `quietHoursEnabled` | Turns the quiet-hours schedule on or off |
| `quietHoursStartMinutes` | Minutes after midnight when Clocktower should turn off |
| `quietHoursEndMinutes` | Minutes after midnight when Clocktower should turn back on |
| `awayCatchUpEnabled` | When enabled, summarize missed reminders after you return during the selected work window |
| `awayCatchUpStartMinutes` | Minutes after midnight when away catch-up becomes active |
| `awayCatchUpEndMinutes` | Minutes after midnight when away catch-up stops |
| `awayCatchUpWeekdays` | Calendar weekdays where away catch-up is active (`1 = Sunday`, `7 = Saturday`) |

## Menu bar commands

| Command | Shortcut |
|---------|----------|
| Enable or disable Clocktower | Option-click the tower |
| Preferences | ⌘, with the menu open |
| Quit | ⌘Q with the menu open |

Open **Preferences** for **Send Test Bell**, **Open JSON**, **Open Logs**, **Clear Notifications**, and **Reload Config**.

## Troubleshooting

- If reminders stop entirely, check that Clocktower is enabled in the menu bar and that your current time is outside quiet hours. Check your Focus settings if notifications are silenced.
- If notifications do not appear, confirm Clocktower is allowed in **System Settings > Notifications**.
- If behavior looks wrong after reinstalling, choose **Preferences → Open Logs** and inspect `clocktower.log`.

## License

[MIT](LICENSE) · [Report an issue](https://github.com/tim0120/clocktower/issues)
