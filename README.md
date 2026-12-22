# <img src="Resources/AppIcon.png" alt="Gold clock tower" width="72" height="72" align="middle"> Clocktower

Clocktower chimes at regular intervals and shows the time in a macOS notification. Choose the sound, set the interval, and schedule quiet hours from the menu bar.

[Install](#install) · [Configure](#configuration) · [Report an issue](https://github.com/tim0120/clocktower/issues) · [MIT license](LICENSE)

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
- Starts automatically at login

## Requirements

- macOS 13.0+
- Swift 6.0+ (included with Xcode 16+)

## Install

```bash
git clone https://github.com/tim0120/clocktower.git
cd clocktower
zsh install.sh
```

The install script builds the app and its icon, installs `~/Applications/Clocktower.app`, and adds Clocktower to your login items.

When macOS prompts for notification permissions, allow them for Clocktower.

After install:

1. Open Clocktower from your menu bar.
2. Open **Preferences** and set your interval, sound, and optional quiet hours.
3. Use **Send Test Bell** to confirm notifications look right.

## Uninstall

```bash
launchctl bootout "gui/$(id -u)" ~/Library/LaunchAgents/com.clocktower.app.plist
rm ~/Library/LaunchAgents/com.clocktower.app.plist
rm -rf ~/Applications/Clocktower.app
rm -rf ~/Library/Application\ Support/Clocktower
```

## Configuration

Configuration is stored at:

```
~/Library/Application Support/Clocktower/config.json
```

You can edit it directly or use the **Preferences** window from the menu bar icon.

Clocktower stores only local app state:

- `config.json` for settings
- `clocktower.log` for runtime logs
- `install.log` for installer runs
- `clocktower.lock` for single-instance protection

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

## Notes

- Focus mode exceptions are controlled in **System Settings > Focus** for Clocktower
- New builds now use a shared lock file in `~/Library/Application Support/Clocktower/clocktower.lock` so only one Clocktower process can run even if multiple app variants exist
- Runtime logs are written to `~/Library/Application Support/Clocktower/clocktower.log`
- Installer logs are appended to `~/Library/Application Support/Clocktower/install.log`

## Troubleshooting

- If reminders stop entirely, check that Clocktower is enabled in the menu bar and that your current time is outside quiet hours.
- If notifications do not appear, confirm Clocktower is allowed in **System Settings > Notifications**.
- If behavior looks wrong after reinstalling, choose **Preferences → Open Logs** and inspect `clocktower.log`.

## License

MIT
