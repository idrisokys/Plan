import SwiftUI
import AppKit

/// .txt dosyasını tüm pencerede gösterir. Alt çubuktaki kalemle düzenlenir, kaydet simgesiyle kaydedilip okumaya dönülür.
/// Okuma görünümünde arama (büyüteç): eşleşmeler işaretlenir, ▲▼ ile gezilir.
struct TxtView: View {
    @EnvironmentObject var m: NotesModel
    @FocusState private var searchFocused: Bool

    var body: some View {
        VStack(spacing: 0) {
            // Üst satır kaldırıldı; yalnızca trafik ışıklarının altında metin kalmasın diye boş şerit
            Color.clear.frame(height: 28)
            Group {
                if m.txtEditing {
                    TxtDraftEditor(draft: m.txtDraftInput, size: m.fontSize)
                } else {
                    ReadTextView(text: m.txtSaved, size: m.fontSize, matches: m.txtMatches, cur: m.txtCur)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            bottomBar
        }
        .ignoresSafeArea(.container, edges: .top)
        .background(NT.bg)
        .onChange(of: m.txtSearching) { on in
            if on { DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) { searchFocused = true } }
        }
        .alert(L("Kaydedilmemiş değişiklikler var", "Unsaved changes"), isPresented: $m.txtAskDiscard) {
            Button(L("Kaydet", "Save")) { m.txtSave() }
            Button(L("Kaydetme", "Discard"), role: .destructive) { m.txtDiscard() }
            Button(L("İptal", "Cancel"), role: .cancel) { }
        } message: {
            Text(L("Değişiklikleri kaydetmek ister misiniz?", "Do you want to save your changes?"))
        }
    }
    
    /// Alt çubuk (küçük): soldan sağa Geri, Düzenle, Ara, Kopyala. Düzenlerken Düzenle yerine Kaydet görünür.
    /// Arama açıkken çubuk arama alanına dönüşür.
    private var bottomBar: some View {
        HStack(spacing: 0) {
            IconBtn(MI.upward, help: L("Geri (⌘[)", "Back (⌘[)"), box: ToolbarMetrics.box) { m.txtBack() }
            if m.txtSearching && !m.txtEditing {
                TextField(L("Metinde ara", "Search in text"), text: $m.txtQuery)
                    .textFieldStyle(.roundedBorder)
                    .frame(minWidth: 70, maxWidth: 160)
                    .focused($searchFocused)
                    .onSubmit { m.txtGo(1) }
                    .padding(.trailing, 6)
                if !m.txtQuery.trimmed.isEmpty {
                    Text(m.txtMatches.isEmpty ? "0" : "\(m.txtCur + 1)/\(m.txtMatches.count)")
                        .font(.system(size: 13, weight: .medium)).foregroundStyle(NT.onSurface)
                        .fixedSize()
                        .padding(.trailing, 4)
                }
                IconBtn(MI.arrowUp, help: L("Önceki", "Previous"), box: ToolbarMetrics.box) { m.txtGo(-1) }
                    .disabled(m.txtMatches.isEmpty)
                IconBtn(MI.arrowDown, help: L("Sonraki", "Next"), box: ToolbarMetrics.box) { m.txtGo(1) }
                    .disabled(m.txtMatches.isEmpty)
                IconBtn(MI.close, help: L("Aramayı kapat", "Close search"), box: ToolbarMetrics.box) { m.txtCloseSearch() }
                Spacer(minLength: 0)
            } else {
                if m.txtEditing {
                    IconBtn(MI.save, tint: NT.primary, help: L("Kaydet (⌘S)", "Save (⌘S)"), box: ToolbarMetrics.box) { m.txtSave() }
                        .keyboardShortcut("s", modifiers: .command)
                        .disabled(m.txtSaving)
                } else {
                    IconBtn(MI.edit, help: L("Düzenle (⌘E)", "Edit (⌘E)"), box: ToolbarMetrics.box) { m.txtStartEdit() }
                    IconBtn(MI.search, help: L("Ara (⌘F)", "Search (⌘F)"), box: ToolbarMetrics.box) { m.txtSearching = true }
                }
                IconBtn(MI.contentCopy, help: L("Kopyala", "Copy"), box: ToolbarMetrics.box) {
                    NSPasteboard.general.clearContents()
                    NSPasteboard.general.setString(m.txtEditing ? m.txtDraft : m.txtSaved, forType: .string)
                    HUD.show(L("Kopyalandı", "Copied"))
                }
                Spacer(minLength: 0)
            }
        }
        .padding(.horizontal, 8)
        .frame(height: 36)
        .frame(maxWidth: .infinity)
        .background(NT.bar)
    }
}

/// Düzenleme alanı: yazılan metin ayrı nesnede, böylece her tuşta yalnızca bu alan yeniden çizilir.
private struct TxtDraftEditor: View {
    @ObservedObject var draft: InputText
    let size: Double
    @FocusState private var focused: Bool

    var body: some View {
        TextEditor(text: $draft.text)
            .font(.system(size: size))
            .foregroundStyle(NT.onSurface)
            .scrollContentBackground(.hidden)
            .padding(12)
            .focused($focused)
            .onAppear { DispatchQueue.main.async { focused = true } }
    }
}

/// Salt okunur, seçilebilir metin; arama eşleşmeleri işaretlenir, geçerli eşleşme görünür yere kaydırılır.
struct ReadTextView: NSViewRepresentable {
    let text: String
    let size: Double
    let matches: [NSRange]
    let cur: Int

    /// Son çizilen durum: metin ya da punto değişmedikçe metin baştan kurulmaz; yalnızca işaretler güncellenir.
    final class Coordinator {
        var text: String?
        var size: Double = 0
        var matches: [NSRange] = []
        var cur = -1
    }
    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeNSView(context: Context) -> NSScrollView {
        let sv = NSTextView.scrollableTextView()
        sv.drawsBackground = false
        if let tv = sv.documentView as? NSTextView {
            tv.isEditable = false
            tv.isSelectable = true
            tv.drawsBackground = false
            tv.textContainerInset = NSSize(width: 12, height: 12)
        }
        return sv
    }

    func updateNSView(_ sv: NSScrollView, context: Context) {
        guard let tv = sv.documentView as? NSTextView, let ts = tv.textStorage else { return }
        let c = context.coordinator
        let textChanged = c.text != text || c.size != size
        if !textChanged && c.matches == matches && c.cur == cur { return }     // değişen yok: hiçbir şey yapma
        if textChanged {
            ts.setAttributedString(NSAttributedString(string: text, attributes: [
                .font: NSFont.systemFont(ofSize: CGFloat(size)),
                .foregroundColor: NT.onSurfaceNS
            ]))
            c.matches = []
        }
        let len = ts.length
        ts.beginEditing()
        for r in c.matches where NSMaxRange(r) <= len { ts.removeAttribute(.backgroundColor, range: r) }
        for (k, r) in matches.enumerated() where NSMaxRange(r) <= len {
            ts.addAttribute(.backgroundColor, value: k == cur ? NT.hiCur : NT.hiAll, range: r)
        }
        ts.endEditing()
        c.text = text; c.size = size; c.matches = matches; c.cur = cur
        if cur >= 0, cur < matches.count, NSMaxRange(matches[cur]) <= len { tv.scrollRangeToVisible(matches[cur]) }
    }
}
