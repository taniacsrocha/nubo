import Foundation

struct WalletCard: Identifiable, Hashable, Sendable {
    let id: String
    let number: String
    let type: String
    let expiry: String
    let cvv: String
    let name: String
    let bank: String
    let status: String
    let isVirtual: Bool
    let address: String
    let city: String
    let state: String
    let zipcode: String
    let country: String

    var lastFourDigits: String {
        String(number.filter(\.isNumber).suffix(4))
    }

    var displayBrand: String {
        CardBrand(rawValue: type.lowercased())?.displayName ?? type.capitalized
    }
}

nonisolated struct CardPreferences: Codable, Equatable, Sendable {
    var onlinePayments = true
    var contactlessPayments = false
    var atmWithdrawals = true
    var isBlocked = false

    static let defaults = CardPreferences()
}
