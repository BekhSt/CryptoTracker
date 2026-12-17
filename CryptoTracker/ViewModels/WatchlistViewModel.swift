import Foundation
import Combine

@MainActor
final class WatchlistViewModel: ObservableObject {

    @Published private(set) var favoriteCoinIDs: Set<String> = []
    @Published private(set) var coins: [Coin] = []
    @Published private(set) var isLoading = false
    @Published private(set) var errorMessage: String?
    @Published private(set) var lastUpdated: Date?

    private let storageKey = "favoriteCoinIDs"
    private let service = CoinGeckoService()

    // MARK: - Initialization

    init() {
        loadFavorites()
    }

    // MARK: - Check Favorite

    func isFavorite(_ coin: Coin) -> Bool {
        favoriteCoinIDs.contains(coin.id)
    }

    // MARK: - Toggle Favorite

    func toggleFavorite(_ coin: Coin) {

        if favoriteCoinIDs.contains(coin.id) {

            favoriteCoinIDs.remove(coin.id)

            coins.removeAll {
                $0.id == coin.id
            }

        } else {

            favoriteCoinIDs.insert(coin.id)

            if !coins.contains(where: { $0.id == coin.id }) {
                coins.append(coin)
            }
        }

        saveFavorites()
    }

    // MARK: - Fetch Favorite Coins

    func fetchFavorites() async {

        guard !isLoading else {
            return
        }

        guard !favoriteCoinIDs.isEmpty else {
            coins = []
            errorMessage = nil
            return
        }

        isLoading = true
        errorMessage = nil

        defer {
            isLoading = false
        }

        let requestedIDs = favoriteCoinIDs

        do {
            let result = try await service.fetchFavoriteCoins(
                ids: Array(requestedIDs)
            )

            let newlyAddedCoins = coins.filter {
                favoriteCoinIDs.contains($0.id) &&
                !requestedIDs.contains($0.id)
            }

            coins = result.filter {
                favoriteCoinIDs.contains($0.id)
            } + newlyAddedCoins
            
            lastUpdated = Date()

            print("Watchlist updated: \(Date())")

            for coin in coins {
                print("\(coin.name): \(coin.current_price ?? 0)")
            }

        } catch {
            if !Task.isCancelled {
                errorMessage = error.localizedDescription
                print("Watchlist error: \(error)")
            }
        }
    }

    // MARK: - Local Storage

    private func saveFavorites() {

        UserDefaults.standard.set(
            Array(favoriteCoinIDs),
            forKey: storageKey
        )
    }

    private func loadFavorites() {

        let savedIDs = UserDefaults.standard.stringArray(
            forKey: storageKey
        ) ?? []

        favoriteCoinIDs = Set(savedIDs)
    }
}
