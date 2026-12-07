import SwiftUI
import AppKit

@main
struct PlanApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var delegate
    @StateObject private var notes = NotesModel.shared

    var body: some Scene {
        // Notlarım: menü çubuğundaki kalem düğmesiyle açılan tek pencere.
        // Tek pencere olduğu için plan:// adresi geldiğinde yeni pencere açılmaz.
        Window(L("Notlarım", "My Notes"), id: NotesWindow.id) {
            NotesRoot().environmentObject(notes)
        }
        .defaultSize(width: 350, height: 650)
        .windowResizability(.contentSize)
        // plan://add (Paylaş menüsü) gibi dış olaylar pencereyi kendiliğinden açmasın; paylaşım arka planda biter.
        // Pencere yalnızca kalem düğmesi / menü / plan://search ile (NotesWindow.show) açılır.
        .handlesExternalEvents(matching: [])
        .commands {
            CommandGroup(replacing: .newItem) { }
            CommandMenu(L("Notlarım", "My Notes")) {
                Button(L("Ekle", "Add")) { notes.addFromText() }
                    .keyboardShortcut(.return, modifiers: .command)
                Button(L("Metin Dosyası Olarak Ekle (.txt)", "Add as Text File (.txt)")) { notes.addTxt() }
                    .keyboardShortcut(.return, modifiers: [.command, .shift])
                Button(L("Ara", "Search")) { notes.startSearch() }
                    .keyboardShortcut("f", modifiers: .command)
                Divider()
                Button(L("Yeni Klasör", "New Folder")) { notes.sheet = .folder }
                    .keyboardShortcut("n", modifiers: [.command, .shift])
                Button(L("Düzenle", "Edit")) { notes.toggleEdit() }
                    .keyboardShortcut("e", modifiers: .command)
                Button(L("Yenile", "Refresh")) { notes.refresh() }
                    .keyboardShortcut("r", modifiers: .command)
                Button(L("Geri", "Back")) { notes.goBack() }
                    .keyboardShortcut("[", modifiers: .command)
                Divider()
                Button(L("Yazıyı Büyüt", "Larger Text")) { notes.bumpFont(1) }
                    .keyboardShortcut("+", modifiers: .command)
                Button(L("Yazıyı Küçült", "Smaller Text")) { notes.bumpFont(-1) }
                    .keyboardShortcut("-", modifiers: .command)
            }
        }
    }
}

/// Notlarım penceresinin kökü: pencere açma eylemini saklar (AppDelegate'in plan://search adresi için).
private struct NotesRoot: View {
    @Environment(\.openWindow) private var openWindow
    var body: some View {
        NotesContentView().onAppear { NotesWindow.opener = openWindow }
    }
}

/// Menü çubuğu simgesi: uygulama ana simgesinin küçüğü (Resources/MenuIcon.png, 44px = 22pt @2x).
enum MenuIcon {
    static let image: NSImage = {
        let img = Bundle.main.url(forResource: "MenuIcon", withExtension: "png").flatMap { NSImage(contentsOf: $0) }
            ?? NSImage(systemSymbolName: "magnifyingglass.circle", accessibilityDescription: "Notlarım")
            ?? NSImage()
        img.size = NSSize(width: 20, height: 20)
        img.isTemplate = false      // renkli kalsın (ana simgenin küçüğü)
        return img
    }()
}

/// Menü çubuğu simgesi: tıklayınca alttaki arama çubuğu görünür, tekrar tıklayınca gizlenir.
/// Sağ tık (veya ⌃-tık): Notlarım / Çık menüsü.
@MainActor
final class StatusItemController: NSObject {
    static let shared = StatusItemController()
    private var item: NSStatusItem?

    func install() {
        guard item == nil else { return }
        let it = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        it.button?.image = MenuIcon.image
        it.button?.target = self
        it.button?.action = #selector(clicked)
        it.button?.sendAction(on: [.leftMouseUp, .rightMouseUp])
        item = it
    }

    @objc private func clicked() {
        let e = NSApp.currentEvent
        if e?.type == .rightMouseUp || e?.modifierFlags.contains(.control) == true {
            let m = NSMenu()
            let rec = NSMenuItem(title: L("Dosyalarım klasörü", "My Files Folder"), action: #selector(chooseSaveLocation), keyEquivalent: "")
            rec.target = self
            rec.toolTip = QuickShare.receiveDir.path
            let folder = NSMenuItem(title: L("Notlarım klasörü", "My Notes Folder"), action: #selector(chooseNotesLocation), keyEquivalent: "")
            folder.target = self
            folder.toolTip = NotesStore.root?.path
            let quit = NSMenuItem(title: L("Çık", "Quit"), action: #selector(quit), keyEquivalent: "")
            quit.target = self
            let send = NSMenuItem(title: QuickCapture.Action.send.title + "   " + QuickCapture.display(.send),
                                  action: #selector(sendSelectionNow), keyEquivalent: "")
            send.target = self
            let save = NSMenuItem(title: QuickCapture.Action.save.title + "   " + QuickCapture.display(.save),
                                  action: #selector(saveSelectionNow), keyEquivalent: "")
            save.target = self
            let change = NSMenuItem(title: L("Kısayolları Değiştir…", "Change Shortcuts…"),
                                    action: #selector(changeShortcut), keyEquivalent: "")
            change.target = self
            m.addItem(send); m.addItem(save); m.addItem(change); m.addItem(.separator())
            m.addItem(rec); m.addItem(folder); m.addItem(.separator()); m.addItem(quit)
            item?.menu = m
            item?.button?.performClick(nil)
            item?.menu = nil
        } else {
            FloatingBar.shared.toggle()
        }
    }

    /// Menüden elle tetikleme (kısayollarla aynı iş).
    @objc private func saveSelectionNow() { QuickCapture.run(.save) }
    @objc private func sendSelectionNow() { QuickCapture.run(.send) }

    /// Kısayolları değiştirme penceresi.
    @objc private func changeShortcut() { ShortcutSettings.shared.show() }

    /// Paylaşımla gelen dosyaların kaydedileceği klasörü seçtirir (UserDefaults "recvDir").
    @objc private func chooseSaveLocation() {
        NSApp.activate(ignoringOtherApps: true)
        let p = NSOpenPanel()
        p.canChooseFiles = false; p.canChooseDirectories = true; p.canCreateDirectories = true
        p.allowsMultipleSelection = false
        p.directoryURL = QuickShare.receiveDir
        p.prompt = L("Seç", "Choose")
        p.message = L("Paylaşımla gelen dosyaların kaydedileceği klasörü seç", "Choose where received files are saved")
        if p.runModal() == .OK, let u = p.url { UserDefaults.standard.set(u.path, forKey: "recvDir") }
    }

    /// Notların (link / metin dosyaları) kaydedileceği klasörü seçtirir (UserDefaults "notesDir").
    /// Seçilince liste yeni klasörden okunur; paylaşım açıksa Link eşitlemesi de yeni klasörü kullansın diye yeniden başlatılır.
    @objc private func chooseNotesLocation() {
        NSApp.activate(ignoringOtherApps: true)
        let p = NSOpenPanel()
        p.canChooseFiles = false; p.canChooseDirectories = true; p.canCreateDirectories = true
        p.allowsMultipleSelection = false
        p.directoryURL = NotesStore.root
        p.prompt = L("Seç", "Choose")
        p.message = L("Notların kaydedileceği klasörü seç", "Choose where notes are saved")
        guard p.runModal() == .OK, let u = p.url else { return }
        UserDefaults.standard.set(u.path, forKey: "notesDir")
        let m = NotesModel.shared
        m.stack = []; m.selected = []; m.searchQuery = nil
        m.refresh()
        let qs = QuickShare.shared
        if qs.running { qs.stop(); qs.start() }
    }
    @objc private func quit() { NSApp.terminate(nil) }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ n: Notification) {
        // Notlarım yalnızca kalem düğmesi / menü / plan://search ile açılır; başka pencereler (Cihazlara Gönder paneli vb.) onu getirmesin.
        for name in [NSWindow.didBecomeKeyNotification, NSWindow.didBecomeMainNotification, NSApplication.didBecomeActiveNotification] {
            NotificationCenter.default.addObserver(forName: name, object: nil, queue: .main) { _ in
                Task { @MainActor in NotesWindow.closeIfNotRequested() }
            }
        }
        NSApp.servicesProvider = ServiceProvider()
        NSUpdateDynamicServices()
        registerShareExtension()
        Task { @MainActor in
            StatusItemController.shared.install()
            FloatingBar.shared.show(focus: false)      // arama çubuğu varsayılan olarak sağ altta sabit açılır
            let failed = QuickCapture.apply()          // küresel kısayollar: Cihazlara Gönder / Notlarıma Kaydet
            if !failed.isEmpty {
                HUD.show(L("Kaydedilemeyen kısayol: ", "Couldn't register: ") + failed.map { $0.title }.joined(separator: ", ")
                         + L(" — simgeye sağ tık → Kısayolları Değiştir", " — right-click the icon → Change Shortcuts"))
            }
        }
        if UserDefaults.standard.bool(forKey: "qsOn") { QuickShare.shared.start() }
    }

    /// Dock/yeniden açma olayı Notlarım'ı kendiliğinden açmasın.
    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool { false }

    /// Pencere kapanınca uygulama çıkmaz; menü çubuğunda çalışmaya devam eder.
    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { false }

    /// Paylaş eklentisini sisteme tanıtır ve etkinleştirmeyi dener (hata olursa sessizce geçer).
    private func registerShareExtension() {
        let appex = Bundle.main.bundleURL.appendingPathComponent("Contents/PlugIns/PlanShare.appex")
        guard FileManager.default.fileExists(atPath: appex.path) else { return }
        // Yalnızca uygulama konumu ya da sürümü değişince çalışır; her açılışta iki süreç başlatılmaz
        // (kullanıcının Sistem Ayarları'nda kapattığı eklenti de kendiliğinden yeniden açılmaz).
        let stamp = appex.path + "|" + ((Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String) ?? "")
        if UserDefaults.standard.string(forKey: "shareExtStamp") == stamp { return }
        DispatchQueue.global(qos: .utility).async {
            for args in [["-a", appex.path], ["-e", "use", "-i", AppInfo.shareExtensionID]] {
                let p = Process()
                p.executableURL = URL(fileURLWithPath: "/usr/bin/pluginkit")
                p.arguments = args
                try? p.run()
                p.waitUntilExit()
            }
            UserDefaults.standard.set(stamp, forKey: "shareExtStamp")
        }
    }

    /// Paylaş eklentisinden gelen plan://add?t=... ve plan://search?q=... adresleri.
    func application(_ application: NSApplication, open urls: [URL]) {
        for u in urls where u.scheme == AppInfo.urlScheme {
            guard let c = URLComponents(url: u, resolvingAgainstBaseURL: false) else { continue }
            if u.host == "search" {
                if let q = c.queryItems?.first(where: { $0.name == "q" })?.value {
                    Task { @MainActor in
                        NotesWindow.show()
                        NotesModel.shared.externalSearch(q)
                    }
                }
                continue
            }
            // Finder Paylaş menüsünden gelen dosyalar: plan://send?f=<yol>&f=<yol> → açık cihaz seçme paneli
            if u.host == "send" {
                let files = (c.queryItems ?? []).filter { $0.name == "f" }.compactMap { $0.value }
                    .map { URL(fileURLWithPath: $0) }
                Task { @MainActor in SharePanel.shared.show(files: files) }
                continue
            }
            guard let t = c.queryItems?.first(where: { $0.name == "t" })?.value else { continue }
            let s = c.queryItems?.first(where: { $0.name == "s" })?.value      // tarayıcının verdiği sayfa başlığı
            // Pencere açmadan, öne gelmeden arka planda kaydeder; yalnızca kısa bir bildirim görünür.
            Task { @MainActor in
                NotesModel.shared.shareAdd(t, subject: s)
                if !NotesWindow.requested { NotesWindow.window?.close() }
            }
        }
    }
}

/// Herhangi bir uygulamada metin seç → sağ tık → Hizmetler → "Notlarıma Kaydet" (Paylaş menüsünün macOS karşılığı).
/// Pencere açmaz; başlık alma ve kısa bildirim Notlarım tarafında yapılır.
final class ServiceProvider: NSObject {
    @objc func saveSelection(_ pboard: NSPasteboard, userData: String, error: AutoreleasingUnsafeMutablePointer<NSString>) {
        let text = pboard.string(forType: .string) ?? ""
        Task { @MainActor in
            NotesModel.shared.shareAdd(text)
            }
    }
}
