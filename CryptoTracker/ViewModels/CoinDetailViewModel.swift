
import Foundation
import Combine

@MainActor
final class CoinDetailViewModel: ObservableObject {

    @Published private(set) var priceHistory: [PricePoint] = []

    @Published private(set) var isLoading = false

    @Published private(set) var errorMessage: String?

    @Published var selectedPeriod: ChartPeriod = .week

    private let service = CoinGeckoService()

    private var currentCoinID: String?

    var minimumPrice: Double? {
        priceHistory.map(\.price).min()
    }

    var maximumPrice: Double? {
        priceHistory.map(\.price).max()
    }

    func fetchHistory(
        coinID: String,
        period: ChartPeriod? = nil
    ) async {

        currentCoinID = coinID

        let periodToLoad = period ?? selectedPeriod

        isLoading = true
        errorMessage = nil
        priceHistory = []

        defer {
            isLoading = false
        }

        do {

            let history = try await service.fetchPriceHistory(
                coinID: coinID,
                days: periodToLoad.days
            )

            priceHistory = history

        } catch {

            errorMessage = error.localizedDescription

            print("Price history error: \(error)")
        }
    }

    func changePeriod(_ period: ChartPeriod) async {

        selectedPeriod = period

        guard let coinID = currentCoinID else {
            return
        }

        await fetchHistory(
            coinID: coinID,
            period: period
        )
    }
}

