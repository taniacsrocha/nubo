import Foundation

enum CardBrand: String, CaseIterable, Identifiable, Sendable {
    nonisolated static let defaultSearchBrands: [CardBrand] = [.visa, .mastercard]

    case visa
    case mastercard
    case amex
    case discover
    case jcb
    case diners
    case unionpay

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .visa: "Visa"
        case .mastercard: "Mastercard"
        case .amex: "American Express"
        case .discover: "Discover"
        case .jcb: "JCB"
        case .diners: "Diners Club"
        case .unionpay: "UnionPay"
        }
    }
}

struct GeneratedTestCard: Decodable, Identifiable, Sendable {
    let number: String
    let type: String
    let expiry: String
    let expiryMonth: String?
    let expiryYear: String?
    let cvv: String
    let name: String?
    let address: String?
    let city: String?
    let state: String?
    let zipcode: String?
    let country: String?

    var id: String { "\(type)-\(number)" }
}

struct CardGeneratorResponse: Decodable {
    let success: Bool
    let cards: [GeneratedTestCard]?
    let error: String?
    let message: String?
}
