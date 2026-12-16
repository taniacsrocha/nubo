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
    var creditLimitCents: Int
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

struct WalletCardConfirmation: Identifiable, Hashable, Sendable {
    let card: WalletCard
    let id: String
    let bank: String
    let holderName: String
    let brand: String
    let number: String
    let expiry: String
    let isVirtual: Bool

    init(card: WalletCard, fullNumber: String) {
        self.card = card
        id = card.id
        bank = card.bank
        holderName = card.name
        brand = card.type
        let digits = fullNumber.filter(\.isNumber)
        number = stride(from: 0, to: digits.count, by: 4)
            .map { String(digits.dropFirst($0).prefix(4)) }
            .joined(separator: " ")
        expiry = card.expiry
        isVirtual = card.isVirtual
    }
}

nonisolated struct CardPreferences: Codable, Equatable, Sendable {
    var onlinePayments = true
    var contactlessPayments = false
    var atmWithdrawals = true
    var isBlocked = false

    static let defaults = CardPreferences()
}
