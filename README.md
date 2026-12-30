# omarchy-tuple

[Tuple](https://tuple.app) in the [Omarchy](https://omarchy.org) bar: see who is online, answer and start calls, and join rooms without opening the Tuple window.

![The card when idle, when someone is calling, and in a call](docs/screenshot.png)

This is an unofficial plugin, not made or endorsed by Tuple.

## Features

- Rings, pulses in the bar and opens the card when someone calls; accept or decline there
- Mute, share your screen, and leave the call you are in
- Call someone who is online, or join someone who is already in a call
- Join personal and team rooms; joining your own room also copies its link
- Accept or decline a second caller while you are in a call
- Missed calls, with call back
- A switch to go offline, so contacts can't see or call you
- English and Turkish, following Omarchy's language

## Requirements

- Omarchy 4 with its Quickshell-based shell (developed on 4.6.3)
- The Tuple Linux app, signed in, with `tuple` on the `PATH` (developed on v2026_12_21.0)
- For the ringtone: `pw-play` (PipeWire) and the freedesktop sound theme (`sound-theme-freedesktop`)

It uses Omarchy's own QML components (`qs.Ui`, `qs.Commons`), so it does not run on Ubuntu, on GNOME or KDE, in Waybar, or in a plain Quickshell setup.

## Install

```bash
omarchy plugin add https://github.com/merendmrc/omarchy-tuple.git --enable
```

Update it with `omarchy plugin update merendmrc.tuple`, and remove it with `omarchy plugin remove merendmrc.tuple`.

## How it works

The plugin follows `tuple state follow` and runs `tuple` commands; it has no server and collects nothing. Its only network requests of its own are for contacts' photos, from the addresses Tuple provides.

Tuple starts with the bar. If you stop it yourself with `tuple stop`, the plugin leaves it stopped and picks it up again when it is back, or when you press "Start Tuple" on the card. To keep it off across restarts of the shell, use the switch on the card.

Tuple has no "appear offline" setting, so the switch stops the Tuple daemon. Running any `tuple` command, or opening the app, starts it again. The choice is remembered in `~/.local/state/omarchy-tuple/offline`.

Tuple has no decline command either, so declining runs `tuple call leave` for the call that is ringing.

Sharing uses `tuple share` and `tuple unshare`, which Tuple lists as deprecated without a replacement yet.

## Development

| File | What it does |
| --- | --- |
| `BarWidget.qml` | The bar button, and what must happen on every monitor |
| `TupleClient.qml` | Follows the daemon's state and runs commands |
| `CallCard.qml` | The card |
| `Tuple.js` | Validating and formatting Tuple's data |
| `components/` | The card's frame, tiles, rows, buttons and colors, the ringtone |
| `i18n/` | One file per language |

```bash
omarchy plugin validate .
omarchy agent look plugin .
/usr/lib/qt6/bin/qmltestrunner -input tests
```

To add a language, copy `i18n/en.json` to its Omarchy language code, such as `i18n/de.json`, and translate the values.

## License

[MIT](LICENSE)
