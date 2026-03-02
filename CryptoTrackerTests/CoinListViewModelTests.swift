// Created by Zhanibek Maratov

import XCTest
@testable import CryptoTracker

final class MockCoinGeckoService: CoinGeckoServiceProtocol {

    var coinsToReturn: [Coin] = []
    var chartToReturn: CoinMarketChart = CoinMarketChart(prices: [])
    var shouldThrowError = false

    func fetchCoins(page: Int, perPage: Int) async throws -> [Coin] {
        if shouldThrowError { throw NetworkError.invalidResponse }
        return coinsToReturn
    }

    func fetchMarketChart(coinId: String, days: Int) async throws -> CoinMarketChart {
        if shouldThrowError { throw NetworkError.invalidResponse }
        return chartToReturn
    }

    func searchCoins(query: String) async throws -> [Coin] {
        if shouldThrowError { throw NetworkError.invalidResponse }
        let lowercased = query.lowercased()
        return coinsToReturn.filter {
            $0.name.lowercased().contains(lowercased) ||
            $0.symbol.lowercased().contains(lowercased)
        }
    }
}

@MainActor
final class CoinListViewModelTests: XCTestCase {

    private var sut: CoinListViewModel!
    private var mockService: MockCoinGeckoService!

    override func setUp() {
        super.setUp()
        mockService = MockCoinGeckoService()
        sut = CoinListViewModel(service: mockService)
    }

    override func tearDown() {
        sut = nil
        mockService = nil
        super.tearDown()
    }

    // MARK: - Tests

    func testFetchCoins_Success() async {
        mockService.coinsToReturn = Coin.mockList
        await sut.fetchCoins()

        XCTAssertEqual(sut.coins.count, 3)
        XCTAssertEqual(sut.filteredCoins.count, 3)
        XCTAssertEqual(sut.state, .loaded)
    }

    func testFetchCoins_Error() async {
        mockService.shouldThrowError = true
        await sut.fetchCoins()

        XCTAssertTrue(sut.coins.isEmpty)
        if case .error = sut.state {
            // Expected
        } else {
            XCTFail("Expected error state")
        }
    }

    func testFilterCoins_ByName() async {
        mockService.coinsToReturn = Coin.mockList
        await sut.fetchCoins()

        sut.searchText = "Bitcoin"

        // Wait for debounce
        try? await Task.sleep(nanoseconds: 500_000_000)

        XCTAssertEqual(sut.filteredCoins.count, 1)
        XCTAssertEqual(sut.filteredCoins.first?.name, "Bitcoin")
    }

    func testFilterCoins_BySymbol() async {
        mockService.coinsToReturn = Coin.mockList
        await sut.fetchCoins()

        sut.searchText = "eth"

        try? await Task.sleep(nanoseconds: 500_000_000)

        XCTAssertEqual(sut.filteredCoins.count, 1)
        XCTAssertEqual(sut.filteredCoins.first?.symbol, "eth")
    }

    func testFilterCoins_EmptyQuery_ShowsAll() async {
        mockService.coinsToReturn = Coin.mockList
        await sut.fetchCoins()

        sut.searchText = "btc"
        try? await Task.sleep(nanoseconds: 500_000_000)
        XCTAssertEqual(sut.filteredCoins.count, 1)

        sut.searchText = ""
        try? await Task.sleep(nanoseconds: 500_000_000)
        XCTAssertEqual(sut.filteredCoins.count, 3)
    }

    func testLoadNextPage() async {
        mockService.coinsToReturn = Coin.mockList
        await sut.fetchCoins()
        XCTAssertEqual(sut.currentPage, 1)

        await sut.loadNextPage()
        XCTAssertEqual(sut.currentPage, 2)
        XCTAssertEqual(sut.coins.count, 6)
    }
}

// MARK: - Mock Data

extension Coin {
    static let mockList: [Coin] = [
        Coin(
            id: "bitcoin", symbol: "btc", name: "Bitcoin",
            image: "https://example.com/btc.png", currentPrice: 65000,
            marketCap: 1_200_000_000_000, marketCapRank: 1,
            priceChangePercentage24h: 2.5, high24h: 66000, low24h: 64000,
            totalVolume: 30_000_000_000, circulatingSupply: 19_500_000,
            totalSupply: 21_000_000, ath: 73000, athChangePercentage: -10.9,
            athDate: "2024-03-14"
        ),
        Coin(
            id: "ethereum", symbol: "eth", name: "Ethereum",
            image: "https://example.com/eth.png", currentPrice: 3500,
            marketCap: 420_000_000_000, marketCapRank: 2,
            priceChangePercentage24h: -1.2, high24h: 3600, low24h: 3400,
            totalVolume: 15_000_000_000, circulatingSupply: 120_000_000,
            totalSupply: nil, ath: 4800, athChangePercentage: -27.0,
            athDate: "2021-11-10"
        ),
        Coin(
            id: "solana", symbol: "sol", name: "Solana",
            image: "https://example.com/sol.png", currentPrice: 145,
            marketCap: 65_000_000_000, marketCapRank: 5,
            priceChangePercentage24h: 5.3, high24h: 150, low24h: 138,
            totalVolume: 3_000_000_000, circulatingSupply: 440_000_000,
            totalSupply: 580_000_000, ath: 260, athChangePercentage: -44.2,
            athDate: "2021-11-06"
        )
    ]
}
