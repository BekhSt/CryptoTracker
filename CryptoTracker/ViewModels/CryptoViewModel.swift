import Foundation
import Combine

enum CoinSortOption: String, CaseIterable, Identifiable {
    case marketCap = "Market Cap"
    case price = "Price"
    case change24h = "24h Change"

    var id: String { rawValue }
}

@MainActor
final class CryptoViewModel: ObservableObject {

    // MARK: - Properties

    @Published private(set) var coins: [Coin] = []

    @Published private(set) var isLoading = false

    @Published private(set) var errorMessage: String?

    @Published var sortOption: CoinSortOption = .marketCap

    private let service = CoinGeckoService()

    // MARK: - Sorted Coins

    var sortedCoins: [Coin] {

        switch sortOption {

        case .marketCap:
            return coins

        case .price:
            return coins.sorted {
                ($0.current_price ?? 0) >
                ($1.current_price ?? 0)
            }

        case .change24h:
            return coins.sorted {
                ($0.price_change_percentage_24h ?? -Double.infinity) >
                ($1.price_change_percentage_24h ?? -Double.infinity)
            }
        }
    }

    // MARK: - Fetch Coins

    func fetchCoins() async {

        isLoading = true
        errorMessage = nil

        defer {
            isLoading = false
        }

        do {
            coins = try await service.fetchCoins()

        } catch {
            errorMessage = error.localizedDescription
            print("Error loading coins: \(error)")
        }
    }
}
