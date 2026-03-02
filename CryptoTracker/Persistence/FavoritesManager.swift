// Created by Zhanibek Maratov

import Foundation

final class FavoritesManager: ObservableObject {

    @Published private(set) var favoriteIDs: Set<String> = []

    private let key = "favorite_coin_ids"
    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        loadFavorites()
    }

    func isFavorite(_ coinId: String) -> Bool {
        favoriteIDs.contains(coinId)
    }

    func toggle(_ coinId: String) {
        if favoriteIDs.contains(coinId) {
            favoriteIDs.remove(coinId)
        } else {
            favoriteIDs.insert(coinId)
        }
        saveFavorites()
    }

    private func loadFavorites() {
        if let saved = defaults.array(forKey: key) as? [String] {
            favoriteIDs = Set(saved)
        }
    }

    private func saveFavorites() {
        defaults.set(Array(favoriteIDs), forKey: key)
    }
}
