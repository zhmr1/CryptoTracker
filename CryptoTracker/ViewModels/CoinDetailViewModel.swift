// Created by Zhanibek Maratov

import Foundation

enum ChartTimeRange: String, CaseIterable, Identifiable {
    case day = "24H"
    case week = "7D"
    case month = "30D"
    case year = "1Y"

    var id: String { rawValue }

    var days: Int {
        switch self {
        case .day: return 1
        case .week: return 7
        case .month: return 30
        case .year: return 365
        }
    }
}

@MainActor
final class CoinDetailViewModel: ObservableObject {

    @Published var pricePoints: [PricePoint] = []
    @Published var selectedRange: ChartTimeRange = .week
    @Published var isLoading: Bool = false

    let coin: Coin
    private let service: CoinGeckoServiceProtocol

    init(coin: Coin, service: CoinGeckoServiceProtocol = CoinGeckoService()) {
        self.coin = coin
        self.service = service
    }

    func fetchChart() async {
        isLoading = true
        do {
            let chart = try await service.fetchMarketChart(
                coinId: coin.id,
                days: selectedRange.days
            )
            pricePoints = chart.pricePoints
        } catch {
            pricePoints = []
        }
        isLoading = false
    }

    func changeRange(_ range: ChartTimeRange) async {
        selectedRange = range
        await fetchChart()
    }

    var priceMin: Double {
        pricePoints.map(\.price).min() ?? 0
    }

    var priceMax: Double {
        pricePoints.map(\.price).max() ?? 0
    }
}
