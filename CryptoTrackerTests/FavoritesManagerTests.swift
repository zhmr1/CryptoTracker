// Created by Zhanibek Maratov

import XCTest
@testable import CryptoTracker

final class FavoritesManagerTests: XCTestCase {

    private var sut: FavoritesManager!
    private var testDefaults: UserDefaults!

    override func setUp() {
        super.setUp()
        testDefaults = UserDefaults(suiteName: "TestFavorites")
        testDefaults.removePersistentDomain(forName: "TestFavorites")
        sut = FavoritesManager(defaults: testDefaults)
    }

    override func tearDown() {
        testDefaults.removePersistentDomain(forName: "TestFavorites")
        testDefaults = nil
        sut = nil
        super.tearDown()
    }

    func testInitialState_isEmpty() {
        XCTAssertTrue(sut.favoriteIDs.isEmpty)
    }

    func testToggle_addsFavorite() {
        sut.toggle("bitcoin")
        XCTAssertTrue(sut.isFavorite("bitcoin"))
        XCTAssertEqual(sut.favoriteIDs.count, 1)
    }

    func testToggle_removesFavorite() {
        sut.toggle("bitcoin")
        XCTAssertTrue(sut.isFavorite("bitcoin"))

        sut.toggle("bitcoin")
        XCTAssertFalse(sut.isFavorite("bitcoin"))
        XCTAssertTrue(sut.favoriteIDs.isEmpty)
    }

    func testMultipleFavorites() {
        sut.toggle("bitcoin")
        sut.toggle("ethereum")
        sut.toggle("solana")

        XCTAssertEqual(sut.favoriteIDs.count, 3)
        XCTAssertTrue(sut.isFavorite("bitcoin"))
        XCTAssertTrue(sut.isFavorite("ethereum"))
        XCTAssertTrue(sut.isFavorite("solana"))
    }

    func testPersistence() {
        sut.toggle("bitcoin")
        sut.toggle("ethereum")

        let newManager = FavoritesManager(defaults: testDefaults)
        XCTAssertTrue(newManager.isFavorite("bitcoin"))
        XCTAssertTrue(newManager.isFavorite("ethereum"))
        XCTAssertEqual(newManager.favoriteIDs.count, 2)
    }

    func testIsFavorite_returnsFalseForUnknown() {
        XCTAssertFalse(sut.isFavorite("unknown_coin"))
    }
}
