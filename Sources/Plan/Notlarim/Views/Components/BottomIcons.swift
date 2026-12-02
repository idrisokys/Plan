import SwiftUI

/// Alt çubukta soldaki halka düğmesinin sağında duran simgeler. Eşitle, yenile ve tarayıcı seçimi.
struct BottomIcons: View {
    @EnvironmentObject var m: NotesModel

    var body: some View {
        HStack(spacing: 0) {
            if m.searchQuery == nil {
                SyncButton()
                IconBtn(MI.refresh, help: L("Yenile (⌘R)", "Refresh (⌘R)")) { m.refresh() }
                BrowserButton()
            }
        }
    }
}

/// Linklerin hangi tarayıcıda açılacağını gösterir (seçili tarayıcının simgesi); her tıklamada diğerine geçer.
struct BrowserButton: View {
    @EnvironmentObject var m: NotesModel

    var body: some View {
        Button { m.toggleLinkBrowser() } label: {
            Image(nsImage: m.linkBrowser.icon)
                .resizable().interpolation(.high)
                .frame(width: 22, height: 22)
                .frame(width: 34, height: 34)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .help(L("Linkler \(m.linkBrowser.name) ile açılır — \(m.linkBrowser.next.name) için tıkla",
                "Links open in \(m.linkBrowser.name) — click for \(m.linkBrowser.next.name)"))
    }
}
