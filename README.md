# JSONSender

JSONSender is a native macOS app for sending JSON payloads to one or more HTTP(S) hosts.

## Features

- Manage multiple target hosts.
- Enable or disable each host independently.
- Configure protocol, host name, port, and API path.
- Manage multiple JSON body presets with tabs.
- Rename body tabs inline.
- Add typed key-value fields:
  - String
  - Number
  - Boolean
- Enable or disable each field independently.
- Send the selected JSON body to every enabled host.
- View per-host JSON results in the result pane.
- Save hosts, body tabs, fields, and selections automatically.
- Import and export settings as JSON files.

## Requirements

- macOS 13 or later
- Xcode command line tools or Xcode with SwiftPM support

## Build

```sh
swift build
```

## Run

The project includes a helper script that builds a local `.app` bundle and launches it:

```sh
./script/build_and_run.sh
```

Optional modes:

```sh
./script/build_and_run.sh --verify
./script/build_and_run.sh --logs
./script/build_and_run.sh --debug
```

## Settings

App settings are saved automatically to:

```text
~/Library/Application Support/JSONSender/settings.json
```

The saved settings include target hosts, JSON body tabs, field values, enabled states, and current selections. Result output is not persisted.

Use **File > Import Settings...** to replace the current settings with a JSON settings file. Use **File > Export Settings...** to save the current settings to a JSON file.

## Notes

Each host has a protocol setting:

- **Auto** honors `http://` or `https://` in the host name. Without a scheme, it uses HTTPS for port `443` and HTTP for other ports.
- **HTTPS** and **HTTP** explicitly select the protocol, including for custom ports.

Settings saved by older versions are loaded in **Auto** mode.

## License

MIT License. See [LICENSE](LICENSE).
