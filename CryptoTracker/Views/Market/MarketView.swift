
import SwiftUI

struct MarketView: View {

    @EnvironmentObject private var viewModel: CryptoViewModel

    var body: some View {

        NavigationStack {

            VStack(spacing: 16) {

                // Sorting

                Picker("Sort by", selection: $viewModel.sortOption) {
                    ForEach(CoinSortOption.allCases) { option in
                        Text(option.rawValue)
                            .tag(option)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)

                // Main content

                if viewModel.isLoading && viewModel.coins.isEmpty {

                    ProgressView("Loading cryptocurrencies...")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)

                } else if let error = viewModel.errorMessage,
                          viewModel.coins.isEmpty {

                    VStack(spacing: 12) {
                        Image(systemName: "exclamationmark.triangle")
                            .font(.largeTitle)
                            .foregroundStyle(.orange)

                        Text("Unable to load cryptocurrencies")
                            .font(.headline)

                        Text(error)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)

                        Button("Try Again") {
                            Task {
                                await viewModel.fetchCoins()
                            }
                        }
                        .buttonStyle(.borderedProminent)
                    }
                    .padding()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)

                } else {

                    List(viewModel.sortedCoins) { coin in

                        NavigationLink {
                            CoinDetailView(coin: coin)
                        } label: {
                            CoinRowView(coin: coin)
                        }
                        .buttonStyle(.plain)
                    }
                    .listStyle(.plain)
                    .refreshable {
                        await viewModel.fetchCoins()
                    }
                }
            }
            .navigationTitle("CryptoTracker")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        Task {
                            await viewModel.fetchCoins()
                        }
                    } label: {
                        Image(systemName: "arrow.clockwise")
                    }
                    .disabled(viewModel.isLoading)
                }
            }
            .task {
                await viewModel.fetchCoins()
            }
        }
    }
}

// MARK: - Coin Row

struct CoinRowView: View {

    let coin: Coin

    var body: some View {

        HStack(spacing: 12) {

            // Coin logo

            AsyncImage(url: URL(string: coin.image ?? "")) { image in
                image
                    .resizable()
                    .scaledToFit()
            } placeholder: {
                Circle()
                    .fill(Color.gray.opacity(0.2))
                    .overlay {
                        Image(systemName: "bitcoinsign")
                            .foregroundStyle(.secondary)
                    }
            }
            .frame(width: 38, height: 38)

            // Coin information

            VStack(alignment: .leading, spacing: 5) {

                Text(coin.name)
                    .font(.headline)
                    .lineLimit(1)

                Text(coin.symbol.uppercased())
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            // Price and change

            VStack(alignment: .trailing, spacing: 5) {

                if let price = coin.current_price {
                    Text(price, format: .currency(code: "USD"))
                        .font(.subheadline)
                        .fontWeight(.semibold)
                } else {
                    Text("N/A")
                        .font(.subheadline)
                }

                if let change = coin.price_change_percentage_24h {

                    HStack(spacing: 3) {

                        Image(systemName: change >= 0
                              ? "arrow.up.right"
                              : "arrow.down.right")

                        Text("\(change, specifier: "%.2f")%")
                    }
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundStyle(change >= 0 ? .green : .red)

                } else {
                    Text("N/A")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding(.vertical, 5)
    }
}

#Preview {
    MarketView()
        .environmentObject(CryptoViewModel())
        .environmentObject(WatchlistViewModel())
}

