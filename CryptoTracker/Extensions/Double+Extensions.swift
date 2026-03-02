// Created by Zhanibek Maratov

import Foundation

extension Double {

    func asCurrency() -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "USD"
        formatter.minimumFractionDigits = 2
        formatter.maximumFractionDigits = self < 1 ? 6 : 2
        return formatter.string(from: NSNumber(value: self)) ?? "$0.00"
    }

    func asCompactCurrency() -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "USD"
        formatter.minimumFractionDigits = 0
        formatter.maximumFractionDigits = 2

        let absValue = abs(self)
        let sign = self < 0 ? "-" : ""

        switch absValue {
        case 1_000_000_000_000...:
            return "\(sign)\(formatter.string(from: NSNumber(value: absValue / 1_000_000_000_000)) ?? "")T"
        case 1_000_000_000...:
            return "\(sign)\(formatter.string(from: NSNumber(value: absValue / 1_000_000_000)) ?? "")B"
        case 1_000_000...:
            return "\(sign)\(formatter.string(from: NSNumber(value: absValue / 1_000_000)) ?? "")M"
        default:
            return asCurrency()
        }
    }

    func asCompactNumber() -> String {
        let absValue = abs(self)
        switch absValue {
        case 1_000_000_000_000...:
            return String(format: "%.2fT", self / 1_000_000_000_000)
        case 1_000_000_000...:
            return String(format: "%.2fB", self / 1_000_000_000)
        case 1_000_000...:
            return String(format: "%.2fM", self / 1_000_000)
        case 1_000...:
            return String(format: "%.2fK", self / 1_000)
        default:
            return String(format: "%.2f", self)
        }
    }

    func asPercentage() -> String {
        String(format: "%.2f%%", self)
    }
}
