import SwiftUI

struct ContentView: View {
    @StateObject private var progressStore = ProgressStore()
    @StateObject private var storeManager = StoreManager()

    var body: some View {
        TabView {
            NavigationStack {
                ClinicLobbyView(progressStore: progressStore, storeManager: storeManager)
            }
            .tabItem {
                Label(L10n.tr("tab.clinic"), systemImage: "cross.case.fill")
            }

            NavigationStack {
                EncyclopediaView(progressStore: progressStore)
            }
            .tabItem {
                Label(L10n.tr("tab.encyclopedia"), systemImage: "book.pages.fill")
            }

            NavigationStack {
                BrushTimerView(progressStore: progressStore)
            }
            .tabItem {
                Label(L10n.tr("tab.brush"), systemImage: "timer")
            }
        }
        .tint(Color(red: 0.12, green: 0.65, blue: 0.72))
        .onAppear {
            SoundEffectsEngine.shared.isEnabled = progressStore.soundEnabled
        }
    }
}
