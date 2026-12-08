import AppKit

/// Linklerin açılacağı tarayıcı. Alt çubuktaki tarayıcı simgesine her tıklamada diğerine geçer.
enum LinkBrowser: String, CaseIterable {
    case safari, quetta

    var name: String { self == .safari ? "Safari" : "Quetta" }
    var next: LinkBrowser { self == .safari ? .quetta : .safari }

    /// Uygulamanın yeri. Safari paket kimliğiyle, Quetta adıyla (Quetta.app) aranır.
    var appURL: URL? {
        switch self {
        case .safari:
            return NSWorkspace.shared.urlForApplication(withBundleIdentifier: "com.apple.Safari")
        case .quetta:
            let fm = FileManager.default
            let dirs = ["/Applications", NSHomeDirectory() + "/Applications"]
            for d in dirs {
                let p = d + "/Quetta.app"
                if fm.fileExists(atPath: p) { return URL(fileURLWithPath: p) }
            }
            if let p = NSWorkspace.shared.fullPath(forApplication: "Quetta") { return URL(fileURLWithPath: p) }
            return nil
        }
    }

    /// Tarayıcının gerçek uygulama simgesi (kurulu değilse genel bir simge).
    var icon: NSImage {
        if let u = appURL { return NSWorkspace.shared.icon(forFile: u.path) }
        return NSWorkspace.shared.icon(for: .application)
    }
}

extension NotesModel {
    /// Simgeye tıklayınca diğer tarayıcıya geçer; diğeri kurulu değilse geçmez.
    func toggleLinkBrowser() {
        let n = linkBrowser.next
        guard n.appURL != nil else {
            HUD.show(L("\(n.name) kurulu değil", "\(n.name) isn't installed"))
            return
        }
        linkBrowser = n
        HUD.show(L("Linkler \(n.name) ile açılacak", "Links will open in \(n.name)"))
    }

    /// Linki seçili tarayıcıda açar; tarayıcı bulunamazsa sistemin varsayılan tarayıcısına düşer.
    @discardableResult
    func openLink(_ url: URL) -> Bool {
        guard let app = linkBrowser.appURL else { return NSWorkspace.shared.open(url) }
        let cfg = NSWorkspace.OpenConfiguration()
        cfg.activates = true
        NSWorkspace.shared.open([url], withApplicationAt: app, configuration: cfg) { _, err in
            if err != nil {
                Task { @MainActor in HUD.show(L("Link açılamadı", "Couldn't open the link")) }
            }
        }
        return true
    }
}
