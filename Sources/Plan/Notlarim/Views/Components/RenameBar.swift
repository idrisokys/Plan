import SwiftUI
import AppKit

/// Düzenleme modunda tek öğe seçilince alt çubuk: adı değiştirme alanı (Android ile aynı yerleşim).
struct RenameBar: View {
    @EnvironmentObject var m: NotesModel
    /// Yazılan ad ayrı nesnede: yalnızca bu çubuk yeniden çizilir, liste etkilenmez.
    @ObservedObject var input: InputText
    @State private var prevCount = 0

    var body: some View {
        let canSave = !input.text.trimmed.isEmpty
        VStack(alignment: .leading, spacing: 4) {
            ZStack(alignment: .topLeading) {
                TextEditor(text: $input.text)
                    .font(.system(size: m.fontSize))
                    .foregroundStyle(NT.onSurface)
                    .scrollContentBackground(.hidden)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                if input.text.isEmpty {
                    Text(m.renaming?.isDir == true ? L("Klasör adı", "Folder name") : L("Ad", "Name"))
                        .font(.system(size: m.fontSize))
                        .foregroundStyle(NT.onSurfaceVariant)
                        .padding(.horizontal, 17)
                        .padding(.vertical, 14)
                        .allowsHitTesting(false)
                }
            }
            .frame(height: m.editorHeight(for: input.text))
            .overlay(RoundedRectangle(cornerRadius: 4).stroke(NT.outline, lineWidth: 1))
            .onChange(of: input.text) { v in
                // Enter doğrudan kaydeder (Shift+Enter yeni satır). Yapıştırma birden fazla karakter ekler, etkilenmez.
                if v.hasSuffix("\n"), v.count == prevCount + 1, !NSEvent.modifierFlags.contains(.shift) {
                    input.text = String(v.dropLast())
                    prevCount = input.text.count
                    if !input.text.trimmed.isEmpty { m.saveRename() }
                    return
                }
                prevCount = v.count
                // Uzunluk sınırlanır (.url kayıtlarında 20 000; 116'yi aşan kayıt .txt olur)
                if v.count > m.editCap { input.text = String(v.prefix(m.editCap)) }
            }

            HStack(spacing: 0) {
                EditModeButton()
                BottomIcons()
                Spacer()
                // Kaydet simgesi kaldırıldı; ⌘S ve Enter ile kaydetme çalışmaya devam eder.
                Button("") { m.saveRename() }
                    .keyboardShortcut("s", modifiers: .command)
                    .disabled(!canSave)
                    .frame(width: 0, height: 0)
                    .opacity(0)
                    .accessibilityHidden(true)
            }
        }
        .padding(8)
        .background(NT.bar)
    }
}
