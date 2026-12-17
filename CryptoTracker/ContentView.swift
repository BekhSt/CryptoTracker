import SwiftUI

struct ContentView: View {

    var body: some View {
        TabView {

            MarketView()
                .tabItem {
                    Label(
                        "Market",
                        systemImage: "chart.line.uptrend.xyaxis"
                    )
                }

            WatchlistView()
                .tabItem {
                    Label(
                        "Watchlist",
                        systemImage: "star.fill"
                    )
                }

            ProfileView()
                .tabItem {
                    Label(
                        "Profile",
                        systemImage: "person.crop.circle"
                    )
                }
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(CryptoViewModel())
        .environmentObject(WatchlistViewModel())
}
