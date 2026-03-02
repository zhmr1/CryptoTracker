// Created by Zhanibek Maratov

import Foundation

struct Coin: Identifiable, Codable, Hashable {
    let id: String
    let symbol: String
    let name: String
    let image: String
    let currentPrice: Double
    let marketCap: Double?
    let marketCapRank: Int?
    let priceChangePercentage24h: Double?
    let high24h: Double?
    let low24h: Double?
    let totalVolume: Double?
    let circulatingSupply: Double?
    let totalSupply: Double?
    let ath: Double?
    let athChangePercentage: Double?
    let athDate: String?

    var priceChangeIsPositive: Bool {
        (priceChangePercentage24h ?? 0) >= 0
    }
}

struct CoinMarketChart: Codable {
    let prices: [[Double]]

    var pricePoints: [PricePoint] {
        prices.compactMap { entry in
            guard entry.count == 2 else { return nil }
            return PricePoint(
                date: Date(timeIntervalSince1970: entry[0] / 1000),
                price: entry[1]
            )
        }
    }
}

struct PricePoint: Identifiable {
    let id = UUID()
    let date: Date
    let price: Double
}
