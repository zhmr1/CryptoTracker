// Created by Zhanibek Maratov

import SwiftUI

@main
struct CryptoTrackerApp: App {
    @StateObject private var favoritesManager = FavoritesManager()

    var body: some Scene {
        WindowGroup {
            TabView {
                CoinListView()
                    .tabItem {
                        Label("Market", systemImage: "chart.line.uptrend.xyaxis")
                    }

                FavoritesView()
                    .tabItem {
                        Label("Favorites", systemImage: "star.fill")
                    }
            }
            .environmentObject(favoritesManager)
            .tint(.orange)
        }
    }
}
