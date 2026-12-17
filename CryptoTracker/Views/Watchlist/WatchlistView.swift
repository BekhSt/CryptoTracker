import SwiftUI

struct WatchlistView: View {

    @EnvironmentObject private var viewModel: WatchlistViewModel

    var body: some View {

        NavigationStack {

            Group {

                if viewModel.favoriteCoinIDs.isEmpty {

                    ContentUnavailableView(
                        "Your Watchlist is Empty",
                        systemImage: "star",
                        description: Text(
                            "Add cryptocurrencies to your watchlist to monitor their prices."
                        )
                    )

                } else if viewModel.isLoading &&
                            viewModel.coins.isEmpty {

                    ProgressView("Loading cryptocurrencies...")

                } else if let error = viewModel.errorMessage,
                          viewModel.coins.isEmpty {

                    VStack(spacing: 12) {

                        ContentUnavailableView(
                            "Unable to load cryptocurrencies",
                            systemImage: "exclamationmark.triangle",
                            description: Text(error)
                        )

                        Button("Try Again") {
                            Task {
                                await viewModel.fetchFavorites()
                            }
                        }
                        .buttonStyle(.borderedProminent)
                    }

                } else if viewModel.coins.isEmpty {

                    ContentUnavailableView(
                        "Coins Unavailable",
                        systemImage: "chart.line.downtrend.xyaxis",
                        description: Text(
                            "No data is available for your saved cryptocurrencies."
                        )
                    )

                } else {

                    List(viewModel.coins) { coin in

                        NavigationLink {

                            CoinDetailView(coin: coin)

                        } label: {

                            CoinRowView(coin: coin)
                        }
                        .buttonStyle(.plain)
                        .swipeActions(edge: .trailing) {

                            Button(role: .destructive) {

                                viewModel.toggleFavorite(coin)

                            } label: {

                                Label(
                                    "Remove",
                                    systemImage: "trash"
                                )
                            }
                        }
                    }
                    .listStyle(.plain)
                    .refreshable {
                        await viewModel.fetchFavorites()
                    }
                }
            }
            .safeAreaInset(edge: .bottom) {
                VStack(spacing: 4) {
                    if viewModel.isLoading {
                        ProgressView("Updating prices...")
                    } else if let updated = viewModel.lastUpdated {
                        Text(
                            "Last updated: \(updated.formatted(date: .omitted, time: .standard))"
                        )
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    }

                    if let error = viewModel.errorMessage {
                        Text(error)
                            .font(.caption)
                            .foregroundStyle(.red)
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(8)
                .background(.regularMaterial)
            }
            .navigationTitle("Watchlist")
            .toolbar {

                ToolbarItem(placement: .topBarTrailing) {

                    Button {

                        Task {
                            await viewModel.fetchFavorites()
                        }

                    } label: {

                        Image(systemName: "arrow.clockwise")
                    }
                    .disabled(
                        viewModel.isLoading ||
                        viewModel.favoriteCoinIDs.isEmpty
                    )
                }
            }
            .task {
                await viewModel.fetchFavorites()
            }
        }
    }
}

#Preview {
    WatchlistView()
        .environmentObject(WatchlistViewModel())
}

