// Created by Zhanibek Maratov

import SwiftUI

struct FavoritesView: View {

    @StateObject private var viewModel = CoinListViewModel()
    @EnvironmentObject private var favoritesManager: FavoritesManager

    private var favoriteCoins: [Coin] {
        viewModel.coins.filter { favoritesManager.isFavorite($0.id) }
    }

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.state == .loading || viewModel.state == .idle {
                    ProgressView("Loading...")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if favoriteCoins.isEmpty {
                    emptyState
                } else {
                    List(favoriteCoins) { coin in
                        NavigationLink(value: coin) {
                            CoinRowView(
                                coin: coin,
                                isFavorite: true
                            )
                        }
                        .swipeActions(edge: .trailing) {
                            Button(role: .destructive) {
                                favoritesManager.toggle(coin.id)
                            } label: {
                                Label("Remove", systemImage: "star.slash")
                            }
                        }
                    }
                    .listStyle(.plain)
                    .navigationDestination(for: Coin.self) { coin in
                        CoinDetailView(coin: coin)
                    }
                }
            }
            .navigationTitle("Favorites")
        }
        .task {
            if viewModel.state == .idle {
                await viewModel.fetchCoins()
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 12) {
            Image(systemName: "star")
                .font(.system(size: 48))
                .foregroundStyle(.secondary)
            Text("No Favorites Yet")
                .font(.headline)
            Text("Tap the star icon on any coin to add it here.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding()
    }
}
