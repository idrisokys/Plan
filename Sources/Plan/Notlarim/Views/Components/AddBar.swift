import SwiftUI
import AppKit

/// Android'deki alt ekleme çubuğu: çerçeveli metin alanı; altta düzenleme (halka) düğmesi, ara / temizle / yapıştır.
struct AddBar: View {
    @EnvironmentObject var m: NotesModel
    /// Yazılan metin ayrı nesnede: yalnızca bu çubuk yeniden çizilir, liste etkilenmez.
    @ObservedObject var input: InputText

    var body: some View {
        let canAdd = !input.text.trimmed.isEmpty
        VStack(alignment: .leading, spacing: 4) {
            ZStack(alignment: .topLeading) {
                TextEditor(text: $input.text)
                    .font(.system(size: m.fontSize))
                    .foregroundStyle(NT.onSurface)
                    .scrollContentBackground(.hidden)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .onChange(of: input.text) { new in
                        // Enter gönderir (Shift+Enter yeni satır). Yapıştırma birden fazla karakter ekler, etkilenmez.
                        if new.hasSuffix("\n"), new.count == m.prevLinkCount + 1, !NSEvent.modifierFlags.contains(.shift) {
                            input.text = String(new.dropLast())
                            m.addFromText()
                        }
                        m.prevLinkCount = input.text.count
                    }
            }
            .frame(height: m.editorHeight(for: input.text))
            .overlay(RoundedRectangle(cornerRadius: 4).stroke(NT.outline, lineWidth: 1))

            HStack(spacing: 0) {
                EditModeButton()
                BottomIcons()
                Spacer()
                IconBtn(MI.paste, help: L("Yapıştır", "Paste")) { m.paste() }
                IconBtn(MI.close, help: L("Temizle", "Clear")) { input.text = "" }
                    .disabled(input.text.isEmpty)
                IconBtn(MI.search, help: L("Ara", "Search")) { m.startSearch() }
                    .disabled(!canAdd)
            }
        }
        .padding(8)
        .background(NT.bar)
    }
}

/// Düzenleme (çoklu seçim) moduna geçiren düğme: iç içe iki halka. Mod açıkken vurgu rengiyle çizilir.
struct EditModeButton: View {
    @EnvironmentObject var m: NotesModel

    var body: some View {
        let c = m.editMode ? NT.primary : NT.onSurface
        ZStack {
            Circle().stroke(c, lineWidth: 2).frame(width: 22, height: 22)
            Circle().stroke(c, lineWidth: 2).frame(width: 12, height: 12)
        }
        .frame(width: 34, height: 34)
        .contentShape(Rectangle())
        .help(m.editMode ? L("Düzenlemeyi bitir (⌘E)", "Done editing (⌘E)") : L("Düzenleme modu: satırları seç, sırala (⌘E)", "Edit mode: select and reorder rows (⌘E)"))
        .onTapGesture { m.toggleEdit() }
    }
}
