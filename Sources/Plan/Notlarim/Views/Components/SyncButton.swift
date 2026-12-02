import SwiftUI

/// Link klasörünü açık cihazlarla eşitler (⇄). Alt çubukta yenile simgesinin solunda durur.
/// Tuşa basınca açık cihazlar birbirleriyle konuşur: her cihaz kendi .url/.txt dosyalarını karşıdaki kendi adlı klasöre
/// aktarır, karşıdakilerin dosyaları da burada onların adlı klasörüne gelir. Hızlı Paylaş kapalıysa kendiliğinden açılır.
struct SyncButton: View {
    @ObservedObject private var qs = QuickShare.shared

    var body: some View {
        Group {
            if qs.syncing {
                ProgressView().controlSize(.small).frame(width: 34, height: 34)
            } else {
                IconBtn(MI.sync, help: L("Açık cihazlarla eşitle (Link klasörü)", "Sync with open devices (Link folder)")) {
                    qs.ensureRunning()
                    qs.sync(with: qs.devices)
                }
            }
        }
    }
}
