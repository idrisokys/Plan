import SwiftUI
import AppKit
import ObjectiveC

/// Pencereyi her açılışta içerik alanını 350 × 650 yapar ve ekranın sağ kenarına (üste) tutturur.
/// Pencere kullanıcı istemeden (uygulama açılışında) belirmişse kapatır; kapanınca Dock simgesini kaldırır.
struct WindowDock: NSViewRepresentable {
    static let size = NSSize(width: 350, height: 650)

    /// Pencereyi ekranın sağ üst kenarına yapıştırır. Fare imlecinin bulunduğu ekran tercih edilir
    /// (menü çubuğu düğmesi orada tıklandı); her açılışta çağrılır, böylece pencere hep sağda açılır.
    @MainActor
    static func dock(_ w: NSWindow) {
        w.setContentSize(size)
        let mouse = NSEvent.mouseLocation
        let scr = NSScreen.screens.first { $0.frame.contains(mouse) } ?? w.screen ?? NSScreen.main
        guard let vf = scr?.visibleFrame else { return }
        w.setFrameTopLeftPoint(NSPoint(x: vf.maxX - w.frame.width, y: vf.maxY))
    }

    /// Pencere etkin değilken (başka uygulamadan dönüşte) ilk tıklama yalnızca pencereyi etkinleştirip yutuluyordu;
    /// düğmeler için iki tıklama gerekiyordu. İçerik görünümü ilk tıklamayı da kabul eder.
    @MainActor
    private static var firstMouseDone = false
    @MainActor
    static func enableFirstMouse(_ w: NSWindow) {
        guard !firstMouseDone, let cv = w.contentView else { return }
        firstMouseDone = true
        let cls: AnyClass = type(of: cv)
        let sel = #selector(NSView.acceptsFirstMouse(for:))
        let block: @convention(block) (AnyObject, NSEvent?) -> Bool = { _, _ in true }
        class_replaceMethod(cls, sel, imp_implementationWithBlock(block), "c@:@")
    }

    final class DockView: NSView {
        private var done = false
        private var closeObserver: NSObjectProtocol?

        override func viewDidMoveToWindow() {
            super.viewDidMoveToWindow()
            guard !done, let w = window else { return }
            done = true
            NotesWindow.window = w
            closeObserver = NotificationCenter.default.addObserver(
                forName: NSWindow.willCloseNotification, object: w, queue: .main) { _ in
                    Task { @MainActor in NotesWindow.didClose() }
                }
            DispatchQueue.main.async {
                if !NotesWindow.requested { w.close(); return }
                w.isRestorable = false
                w.level = NotesModel.shared.alwaysOnTop ? .floating : .normal   // varsayılan: normal; sağ üstteki raptiyeyle değişir
                w.appearance = NSAppearance(named: .darkAqua)   // Android Notlarım ekranı gibi koyu
                w.backgroundColor = NT.bgNS
                w.titleVisibility = .hidden
                w.title = ""                  // "Notlarım" başlığı gösterilmez
                // Üst satır içeriğin parçası (TitleBarRow): başlık çubuğu saydam, içerik onun altına uzanır
                w.titlebarAppearsTransparent = true
                w.styleMask.insert(.fullSizeContentView)
                w.styleMask.remove(.resizable)      // boyut sabit: 350 × 650
                w.contentMinSize = WindowDock.size
                w.contentMaxSize = WindowDock.size
                WindowDock.dock(w)
                WindowDock.enableFirstMouse(w)
            }
        }

        deinit { if let o = closeObserver { NotificationCenter.default.removeObserver(o) } }
    }

    func makeNSView(context: Context) -> NSView { DockView() }
    func updateNSView(_ nsView: NSView, context: Context) {}
}
