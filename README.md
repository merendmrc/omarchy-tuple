# omarchy-tuple

[Tuple](https://tuple.app) in the [Omarchy](https://omarchy.org) bar: see who is online, answer and start calls, and join rooms without opening the Tuple window.

<img src="docs/people.png" width="360" alt="The card with the people who are online, the rooms and the people who are offline">

This is an unofficial plugin, not made or endorsed by Tuple.

## Features

It follows your theme, and speaks English and Turkish with Omarchy.

### People and rooms

- Call someone who is online, or join someone who is already in a call
- Join personal and team rooms; joining your own room also copies its link
- Missed calls, with call back
- A switch to go offline, so contacts can't see or call you

### Someone calls

Rings, pulses in the bar and opens the card. Accept or decline there, also when a second person calls during a call.

<img src="docs/incoming.png" width="360" alt="An incoming call with Decline and Accept">

### In a call

Mute, share your screen, or leave.

<img src="docs/call.png" width="360" alt="A call with Unmute, Share screen and Leave">

### Profile

Click your picture to copy your room link or an invite link for a guest or your team, to edit your profile on the web, or to sign out.

<img src="docs/profile.png" width="360" alt="The profile page with links to copy, and signing out">

### Settings

Click the gear for the ringtone, do not disturb, joining calls muted, screen sharing, and hiding people who are offline.

<img src="docs/settings.png" width="360" alt="The settings page">

### Installing and updating Tuple

Without Tuple, the card offers to install it. When a newer version is out, it offers to update.

<img src="docs/install.png" width="360" alt="The card offering to install Tuple">

### Signing in

"Sign in" opens Tuple's page in the browser. Copy the code it shows, and paste it with the button on the card.

<img src="docs/sign-in.png" width="360" alt="The card waiting for the code from the browser">

## Requirements

- Omarchy 4 with its Quickshell-based shell (developed on 4.6.3)
- The Tuple Linux app, with `tuple` on the `PATH` (developed on v2026_12_21.0); the card can install it
- For the ringtone: `pw-play` (PipeWire) and the freedesktop sound theme (`sound-theme-freedesktop`)

It uses Omarchy's own QML components (`qs.Ui`, `qs.Commons`), so it does not run on Ubuntu, on GNOME or KDE, in Waybar, or in a plain Quickshell setup.

## Install

```bash
omarchy plugin add https://github.com/merendmrc/omarchy-tuple.git --enable
```

Update it with `omarchy plugin update merendmrc.tuple`, and remove it with `omarchy plugin remove merendmrc.tuple`.

## How it works

The plugin follows `tuple state follow` and runs `tuple` commands; it has no server and collects nothing. It makes two kinds of network requests of its own: for people's photos, from the addresses Tuple provides, and to Tuple's release server for the newest version. The second is made when you open the card, at most every six hours, and can be switched off in the settings.

Tuple starts with the bar. If you stop it yourself with `tuple stop`, the plugin leaves it stopped and picks it up again when it is back, or when you press "Start Tuple" on the card. To keep it off across restarts of the shell, use the switch on the card.

Tuple has no "appear offline" setting, so the switch stops the Tuple daemon. Running any `tuple` command, or opening the app, starts it again. The choice is remembered in `~/.local/state/omarchy-tuple/offline`.

Tuple has no decline command either, so declining runs `tuple call leave` for the call that is ringing.

Installing and updating run `bin/install-tuple` in a terminal. It asks before it downloads, takes the build from Tuple's release server, checks it against the SHA-256 published there, and puts it where `tuple` already is, or in `~/.local/bin`. It does not update during a call.

A card under the bar can't be typed into, so signing in reads the code from the clipboard, and only when you press the button.

The plugin's own settings are in `~/.local/state/omarchy-tuple/settings.json`. "Join calls muted" and those under "Screen sharing" are Tuple's, changed with `tuple set`. Tuple lists that as deprecated, so a setting it drops disappears from the card.

Sharing uses `tuple share` and `tuple unshare`, which Tuple lists as deprecated without a replacement yet.

## Development

| File | What it does |
| --- | --- |
| `BarWidget.qml` | The bar button, and what must happen on every monitor |
| `TupleClient.qml` | Follows the daemon's state and runs commands |
| `CallCard.qml` | The card and its main page |
| `ProfilePage.qml`, `SettingsPage.qml` | The card's other pages |
| `StatusNotice.qml`, `UpdateBanner.qml` | Installing, signing in, starting and updating Tuple, on the card |
| `SignIn.qml`, `Updates.qml` | The steps of signing in, and looking for a newer version |
| `Prefs.qml`, `TupleSettings.qml` | The plugin's settings, and Tuple's |
| `bin/install-tuple` | Installs or updates Tuple |
| `Tuple.js` | Validating and formatting Tuple's data |
| `components/` | The card's frame, tiles, rows, buttons and colors, the ringtone |
| `i18n/` | One file per language |

```bash
omarchy plugin validate .
omarchy agent look plugin .
/usr/lib/qt6/bin/qmltestrunner -input tests
tests/install-tuple.sh
```

To add a language, copy `i18n/en.json` to its Omarchy language code, such as `i18n/de.json`, and translate the values.

## License

[MIT](LICENSE)
