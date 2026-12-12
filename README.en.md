# Plan

**English** · [Türkçe](README.md) · Ecosystem: [docs/ECOSYSTEM.md](docs/ECOSYSTEM.md)

**Plan is a small app in the Mac menu bar. It saves notes and links. It also sends files to your phone and TV on the local network.**

Requirements: macOS 14.6 or later, Apple Silicon. Version: 2.0. The user interface is in Turkish or English. It follows the system language.

![Ecosystem](docs/architecture-en.png)

## Quick reference

| Task | How |
|---|---|
| Save text or a link | Press **⌃⌥N**. You can also use Services, the Share menu, the My Notes window, or drag and drop. |
| Organize or search notes | Open the **My Notes** window. Right-click the menu icon and select My Notes. |
| Turn sharing on or off | **Left-click** the menu icon, or press **⌃⌥P**. |
| Send a file to a phone or TV | Press **⌃⌥S**. You can also use Finder, Share, My Notes, or ⋮ and Share on a row. |
| Keep notes on the phone | Turn sharing on. Notes sync automatically. |
| Paste on the phone what you copied on the Mac | Turn sharing on. The clipboard goes to the phone. |

## Features

### 1. Menu bar icon
- **Left-click:** Turn Quick Share on or off. The icon is red when sharing is on.
- **Right-click (or ⌃-click):** Open the menu. The menu has these items: My Notes, Send to Devices, Save to My Notes, Turn on Sharing, Change Shortcuts…, My Files Folder, My Notes Folder, Quit.
- The app does not show in the Dock.

### 2. Save notes and links
- **⌃⌥N:** Save the selected text or link. If nothing is selected, Plan saves the clipboard.
- **Services:** Select text. Then select Services and **Save to My Notes**. If the entry is not there, turn it on in System Settings > Keyboard > Keyboard Shortcuts > Services.
- **Share menu:** In Safari or other apps, select Share and **My Notes**. Plan saves the item and does not open a window.
- **My Notes window:** Type in the field at the bottom. Press **Enter** to save. Press Shift+Enter for a new line. You can also drag a link onto the window.
- **URL scheme:** Use `plan://add?t=…` to save. Use `plan://search?q=…` to search My Notes.

Plan saves text as a link, a note, or a `.txt` file. The save method decides the type:

| Method | Link | `.txt` | Note |
|---|---|---|---|
| ⌃⌥N | The text has no spaces and has `.` or `/`. Plan adds `https://`. | The text is not a link and has more than 116 characters. | All other text |
| Window (Enter) | The text has `http(s)://`. | The text has more than 116 characters. A single link is an exception. | All other text |
| Services, Share, drag and drop | The text has `http(s)://`. | Not applicable | All other text |

⌃⌥N, Services, and the Share menu save to the main folder. The window saves to the open folder.

### 3. My Notes window
The window is 350 × 650 pixels. It has a dark theme. It opens at the top right of the screen. The data is in the `~/Link` folder. You can change the folder in the menu.
- **Open an item:** A link opens in the selected browser. Click a short note to copy its text. A `.txt` file opens in the window. Press and hold a row to copy its content.
- **Browser:** Use the icon at the bottom to select **Safari** or **Quetta** for links.
- **Search:** Type in the field at the bottom. Click the magnifier, or press ⌘F. Plan searches all folders. The search ignores Turkish characters and accents.
- **Row menu ⋮:** Pin, Edit (name), Move, New folder, Share, Delete.
- **Edit mode:** Click the ring button, or press ⌘E. Then select one or more rows.
- **Delete:** Plan does not erase items. It moves them to the hidden `~/.onemsiz` folder in your home folder.

### 4. Global shortcuts
| Shortcut | Action | Accessibility permission |
|---|---|:---:|
| **⌃⌥N** | Save the selected text or link to My Notes | Required |
| **⌃⌥S** | Send the selected files or folders to devices | Required |
| **⌃⌥P** | Turn Quick Share on or off | Not required |

To change, reset, or turn off a shortcut, right-click the menu icon and select **Change Shortcuts…**.

### 5. Quick Share: files and clipboard
Quick Share uses the same protocol as MyLauncher and ATV Basic. It works on the same network. It does not use a cloud or an account.
- **Send:** Press ⌃⌥S. You can also use Finder, Share, My Notes, or ⋮ and Share on a row. Then click a device in the list. When the list opens, sharing turns on.
- After a successful send, sharing turns off.
- Plan sends `.url` and `.txt` files to the Link folder on the other device. Plan sends all other files to the Download folder.
- **Receive:** Plan puts incoming files in your **My Files folder**. The default is Downloads.
- **Clipboard:** When sharing is on, text and links that you copy on the Mac also go to the clipboard of Android devices.

### 6. Automatic sync
When sharing is on, Plan syncs once with each device. This happens about 2 seconds after the device appears. If the device disappears and appears again, Plan syncs again.
- Each device sends **its own** notes. The other device puts them in **a folder with the name of the sending device**.
- When you delete an item, Plan also deletes it from your folder on the other device. Plan does not change files that belong to the other device.
- Plan transfers only new or changed files.

## Other devices

| Device | Send files | Note sync | Clipboard |
|---|:---:|:---:|:---:|
| MyLauncher (Android 10 or later) | ✅ Both directions | ✅ Automatic | ✅ Mac to phone |
| ATV Basic (Android TV) | ✅ Both directions | — | — |

For more information, see [docs/ECOSYSTEM.md](docs/ECOSYSTEM.md).

## Build and test
Prerequisites: Xcode or Command Line Tools, and Rust (rustup).
```bash
./build.sh            # Make Plan.app and Plan-macOS.zip (arm64, ad-hoc signed)
scripts/build_rust.sh # Build the Rust core only. Do this once, BEFORE swift build or swift test
swift test            # Run the My Notes storage tests
cd qshare_core && cargo test      # Run the protocol and sync tests (end to end on 127.0.0.1)
cd rust/plan_core && cargo test   # Run the search tests
```

## Project layout
```
Package.swift            # Plan (app) and PlanTests
Info.plist, version.env  # One Info.plist. The version is in version.env
build.sh                 # Makes Plan.app and Plan-macOS.zip
scripts/build_share.sh   # Builds the Share extension (build.sh calls it)
ShareExtension/          # Safari and Share menu extension (tr and en InfoPlist.strings)
Resources/               # Icons, tr and en ServicesMenu.strings
Sources/Plan/
├── App.swift            # Entry point: My Notes window, menu bar icon, AppDelegate, Services
├── QuickCapture.swift   # Global shortcut and capture of selected text
├── ShortcutSettings.swift # Window to change shortcuts
├── QuickShare.swift     # Quick Share: Bonjour and state (Rust does network and file work)
├── SharePanel.swift     # Panel to select a device for files
└── Notlarim/            # Models, Store, Services, ViewModel, Views, Support
rust/plan_core/          # Note search (std only)
qshare_core/             # Sharing and sync core (shared with MyLauncher and ATV Basic)
```

**Rust core:** Rust (std only) does the heavy work. It does not touch the user interface. Swift connects to Rust through a C ABI. Rust does these tasks: search, Turkish and accent folding, the receive server (`/u /m /f /x /d`, fast bundles `/b /g`), send, and sync. Swift does Bonjour (`_qshare._tcp`) and the user interface. Three repositories each keep a separate copy of `qshare_core`. To manage it from one source, use a git submodule.

**Localization:** All text goes through `L("türkçe", "english")` (`Notlarim/Support/Localization.swift`). The Services entry is in `Resources/{tr,en}.lproj`. The name of the Share extension is in `ShareExtension/{tr,en}.lproj`.
