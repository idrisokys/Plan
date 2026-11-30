import SwiftUI

/// Düzenleme modunda birden çok öğe seçiliyken alt çubuk: halka düğmesi + simgeler.
struct MultiBar: View {
    @EnvironmentObject var m: NotesModel

    var body: some View {
        HStack(spacing: 0) {
            EditModeButton()
            BottomIcons()
            Spacer()
        }
        .padding(8)
        .background(NT.bar)
    }
}
