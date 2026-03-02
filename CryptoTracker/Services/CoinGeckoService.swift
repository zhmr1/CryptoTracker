// Created by Zhanibek Maratov

import Foundation

protocol CoinGeckoServiceProtocol {
    func fetchCoins(page: Int, perPage: Int) async throws -> [Coin]
    func fetchMarketChart(coinId: String, days: Int) async throws -> CoinMarketChart
    func searchCoins(query: String) async throws -> [Coin]
}

final class CoinGeckoService: CoinGeckoServiceProtocol {

    private let networkManager: NetworkManagerProtocol
    private let baseURL = "https://api.coingecko.com/api/v3"

    init(networkManager: NetworkManagerProtocol = NetworkManager.shared) {
        self.networkManager = networkManager
    }

    func fetchCoins(page: Int = 1, perPage: Int = 50) async throws -> [Coin] {
        guard let url = URL(
            string: "\(baseURL)/coins/markets?vs_currency=usd&order=market_cap_desc&per_page=\(perPage)&page=\(page)&sparkline=false"
        ) else {
            throw NetworkError.invalidURL
        }
        return try await networkManager.fetch(url: url)
    }

    func fetchMarketChart(coinId: String, days: Int = 7) async throws -> CoinMarketChart {
        guard let url = URL(
            string: "\(baseURL)/coins/\(coinId)/market_chart?vs_currency=usd&days=\(days)"
        ) else {
            throw NetworkError.invalidURL
        }
        return try await networkManager.fetch(url: url)
    }

    func searchCoins(query: String) async throws -> [Coin] {
        let allCoins = try await fetchCoins(page: 1, perPage: 250)
        let lowercasedQuery = query.lowercased()
        return allCoins.filter {
            $0.name.lowercased().contains(lowercasedQuery) ||
            $0.symbol.lowercased().contains(lowercasedQuery)
        }
    }
}
