import SwiftUI
import Charts

struct CoinDetailView: View {

    let coin: Coin

    @StateObject private var viewModel = CoinDetailViewModel()
    @EnvironmentObject private var watchlistViewModel: WatchlistViewModel

    var body: some View {

        ScrollView {

            VStack(alignment: .leading, spacing: 24) {

                // MARK: - Coin Header

                HStack(spacing: 12) {

                    AsyncImage(url: URL(string: coin.image ?? "")) { image in
                        image
                            .resizable()
                            .scaledToFit()
                    } placeholder: {
                        Circle()
                            .fill(Color.gray.opacity(0.2))
                    }
                    .frame(width: 52, height: 52)

                    VStack(alignment: .leading, spacing: 4) {

                        Text(coin.name)
                            .font(.title2)
                            .fontWeight(.bold)

                        Text(coin.symbol.uppercased())
                            .foregroundStyle(.secondary)
                    }
                }

                // MARK: - Current Price

                VStack(alignment: .leading, spacing: 8) {

                    Text("Current Price")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)

                    if let price = coin.current_price {
                        Text(price, format: .currency(code: "USD"))
                            .font(.system(size: 32, weight: .bold))
                    } else {
                        Text("N/A")
                            .font(.system(size: 32, weight: .bold))
                    }

                    if let change = coin.price_change_percentage_24h {

                        HStack(spacing: 5) {

                            Image(systemName: change >= 0
                                  ? "arrow.up.right"
                                  : "arrow.down.right")

                            Text("\(change, specifier: "%.2f")%")
                        }
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundStyle(change >= 0 ? .green : .red)

                        Text("24-hour price change")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }

                Divider()

                // MARK: - Price Chart

                VStack(alignment: .leading, spacing: 16) {

                    Text("Price Chart")
                        .font(.title3)
                        .fontWeight(.bold)

                    // Period selector

                    HStack(spacing: 0) {

                        ForEach(ChartPeriod.allCases) { period in

                            Button {
                                Task {
                                    await viewModel.changePeriod(period)
                                }
                            } label: {

                                Text(period.rawValue)
                                    .font(.caption)
                                    .fontWeight(.semibold)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 10)
                                    .background(
                                        viewModel.selectedPeriod == period
                                        ? Color.accentColor
                                        : Color.clear
                                    )
                                    .foregroundStyle(
                                        viewModel.selectedPeriod == period
                                        ? Color.white
                                        : Color.primary
                                    )
                                    .clipShape(RoundedRectangle(cornerRadius: 8))
                            }
                            .buttonStyle(.plain)
                            .disabled(viewModel.isLoading)
                        }
                    }
                    .padding(4)
                    .background(Color.gray.opacity(0.12))
                    .clipShape(RoundedRectangle(cornerRadius: 12))

                    // Chart content

                    if viewModel.isLoading {

                        ProgressView("Loading price history...")
                            .frame(maxWidth: .infinity)
                            .frame(height: 220)

                    } else if let error = viewModel.errorMessage {

                        ContentUnavailableView(
                            "Unable to load chart",
                            systemImage: "chart.line.downtrend.xyaxis",
                            description: Text(error)
                        )
                        .frame(height: 220)

                    } else if viewModel.priceHistory.isEmpty {

                        ContentUnavailableView(
                            "No price history",
                            systemImage: "chart.xyaxis.line"
                        )
                        .frame(height: 220)

                    } else {

                        Chart(viewModel.priceHistory) { point in

                            AreaMark(
                                x: .value("Date", point.date),
                                y: .value("Price", point.price)
                            )
                            .foregroundStyle(
                                .green.opacity(0.12)
                            )

                            LineMark(
                                x: .value("Date", point.date),
                                y: .value("Price", point.price)
                            )
                            .foregroundStyle(.green)
                            .lineStyle(
                                StrokeStyle(lineWidth: 2.5)
                            )
                        }
                        .chartYScale(domain: .automatic(includesZero: false))
                        .chartXAxis {
                            AxisMarks(values: .automatic(desiredCount: 4)) {
                                AxisValueLabel(format: .dateTime.month(.abbreviated).day())
                            }
                        }
                        .frame(height: 220)
                    }
                }

                Divider()

                // MARK: - Price Statistics

                VStack(alignment: .leading, spacing: 16) {

                    Text("Price Statistics")
                        .font(.title3)
                        .fontWeight(.bold)

                    HStack(spacing: 12) {

                        statisticCard(
                            title: "Lowest Price",
                            value: viewModel.minimumPrice,
                            color: .red
                        )

                        statisticCard(
                            title: "Highest Price",
                            value: viewModel.maximumPrice,
                            color: .green
                        )
                    }

                    if let volume = coin.total_volume {

                        HStack {
                            Text("24h Trading Volume")
                                .foregroundStyle(.secondary)

                            Spacer()

                            Text(volume, format: .currency(code: "USD"))
                                .fontWeight(.semibold)
                        }
                        .font(.subheadline)
                        .padding(.vertical, 8)
                    }
                }
            }
            .padding()
        }
        .navigationTitle(coin.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    watchlistViewModel.toggleFavorite(coin)
                } label: {
                    Image(
                        systemName: watchlistViewModel.isFavorite(coin)
                        ? "star.fill"
                        : "star"
                    )
                    .foregroundStyle(
                        watchlistViewModel.isFavorite(coin)
                        ? Color.yellow
                        : Color.primary
                    )
                }
                .accessibilityLabel(
                    watchlistViewModel.isFavorite(coin)
                    ? "Remove from Watchlist"
                    : "Add to Watchlist"
                )
            }
        }
        .task {
            await viewModel.fetchHistory(coinID: coin.id)
        }

    }

    // MARK: - Statistics Card

    private func statisticCard(
        title: String,
        value: Double?,
        color: Color
    ) -> some View {

        VStack(alignment: .leading, spacing: 8) {

            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)

            if let value = value {

                Text(value, format: .currency(code: "USD"))
                    .font(.headline)
                    .foregroundStyle(color)
                    .minimumScaleFactor(0.7)
                    .lineLimit(1)

            } else {

                Text("N/A")
                    .font(.headline)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color.gray.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

#Preview {
    NavigationStack {
        CoinDetailView(
            coin: Coin(
                id: "bitcoin",
                symbol: "btc",
                name: "Bitcoin",
                image: nil,
                current_price: 95000,
                total_volume: 25000000000,
                price_change_percentage_24h: 2.5,
                market_cap_rank: 1
            )
        )
    }
    .environmentObject(WatchlistViewModel())
}

