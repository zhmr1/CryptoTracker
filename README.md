# CryptoTracker

A cryptocurrency price tracking app built with SwiftUI, Combine, and the CoinGecko API.

## Features

- **Live Market Data** — Browse top cryptocurrencies ranked by market cap with real-time prices
- **Search** — Filter coins by name or ticker symbol with debounced search
- **Price Charts** — Interactive price charts with 24H / 7D / 30D / 1Y time ranges using Swift Charts
- **Favorites** — Persist favorite coins locally with UserDefaults
- **Pagination** — Load more coins as you scroll
- **Pull to Refresh** — Refresh market data with a swipe gesture
- **Detail View** — Comprehensive coin stats including market cap, volume, ATH, and supply data

## Architecture

**MVVM** (Model-View-ViewModel) with protocol-based dependency injection for testability.

```
CryptoTracker/
├── App/                  # App entry point
├── Models/               # Data models (Coin, PricePoint)
├── Services/             # Network layer & CoinGecko API service
├── ViewModels/           # Business logic (CoinListViewModel, CoinDetailViewModel)
├── Views/                # SwiftUI views
├── Persistence/          # FavoritesManager (UserDefaults)
└── Extensions/           # Double formatting helpers
```

## Tech Stack

- **UI:** SwiftUI, Swift Charts
- **Reactive:** Combine (search debounce, published properties)
- **Networking:** URLSession with async/await
- **Persistence:** UserDefaults
- **Architecture:** MVVM
- **Testing:** XCTest with mock services
- **Minimum Target:** iOS 16.0

## API

This app uses the free [CoinGecko API](https://www.coingecko.com/en/api) — no API key required.

## Getting Started

1. Clone the repository
2. Open `CryptoTracker.xcodeproj` in Xcode 15+
3. Build and run on a simulator or device (iOS 16+)

## Tests

Unit tests cover:
- `CoinListViewModel` — fetching, pagination, search filtering, error handling
- `FavoritesManager` — toggle, persistence, edge cases

Run tests with `Cmd + U` in Xcode.

## Screenshots

*Coming soon*

## License

MIT
