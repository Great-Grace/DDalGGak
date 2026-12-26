# Installation Guide

DDalGGak runs natively on **macOS 14 (Sonoma) or newer (Apple Silicon)** and **Windows 10/11 (x64)**. It is distributed free of charge as source-available software under [`MITNC-1.0`](../LICENSE).

---

## macOS (Apple Silicon)

### Option 1: Download from GitHub Releases

1. Download `DDalGGak-<version>-macos-arm64.zip` and `SHA256SUMS` from [GitHub Releases](https://github.com/Great-Grace/DDalGGak/releases).
2. Verify the checksum (optional, recommended):
   ```sh
   shasum -a 256 -c SHA256SUMS
   ```
3. Unzip the archive and drag `DDalGGak.app` into `/Applications`.

### Option 2: Build from Source

```sh
git clone https://github.com/Great-Grace/DDalGGak.git
cd DDalGGak
swift test
bash Scripts/package_app.sh
cp -R dist/DDalGGak.app /Applications/
open /Applications/DDalGGak.app
```

### First Launch Approval (Ad-Hoc Signed / Not Notarized)

Pre-built macOS artifacts are ad-hoc signed rather than notarized with an Apple Developer ID. Approve the app once after installing:

- **macOS 15 Sequoia or newer:** Open `DDalGGak.app`, dismiss the warning (`Done`), go to **System Settings → Privacy & Security**, click **Open Anyway** next to DDalGGak, and confirm.
- **macOS 14 Sonoma:** Right-click (or Control-click) `DDalGGak.app` → **Open** → click **Open** in the dialog.
- **Terminal alternative:**
  ```sh
  xattr -dr com.apple.quarantine /Applications/DDalGGak.app
  ```

### Grant Input Monitoring Permission

1. Click the keyboard icon in the menu bar and choose **Check permission**.
2. Go to **System Settings → Privacy & Security → Input Monitoring** and turn on **DDalGGak** (required).
3. Only if the app still asks, also enable **Accessibility**. Most Macs only need Input Monitoring because DDalGGak uses a listen-only event tap.
4. Quit and reopen DDalGGak if macOS prompts you to.

### Updating & Re-Granting Permissions

There is no built-in auto-updater. Replace `/Applications/DDalGGak.app` with the newer build. Because ad-hoc builds have a new signature per build, if sound stops after upgrading, remove DDalGGak (`−`) from **Input Monitoring** (and **Accessibility** if listed) and re-enable it.

### Uninstall (macOS)

1. Quit DDalGGak from the menu bar panel.
2. Move `/Applications/DDalGGak.app` to Trash.
3. Delete settings at `~/Library/Application Support/DDalGGak`.
4. Remove DDalGGak from **System Settings → Privacy & Security → Input Monitoring** (and **Accessibility** if listed).

---

## Windows 10/11 (x64)

### Option 1: Build from Source (.NET 10 SDK)

```powershell
git clone https://github.com/Great-Grace/DDalGGak.git
cd DDalGGak\windows
dotnet test --project tests/DDalGGak.Core.Tests
dotnet publish src/DDalGGak.Windows -c Release -p:DDalGGakVersion=1.1.0 -o publish
.\publish\DDalGGak.exe
```

### Option 2: CI / Release Artifact

Unsigned single-file executables (`DDalGGak.exe`) do not require a separate .NET install. Windows SmartScreen may display an "Unknown publisher" warning on first launch — click **More info → Run anyway** after verifying the file hash.

### System Tray Behavior

Closing the window (`✕`) minimizes DDalGGak to the notification area so typing sounds keep playing. Right-click the tray icon and choose **Quit DDalGGak** to exit completely.

---

## Troubleshooting

- **Bluetooth audio lag:** Latency on Bluetooth headphones comes from wireless codec buffering. Built-in speakers or wired headphones give the lowest perceived latency.
- **No sound on macOS:** Check that the toggle in the menu bar panel is enabled, **Input Monitoring** is granted, and try quitting and reopening the app.
- **Privacy:** DDalGGak never stores typed characters or sends data over the network. See [Privacy.md](Privacy.md).
