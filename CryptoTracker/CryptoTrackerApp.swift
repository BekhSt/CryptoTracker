import SwiftUI

@main
struct CryptoTrackerApp: App {

    @StateObject private var cryptoViewModel = CryptoViewModel()
    @StateObject private var watchlistViewModel = WatchlistViewModel()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(cryptoViewModel)
                .environmentObject(watchlistViewModel)
        }
    }
}

