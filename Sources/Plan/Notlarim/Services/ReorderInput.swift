import AppKit

/// Sıra değiştirme için ↑ / ↓ ok tuşlarını dinler (bir kez kurulur). Fare tekerleği ile sıralama kaldırıldı.
@MainActor
final class ReorderInput {
    private weak var model: NotesModel?
    private var monitors: [Any] = []

    init(model: NotesModel) { self.model = model }

    func install() {
        guard monitors.isEmpty else { return }
        if let k = NSEvent.addLocalMonitorForEvents(matching: .keyDown, handler: { [weak self] ev in
            guard let self = self else { return ev }
            return self.handleKey(ev) ? nil : ev
        }) { monitors.append(k) }
    }

    private func handleKey(_ ev: NSEvent) -> Bool {
        guard let model = model, model.reorderActive else { return false }
        // Bir metin alanı odaktaysa ok tuşları imleci taşır
        if NSApp.keyWindow?.firstResponder is NSTextView { return false }
        if !ev.modifierFlags.intersection([.command, .option, .control, .shift]).isEmpty { return false }
        switch ev.keyCode {
        case 126: model.moveSelected(-1); return true   // ↑
        case 125: model.moveSelected(1); return true    // ↓
        default: return false
        }
    }
}
