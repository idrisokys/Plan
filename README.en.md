# Plan

**English** · [Türkçe](README.md) · Ecosystem: [docs/ECOSYSTEM.md](docs/ECOSYSTEM.md)

**A light helper that lives in your Mac's menu bar: a quick note/link notebook and local-network file sharing with your phone and TV.**
macOS 14.6+ · Apple Silicon · version 2.0 · UI in Turkish/English (follows the system language)

![Ecosystem](docs/architecture-en.png)

## At a glance

| I want to… | In Plan |
|---|---|
| Save a piece of text or a link | **⌃⌥N**, Services, the Share menu, the My Notes window, or drag and drop |
| Organise and search my notes | The **My Notes** window (right-click the menu icon → My Notes) |
| Turn sharing on/off | **Left-click** the menu icon or press **⌃⌥P** |
| Send a file to my phone / TV | **⌃⌥S**, Finder → Share → My Notes, or ⋮ → Share on a row |
| Have my notes on my phone too | **Auto-sync** while sharing is on |
| Paste on the phone what I copied on the Mac | While sharing is on, the clipboard goes to the phone |

## Features

### 1. Menu bar icon
- **Left-click:** turns Quick Share on/off. The icon is red while on.
- **Right-click (or ⌃-click):** My Notes · Send to Devices · Save to My Notes · Turn on Sharing · Change Shortcuts… · My Files Folder · My Notes Folder · Quit.
- The app does not show in the Dock.

### 2. Saving notes and links
- **⌃⌥N:** saves the selected text/link (or the clipboard if nothing is selected).
- **Services:** select text → Services → **"Save to My Notes"** (the first time you may need to enable it under System Settings › Keyboard › Keyboard Shortcuts › Services).
- **Share menu:** in Safari and other apps, Share → **My Notes**. Saves without opening a window.
- **My Notes window:** type in the bottom field + **Enter** (Shift+Enter for a new line), or drag a link onto the window.
- **URL scheme:** `plan://add?t=…` (save) and `plan://search?q=…` (search My Notes).

Whether text becomes a link, a note or a `.txt` depends slightly on how you save it:

| Path | Link | `.txt` | Note |
|---|---|---|---|
| ⌃⌥N | No spaces and contains `.` or `/` (`https://` is added) | Not a link and longer than 116 characters | Everything else |
| Window (Enter) | Contains `http(s)://` | Longer than 116 characters (unless a single link) | Everything else |
| Services, Share, drag and drop | Contains `http(s)://` | — | Everything else |

⌃⌥N, Services and the Share menu save to the main folder; the window saves to the folder you have open.

### 3. My Notes window
350 × 650, dark theme, placed at the top right of the screen. Data lives in `~/Link` (changeable from the menu).
- **Opening:** a link opens in the chosen browser, clicking a short note copies it, a `.txt` opens in the window. Long-press a row to copy its content.
- **Browser:** the bottom icon picks **Safari** or **Quetta** for links.
- **Search:** type in the bottom field → magnifier (or ⌘F). Searches all folders; Turkish/accent-insensitive.
- **Row menu ⋮:** Pin · Edit (name) · Move · New folder · Share · Delete.
- **Edit mode** (ring button / ⌘E): select several rows and reorder with **↑ / ↓**.
- **`.txt`:** ⌘E edit, ⌘S save, ⌘F find in text.
- **Delete:** items are not erased; they move to the hidden `~/.onemsiz` folder in your home directory.

### 4. Global shortcuts
| Shortcut | Action | Accessibility permission |
|---|---|:---:|
| **⌃⌥N** | Save selected text/link to My Notes | required |
| **⌃⌥S** | Send selected files/folders to devices | required |
| **⌃⌥P** | Turn Quick Share on/off | not required |

Right-click → **Change Shortcuts…** to change, reset or disable each one.

### 5. Quick Share — files and clipboard
Same protocol as MyLauncher and ATV Basic: same network, no cloud, no account.
- **Send:** ⌃⌥S, Finder → Share → My Notes, or ⋮ → Share → click a device in the list. Opening the list turns sharing on.
- **Sharing turns itself off after a successful send.**
- If you send only `.url`/`.txt` files they go to the other device's Link folder; other files go to its Download folder.
- **Receive:** incoming files land in your **My Files folder** (Downloads by default).
- **Clipboard:** while sharing is on, text/links copied on the Mac also go to Android devices' clipboards.

### 6. Auto-sync
While sharing is on, Plan syncs once with each device about 2 s after it appears, and again if it disappears and comes back.
- Each device sends **its own** notes; on the other side they go into **a folder named after the sending device**.
- Items you delete are also removed from "your" folder on the other device. That device's own files are never touched.
- Only new or changed files are transferred.

## With your other devices

| Device | Send files | Note sync | Clipboard |
|---|:---:|:---:|:---:|
| MyLauncher (Android 10+) | ✅ both ways | ✅ automatic | ✅ Mac → phone |
| ATV Basic (Android TV) | ✅ both ways | — | — |

Details: [docs/ECOSYSTEM.md](docs/ECOSYSTEM.md).

## Build and test
```bash
./build.sh            # needs Xcode/Command Line Tools + Rust (rustup); Plan.app + Plan-macOS.zip (arm64, ad-hoc signed)
scripts/build_rust.sh # Rust core only (once, BEFORE swift build / swift test)
swift test            # My Notes storage-layer tests
cd qshare_core && cargo test      # protocol + sync (end-to-end over 127.0.0.1)
cd rust/plan_core && cargo test   # search
```

## Project layout
```
Package.swift            # Plan (app) + PlanTests
Info.plist, version.env  # one Info.plist; version in version.env
build.sh                 # Plan.app + Plan-macOS.zip
scripts/build_share.sh   # builds the Share extension (called by build.sh)
ShareExtension/          # Safari/Share-menu extension (tr/en InfoPlist.strings)
Resources/               # icons, tr/en ServicesMenu.strings
Sources/Plan/
├── App.swift            # entry: My Notes window, menu-bar icon, AppDelegate, Services
├── QuickCapture.swift   # global shortcut + capturing selected text
├── ShortcutSettings.swift # shortcut-change window
├── QuickShare.swift     # Quick Share: Bonjour + state (network/file work in Rust)
├── SharePanel.swift     # device picker panel for files
└── Notlarim/            # Models, Store, Services, ViewModel, Views, Support
rust/plan_core/          # note search (std-only)
qshare_core/             # sharing/sync core (shared with MyLauncher and ATV Basic)
```

**Rust core:** heavy work runs in Rust (std only) without touching the UI and is bound to Swift through a C ABI. Search, Turkish/accent-insensitive folding, the receiving server (`/u /m /f /x /d`, fast bundles `/b /g`), sending and sync are in Rust; Bonjour (`_qshare._tcp`) and the UI stay in Swift. `qshare_core` is kept as separate copies in three repos; a git submodule is recommended to manage it from one source.

**Localization:** all text goes through `L("türkçe", "english")` (`Notlarim/Support/Localization.swift`); the Services entry lives in `Resources/{tr,en}.lproj`, the Share extension name in `ShareExtension/{tr,en}.lproj`.
