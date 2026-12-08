import AppKit

/// Ekranın altında kısa süre görünen küçük bildirim.
@MainActor
enum HUD {
    private static var panel: NSPanel?

    static func show(_ text: String) {
        NSLog("[Plan] bildirim: %@", text)
        panel?.close()
        let pad: CGFloat = 16
        let scrW = (NSScreen.main ?? NSScreen.screens.first)?.visibleFrame.width ?? 800
        let maxW = min(640, scrW - 80)                     // uzun metin kesilmez, alt satıra sarılır
        let label = NSTextField(wrappingLabelWithString: text)
        label.font = .systemFont(ofSize: 14, weight: .medium)
        label.textColor = .white
        label.alignment = .center
        label.preferredMaxLayoutWidth = maxW - pad * 2
        let box = (text as NSString).boundingRect(
            with: NSSize(width: maxW - pad * 2, height: .greatestFiniteMagnitude),
            options: [.usesLineFragmentOrigin, .usesFontLeading],
            attributes: [.font: NSFont.systemFont(ofSize: 14, weight: .medium)])
        label.frame.size = NSSize(width: ceil(box.width) + 24, height: ceil(box.height) + 2)
        let size = NSSize(width: label.frame.width + pad * 2, height: label.frame.height + pad)

        let p = NSPanel(contentRect: NSRect(origin: .zero, size: size),
                        styleMask: [.borderless, .nonactivatingPanel],
                        backing: .buffered, defer: false)
        p.isOpaque = false
        p.backgroundColor = .clear
        p.level = .popUpMenu
        p.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary, .ignoresCycle]
        p.hasShadow = true
        p.hidesOnDeactivate = false                       // uygulama etkin değilken de görünsün
        p.isFloatingPanel = true
        p.ignoresMouseEvents = true
        p.isReleasedWhenClosed = false

        let bg = NSView(frame: NSRect(origin: .zero, size: size))
        bg.wantsLayer = true
        bg.layer?.backgroundColor = NSColor.black.withAlphaComponent(0.82).cgColor
        bg.layer?.cornerRadius = 10
        label.frame.origin = NSPoint(x: pad, y: pad / 2)
        bg.addSubview(label)
        p.contentView = bg

        if let scr = NSScreen.main ?? NSScreen.screens.first {
            p.setFrameOrigin(NSPoint(x: scr.visibleFrame.midX - size.width / 2, y: scr.visibleFrame.minY + 80))
        }
        p.orderFrontRegardless()
        panel = p
        DispatchQueue.main.asyncAfter(deadline: .now() + (text.count > 40 ? 3.5 : 2)) { [weak p] in p?.close() }
    }
}
