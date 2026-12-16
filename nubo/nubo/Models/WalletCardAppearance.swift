import Foundation

/// Card IDs are randomly generated on creation. A stable seed makes the assigned
/// artwork reproducible across screens and launches without another stored field.
nonisolated struct WalletCardAppearance: Equatable {
    let seed: UInt64

    init(cardID: String) {
        var value: UInt64 = 14_695_981_039_346_656_037
        for byte in cardID.utf8 {
            value = (value ^ UInt64(byte)) &* 1_099_511_628_211
        }
        seed = value
    }

    var style: Int { Int(seed % 8) }

    // The random, persisted card ID assigns a category once and keeps it stable.
    var productName: String {
        switch seed % 3 {
        case 0: "Nubo Platinum"
        case 1: "Nubo Black"
        default: "Nubo Infinite"
        }
    }

    func fraction(_ index: Int) -> Double {
        var value = seed &+ UInt64(index) &* 0x9E3779B97F4A7C15
        value = (value ^ (value >> 30)) &* 0xBF58476D1CE4E5B9
        value = (value ^ (value >> 27)) &* 0x94D049BB133111EB
        value ^= value >> 31
        return Double(value % 10_000) / 10_000
    }
}
