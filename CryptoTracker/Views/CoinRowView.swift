// Created by Zhanibek Maratov

import SwiftUI

struct CoinRowView: View {

    let coin: Coin
    let isFavorite: Bool

    var body: some View {
        HStack(spacing: 12) {
            rankLabel

            AsyncImage(url: URL(string: coin.image)) { image in
                image.resizable()
            } placeholder: {
                Circle()
                    .fill(Color.gray.opacity(0.2))
            }
            .frame(width: 36, height: 36)
            .clipShape(Circle())

            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 4) {
                    Text(coin.name)
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .lineLimit(1)

                    if isFavorite {
                        Image(systemName: "star.fill")
                            .font(.caption2)
                            .foregroundStyle(.orange)
                    }
                }

                Text(coin.symbol.uppercased())
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 2) {
                Text(coin.currentPrice.asCurrency())
                    .font(.subheadline)
                    .fontWeight(.medium)

                Text(coin.priceChangePercentage24h?.asPercentage() ?? "N/A")
                    .font(.caption)
                    .foregroundStyle(coin.priceChangeIsPositive ? .green : .red)
            }
        }
        .padding(.vertical, 4)
    }

    private var rankLabel: some View {
        Text("\(coin.marketCapRank ?? 0)")
            .font(.caption)
            .foregroundStyle(.secondary)
            .frame(width: 24)
    }
}
