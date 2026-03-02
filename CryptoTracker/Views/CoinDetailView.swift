// Created by Zhanibek Maratov

import SwiftUI
import Charts

struct CoinDetailView: View {

    @StateObject private var viewModel: CoinDetailViewModel
    @EnvironmentObject private var favoritesManager: FavoritesManager

    init(coin: Coin) {
        _viewModel = StateObject(wrappedValue: CoinDetailViewModel(coin: coin))
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                headerSection
                chartSection
                timeRangePicker
                statsSection
            }
            .padding()
        }
        .navigationTitle(viewModel.coin.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                favoriteButton
            }
        }
        .task {
            await viewModel.fetchChart()
        }
    }

    // MARK: - Header

    private var headerSection: some View {
        HStack(spacing: 12) {
            AsyncImage(url: URL(string: viewModel.coin.image)) { image in
                image.resizable()
            } placeholder: {
                Circle().fill(Color.gray.opacity(0.2))
            }
            .frame(width: 48, height: 48)
            .clipShape(Circle())

            VStack(alignment: .leading, spacing: 4) {
                Text(viewModel.coin.currentPrice.asCurrency())
                    .font(.title)
                    .fontWeight(.bold)

                HStack(spacing: 4) {
                    Image(systemName: viewModel.coin.priceChangeIsPositive
                          ? "arrow.up.right" : "arrow.down.right")
                    Text(viewModel.coin.priceChangePercentage24h?.asPercentage() ?? "N/A")
                }
                .font(.subheadline)
                .foregroundStyle(viewModel.coin.priceChangeIsPositive ? .green : .red)
            }

            Spacer()
        }
    }

    // MARK: - Chart

    private var chartSection: some View {
        Group {
            if viewModel.isLoading {
                ProgressView()
                    .frame(height: 200)
            } else if viewModel.pricePoints.isEmpty {
                Text("No chart data available")
                    .foregroundStyle(.secondary)
                    .frame(height: 200)
            } else {
                Chart(viewModel.pricePoints) { point in
                    LineMark(
                        x: .value("Date", point.date),
                        y: .value("Price", point.price)
                    )
                    .foregroundStyle(.orange)

                    AreaMark(
                        x: .value("Date", point.date),
                        y: .value("Price", point.price)
                    )
                    .foregroundStyle(
                        .linearGradient(
                            colors: [.orange.opacity(0.3), .clear],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                }
                .chartYScale(domain: viewModel.priceMin...viewModel.priceMax)
                .frame(height: 200)
            }
        }
    }

    private var timeRangePicker: some View {
        Picker("Time Range", selection: Binding(
            get: { viewModel.selectedRange },
            set: { range in
                Task { await viewModel.changeRange(range) }
            }
        )) {
            ForEach(ChartTimeRange.allCases) { range in
                Text(range.rawValue).tag(range)
            }
        }
        .pickerStyle(.segmented)
    }

    // MARK: - Stats

    private var statsSection: some View {
        LazyVGrid(columns: [
            GridItem(.flexible()),
            GridItem(.flexible())
        ], spacing: 16) {
            statCard(title: "Market Cap", value: viewModel.coin.marketCap?.asCompactCurrency() ?? "N/A")
            statCard(title: "24h Volume", value: viewModel.coin.totalVolume?.asCompactCurrency() ?? "N/A")
            statCard(title: "24h High", value: viewModel.coin.high24h?.asCurrency() ?? "N/A")
            statCard(title: "24h Low", value: viewModel.coin.low24h?.asCurrency() ?? "N/A")
            statCard(title: "Circulating Supply", value: viewModel.coin.circulatingSupply?.asCompactNumber() ?? "N/A")
            statCard(title: "All-Time High", value: viewModel.coin.ath?.asCurrency() ?? "N/A")
        }
    }

    private func statCard(title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(value)
                .font(.subheadline)
                .fontWeight(.semibold)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }

    private var favoriteButton: some View {
        Button {
            favoritesManager.toggle(viewModel.coin.id)
        } label: {
            Image(systemName: favoritesManager.isFavorite(viewModel.coin.id)
                  ? "star.fill" : "star")
                .foregroundStyle(.orange)
        }
    }
}
