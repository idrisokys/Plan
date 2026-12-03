import SwiftUI

/// Tek bir yazı alanının metni. Ayrı bir `ObservableObject` olduğu için alana yazarken yalnızca bu nesneyi gözleyen
/// küçük görünüm yeniden hesaplanır; `NotesModel`'i gözleyen liste görünümü etkilenmez.
@MainActor
final class InputText: ObservableObject {
    @Published var text = ""
}
