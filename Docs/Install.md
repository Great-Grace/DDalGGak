# Installing DDalGGak

This guide is for private/local installation from GitHub source.

## Requirements

- macOS 14 or newer
- Xcode or Xcode Command Line Tools
- Git access to the private repository

Install Xcode Command Line Tools if Swift is missing:

```sh
xcode-select --install
```

## Build And Install

Clone the repository:

```sh
git clone https://github.com/Great-Grace/DDalGGak.git
cd DDalGGak
```

Verify, package, and copy the app:

```sh
swift test
Scripts/security_check.sh
Scripts/package_app.sh
rm -rf /Applications/DDalGGak.app
cp -R dist/DDalGGak.app /Applications/
open /Applications/DDalGGak.app
```

## Enable macOS Permissions

DDalGGak needs permission to observe global key-down events:

1. Open `System Settings`.
2. Go to `Privacy & Security`.
3. Enable `DDalGGak` under `Accessibility`.
4. Enable `DDalGGak` under `Input Monitoring`.
5. Quit and reopen DDalGGak if macOS asks for a restart.

The app listens for key-down events only to trigger local sound playback. It does not store typed characters.

Use the app's `Refresh permission` button after changing the macOS settings. `Listen` starts monitoring with the current permission state and does not request another approval prompt.

If DDalGGak appears enabled in both privacy sections but macOS still blocks listening, reset the stale privacy entries and grant them again:

```sh
tccutil reset Accessibility dev.local.ddalggak
tccutil reset ListenEvent dev.local.ddalggak
rm -rf /Applications/DDalGGak.app
cp -R dist/DDalGGak.app /Applications/
open /Applications/DDalGGak.app
```

## Updating

Pull the latest source, rebuild, and replace the app:

```sh
git pull
swift test
Scripts/package_app.sh
rm -rf /Applications/DDalGGak.app
cp -R dist/DDalGGak.app /Applications/
open /Applications/DDalGGak.app
```

The app footer also has an `Update` button. It downloads the latest `DDalGGak.zip` and `SHA256SUMS` from GitHub Releases, verifies the checksum, replaces the current `DDalGGak.app`, and relaunches.

The direct updater works only when the latest release assets are accessible without embedding a GitHub token. For a private repository, keep using the terminal update flow unless you intentionally make release assets reachable.

Older local settings from the previous app name are migrated into DDalGGak automatically the first time the new app loads settings.

## Real Samples

The packaged app already includes short CC0 real-keyboard samples for all four profiles. To override them with your own higher-quality pack, place files named `blue.wav`, `brown.wav`, `red.wav`, or `thock.wav` in:

```text
~/Library/Application Support/DDalGGak/Samples/
```

Restart DDalGGak after replacing sample files.

## Uninstalling

Quit DDalGGak, then remove the app and local settings:

```sh
rm -rf /Applications/DDalGGak.app
rm -rf "$HOME/Library/Application Support/DDalGGak"
```

To remove macOS permission entries, use `System Settings -> Privacy & Security` and remove DDalGGak from `Accessibility` and `Input Monitoring`.

## Gatekeeper Note

The local package is ad-hoc signed for local testing. It is not Developer ID signed or notarized.

For personal builds created on your own Mac, this is usually enough. For a public downloadable release, DDalGGak needs paid Apple Developer Program access for Developer ID signing and notarization.
