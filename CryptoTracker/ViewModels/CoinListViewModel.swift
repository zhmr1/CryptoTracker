// Created by Zhanibek Maratov

import Foundation
import Combine

enum LoadingState: Equatable {
    case idle
    case loading
    case loaded
    case error(String)
}

@MainActor
final class CoinListViewModel: ObservableObject {

    @Published var coins: [Coin] = []
    @Published var filteredCoins: [Coin] = []
    @Published var searchText: String = ""
    @Published var state: LoadingState = .idle
    @Published var currentPage: Int = 1

    private let service: CoinGeckoServiceProtocol
    private var cancellables = Set<AnyCancellable>()
    private let perPage = 50

    init(service: CoinGeckoServiceProtocol = CoinGeckoService()) {
        self.service = service
        setupSearchSubscription()
    }

    func fetchCoins() async {
        state = .loading
        do {
            let fetched = try await service.fetchCoins(page: 1, perPage: perPage)
            coins = fetched
            filteredCoins = fetched
            currentPage = 1
            state = .loaded
        } catch {
            state = .error(error.localizedDescription)
        }
    }

    func loadNextPage() async {
        let nextPage = currentPage + 1
        do {
            let newCoins = try await service.fetchCoins(page: nextPage, perPage: perPage)
            guard !newCoins.isEmpty else { return }
            coins.append(contentsOf: newCoins)
            if searchText.isEmpty {
                filteredCoins = coins
            }
            currentPage = nextPage
        } catch {
            // Silently fail on pagination
        }
    }

    func refresh() async {
        await fetchCoins()
    }

    private func setupSearchSubscription() {
        $searchText
            .debounce(for: .milliseconds(300), scheduler: RunLoop.main)
            .removeDuplicates()
            .sink { [weak self] query in
                self?.filterCoins(query: query)
            }
            .store(in: &cancellables)
    }

    private func filterCoins(query: String) {
        if query.isEmpty {
            filteredCoins = coins
        } else {
            let lowercased = query.lowercased()
            filteredCoins = coins.filter {
                $0.name.lowercased().contains(lowercased) ||
                $0.symbol.lowercased().contains(lowercased)
            }
        }
    }
}
