# Plan — macOS menu bar: search + quick notes + sharing + My Notes

**English** · [Türkçe](README.md) · Ecosystem: [docs/ECOSYSTEM.md](docs/ECOSYSTEM.md)

One app, two parts:

1. **Menu-bar panel** (Plan): search, quick note/link capture, Quick Share.
2. **My Notes** ("Notlarım"): a full window for notes and links. It is no longer a separate app; the **pencil** button at the top of the panel opens the My Notes window inside this app.

The UI language follows the system language: Turkish if it is Turkish, English otherwise.

## Menu-bar panel

- Top bar: [Share] [search box] [Pencil] [✕]. Pencil = opens **My Notes**; Close (✕) quits the app. When sharing is on, a **Sync ⇄** button appears under the device list, level with the "ON" icon.
  Typing shows a single row below: (query · added engines · **clear** · **Search in My Notes** · +). Note results are no longer shown in the bar: the **Search in My Notes** (magnifier) icon opens My Notes and lists the results inside the window.
- Add a search engine: the + in the search row → enter a name and an address (`%s` is replaced by the search term), then Add. A new engine appears at the far right with its first letter (right-click → Delete).
- Enter / "Add": a link is saved as a .url in `~/Link/Url` (if you are inside another subfolder of My Notes it stays there); short text is saved as a note; text longer than 116 characters is saved as .txt.
- Select text in any app → Services → **"Save to My Notes"** (the first time you may need to enable it in System Settings > Keyboard > Keyboard Shortcuts > Services). For links the page title is fetched automatically.
- **Global shortcuts** (work in any app; the first use needs System Settings → Privacy & Security → **Accessibility** permission):
  - **Save to My Notes — ⌃⌥N**: the selected text or link is added to My Notes. The rule is simple: **data containing spaces is not a link** (short → note, longer than 116 chars → .txt); anything without spaces that contains a dot or `/` is saved as a **link** (`https://` is prepended if there is no `://`); a single word without a dot or `/` becomes a note.
  - **Send to Devices — ⌃⌥S**: only selected **files/folders** are sent to open devices (the Quick Share panel opens; click a device to send). Text/links are not sent (use ⌃⌥N for text; while sharing is on, text you copy is already sent to the phone's clipboard).
  - If nothing is selected, the clipboard is used. Right-click the menu-bar icon → **Change Shortcuts…**: press a new key combination for each shortcut; **Reset** restores the default, **Disable** turns the shortcut off. Both actions can also be run by hand from the same menu.
- Quick Share (same protocol as Android): the antenna button on the left = turn receiving files from the network on/off (light-blue "ON" when active). Clicking the "Received" row on the sharing screen opens the folder where the file was saved. While sharing is on, open devices are listed at the bottom; send files with the folder icon. As long as sharing is on, anything you copy on the Mac (text/link) is also copied to the clipboard of discovered Android devices (`POST /c`; when you switch it on, the current clipboard is sent too).
- Right-click the menu-bar icon: **My Files folder** (choose where received files go), **My Notes folder** (choose where notes are stored; `~/Link` if unset). No destination is asked when sending: note files (.url/.txt) go to the other device's Link folder, other files to its Download folder. Quit.

## My Notes window

The window opens at 400 × 600 and docks to the right edge of the screen. It stays on top by default. The app does not show in the Dock; it lives in the menu bar only.

- Notes live in `~/Link`, the same layout as the Link folder on Android. Folders, renaming, moving, sorting.
- Look and buttons match the Android My Notes screen (same Material icons, dark theme): in the top bar the title with **new folder**, **U**, **D**, **refresh**; each row has an icon on the left (folder / link / text file) and ⋮ on the right.
- The row's ⋮: Pin / Move / Share / Delete. A pinned item's ⋮ turns dark red. **U**: the current folder becomes the default save location for links (default: `~/Link/Url`). **D**: the current folder becomes the default for other items (short text and .txt; default: `~/Link`). Both apply only when adding from the root folder; inside another subfolder, items are saved there.
- Bottom bar: a framed add field (Enter: save), a counter under it, **two nested rings** (edit / multi-select / sort mode) and right next to them the **back button** (parent-folder icon; present on every screen: leaves search results, closes editing, otherwise goes up one folder; ⌘[), search, clear, paste. In edit mode tap a row to select; with one row selected its name is edited in the field below (Save); with several selected, move-to-top / up / down / move-to-bottom buttons appear. The pin at the top right toggles always-on-top (default: off; Mac window only).
- Share: the files (.txt / .url) of the selected notes are sent to an open device with **Quick Share** (like the Share dialog on Android); if Quick Share is off the window shows an "On" button.
- Delete does not delete: it moves items to the hidden `~/.onemsiz` folder.
- Clicking a short note row copies its text to the clipboard; long-press also copies.
- Search inside `.txt` (⌘F), matches are highlighted, ▲▼ to step through.
- **Auto-sync**: while Quick Share is on, device scanning continues; every visible device (found at start or appearing later) is synced once after 2 s, and again if it disappears and reappears. Silent when nothing differs. On Android: a scan + sync when the service starts and when the network arrives/changes. Logs: `Console.app` → "[Plan] otomatik"; Android: logcat tag `QS`.
- Sync: with Quick Share on, the ⇄ icon above the device list opens a window where you tick devices and choose "This device wins / Other device wins / Make both the same". The contents of `~/Link` (and `<home>/Link` on Android) are synced; deletions are permanent (no Trash); only the "This device wins" / "Other device wins" modes delete.
- Share menu: **My Notes** appears in Safari's/Finder's Share menu (the `PlanShare.appex` extension inside the app; its name is localized — "Notlarım" in Turkish, "My Notes" in English).
- File sharing: select file(s) in **Finder** → Share → **My Notes**: the open-devices panel appears; click a device to send (folders are zipped).
- URL scheme: `plan://add?t=…` (from the Share menu: **no window opens, the app does not come forward**; saving happens in the background with a brief notification) and `plan://search?q=…` (opens My Notes with results inside).

## Folder layout

```
Package.swift            # Plan (app) + PlanTests
Info.plist, version.env  # one Info.plist; version number lives in version.env
build.sh                 # Plan.app + Plan-macOS.zip (Apple Silicon / arm64 only, ad-hoc signed)
scripts/build_share.sh   # builds the Share extension (called by build.sh)
ShareExtension/          # Safari/Share-menu extension (built separately; en/tr InfoPlist.strings)
Resources/               # icons, tr/en ServicesMenu.strings
Sources/Plan/
├── App.swift            # entry: My Notes window, menu-bar icon (click = My Notes; red while sharing), AppDelegate, Services
├── QuickCapture.swift   # global shortcut + capturing selected text into My Notes
├── ShortcutSettings.swift # window to change shortcuts (key recorder)
├── QuickShare.swift     # Quick Share: Bonjour + state; network/file work in Rust (RustShare bridge)
└── Notlarim/            # My Notes code (Models, Store, Services, ViewModel, Views, Support)
Tests/PlanTests/         # tests for the My Notes storage layer
```

## Localization

All user-visible text goes through `L("türkçe", "english")` (`Sources/Plan/Notlarim/Support/Localization.swift`), which picks the language from the system's preferred language. The Services menu entry is in `Resources/{tr,en}.lproj/ServicesMenu.strings`, and the Share extension name in `ShareExtension/{tr,en}.lproj/InfoPlist.strings`. To add a language, add the extra argument/branch in `L` and a new `.lproj`.

## Rust core (CPU-heavy work)

Heavy work runs in `rust/plan_core` (std only, no crates.io dependencies) without touching the UI, bound to Swift through a C ABI (`Sources/CPlanCore/include/plan_core.h` → `Support/RustCore.swift`):

| Job | Rust module | Used in Swift |
|---|---|---|
| Search: folder walk (`.order.txt`/`.pinned.txt` ordering), file reading, matching, snippets (parallel) | `tree.rs`, `search.rs`, `fold.rs`, `unicode.rs` (shared: `qshare_core`) | `NotesStore.search` / `searchAsync` (panel and My Notes) |
| Turkish/accent-insensitive folding | `fold.rs` | `NotesStore.fold` |
| Quick Share receiving server (`POST /u`, `GET /m`, `GET /f`, `DELETE /x`, `POST /d`), name sanitizing, `.part` → final name | `qshare_core/src/share/server.rs`, `proto.rs` | `RustShare.Server` (`QuickShare.start`) |
| Sending files/folders (folder → zip via `ditto`) | `qshare_core/src/share/client.rs` | `RustShare.send` (`QuickShare.send`) |
| My Notes sync: manifest, 3 modes, safe path resolution, parallel bulk transfer | `qshare_core/src/share/sync.rs`, `proto.rs` | `RustShare.sync`, `NoteSync.resolve` |

**Speed design:** sync first builds a full plan (send/receive/folder/delete); if the other device announces `X-Plan-Proto: 2`, files are split into ~8 MiB / 512-file bundles and moved over at most 4 parallel connections as single streams (`POST /b`, `POST /g`; `qshare_core/src/share/bundle.rs`); the local scan and the remote manifest download run concurrently. With older devices such as Android it falls back to per-file requests (in parallel). Multi-file sending also uses 4 connections.

Bonjour advertising/discovery (`_qshare._tcp`: `NetService` + `NWBrowser`) and the UI stay in Swift; Swift hands the discovered device to Rust as `ip:port` (`QuickShare.resolveAddress`). The Rust side is also tested end-to-end over 127.0.0.1 in `cargo test` (`qshare_core/tests/share_loopback.rs`).

### The core shared with Android: `qshare_core/`

The sharing protocol, receiving server, file sending, folder sync and Unicode (NFC/NFD) code live in the **same `qshare_core` crate as the Android app (MyLauncher)** and ATV Basic. Platform differences are chosen by configuration (`Config`, `Scope`); Plan uses the defaults (`Scope::link`: permanent delete, hidden folders skipped, `name (2).ext`). The `plan_qs_*` C ABI is unchanged.

`qshare_core` sits in the same directory (`qshare_core/`) in each repo. To manage it from one source you can use a git submodule: `git submodule add <qshare_core-repo-url> qshare_core` (add `submodules: true` to the `actions/checkout` step in CI).

Tests: `cd qshare_core && cargo test` (protocol, sync) and `cd rust/plan_core && cargo test` (search). Unicode tables are generated with `qshare_core/tools/gen_unicode.py`.

## Build

```bash
./build.sh            # needs Xcode/Command Line Tools + Rust (rustup); it builds Rust too
scripts/build_rust.sh # Rust core only (once, BEFORE swift build / swift test)
swift test            # unit tests
```

Requirements: macOS 14.6+, Apple Silicon (arm64).
