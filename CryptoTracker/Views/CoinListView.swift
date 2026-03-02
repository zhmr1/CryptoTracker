// Created by Zhanibek Maratov

import SwiftUI

struct CoinListView: View {

    @StateObject private var viewModel = CoinListViewModel()
    @EnvironmentObject private var favoritesManager: FavoritesManager

    var body: some View {
        NavigationStack {
            Group {
                switch viewModel.state {
                case .idle, .loading:
                    ProgressView("Loading coins...")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)

                case .error(let message):
                    errorView(message: message)

                case .loaded:
                    coinList
                }
            }
            .navigationTitle("Market")
            .searchable(
                text: $viewModel.searchText,
                prompt: "Search coins..."
            )
            .refreshable {
                await viewModel.refresh()
            }
        }
        .task {
            if viewModel.state == .idle {
                await viewModel.fetchCoins()
            }
        }
    }

    private var coinList: some View {
        List {
            ForEach(viewModel.filteredCoins) { coin in
                NavigationLink(value: coin) {
                    CoinRowView(
                        coin: coin,
                        isFavorite: favoritesManager.isFavorite(coin.id)
                    )
                }
            }

            if viewModel.searchText.isEmpty {
                loadMoreButton
            }
        }
        .listStyle(.plain)
        .navigationDestination(for: Coin.self) { coin in
            CoinDetailView(coin: coin)
        }
    }

    private var loadMoreButton: some View {
        Button {
            Task {
                await viewModel.loadNextPage()
            }
        } label: {
            HStack {
                Spacer()
                Text("Load More")
                    .foregroundStyle(.orange)
                Spacer()
            }
        }
    }

    private func errorView(message: String) -> some View {
        VStack(spacing: 16) {
            Image(systemName: "exclamationmark.triangle")
                .font(.largeTitle)
                .foregroundStyle(.secondary)
            Text(message)
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
            Button("Retry") {
                Task { await viewModel.fetchCoins() }
            }
            .buttonStyle(.borderedProminent)
            .tint(.orange)
        }
        .padding()
    }
}
