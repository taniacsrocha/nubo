//
//  CardEntities.swift
//  walletapp
//

import Foundation
import SwiftData

// Nunca existe coluna de número completo nem de CVV nesta tabela.
@Model
final class CardEntity {
    @Attribute(.unique) var id: String
    var userID: String
    var brand: String               // "visa", "mastercard", ...
    var last4: String
    var holderName: String
    var bank: String
    var expiryMonth: Int
    var expiryYear: Int             // 4 dígitos
    var creditLimitCents: Int?
    var status: String              // "Ativo" ou "Bloqueado"
    var isVirtual: Bool
    var address: String?
    var city: String?
    var state: String?
    var zipcode: String?
    var country: String?
    var createdAt: Date

    init(id: String = UUID().uuidString, userID: String, brand: String, last4: String, holderName: String,
         bank: String, expiryMonth: Int, expiryYear: Int,
         creditLimitCents: Int? = CardCreditLimit.randomCents(),
         status: String = "Ativo", isVirtual: Bool,
         address: String? = nil, city: String? = nil, state: String? = nil,
         zipcode: String? = nil, country: String? = nil,
         createdAt: Date = .now) {
        self.id = id
        self.userID = userID
        self.brand = brand
        self.last4 = last4
        self.holderName = holderName
        self.bank = bank
        self.expiryMonth = expiryMonth
        self.expiryYear = expiryYear
        self.creditLimitCents = creditLimitCents
        self.status = status
        self.isVirtual = isVirtual
        self.address = address
        self.city = city
        self.state = state
        self.zipcode = zipcode
        self.country = country
        self.createdAt = createdAt
    }

    // O número permanece mascarado; o CVV é fornecido pelo armazenamento seguro.
    func walletCard(cvv: String = "") -> WalletCard {
        WalletCard(
            id: id,
            number: "•••• •••• •••• \(last4)",
            type: brand,
            expiry: String(format: "%02d/%04d", expiryMonth, expiryYear),
            cvv: cvv,
            name: holderName,
            bank: bank,
            status: status,
            creditLimitCents: creditLimitCents ?? CardCreditLimit.randomCents(),
            isVirtual: isVirtual,
            address: address ?? "",
            city: city ?? "",
            state: state ?? "",
            zipcode: zipcode ?? "",
            country: country ?? ""
        )
    }
}

@Model
final class CardPreferencesEntity {
    @Attribute(.unique) var cardID: String
    var userID: String
    var onlinePayments: Bool
    var contactlessPayments: Bool
    var atmWithdrawals: Bool
    var isBlocked: Bool
    var updatedAt: Date

    init(cardID: String, userID: String, preferences: CardPreferences = .defaults, updatedAt: Date = .now) {
        self.cardID = cardID
        self.userID = userID
        self.onlinePayments = preferences.onlinePayments
        self.contactlessPayments = preferences.contactlessPayments
        self.atmWithdrawals = preferences.atmWithdrawals
        self.isBlocked = preferences.isBlocked
        self.updatedAt = updatedAt
    }

    var domain: CardPreferences {
        CardPreferences(
            onlinePayments: onlinePayments,
            contactlessPayments: contactlessPayments,
            atmWithdrawals: atmWithdrawals,
            isBlocked: isBlocked
        )
    }
}

@Model
final class CardRequestEntity {
    @Attribute(.unique) var id: String
    var userID: String
    var cardID: String?
    var statusRaw: String
    var createdAt: Date
    var updatedAt: Date

    init(id: String = UUID().uuidString, userID: String, cardID: String?, status: CardRequestStatus = .requested,
         createdAt: Date = .now) {
        self.id = id
        self.userID = userID
        self.cardID = cardID
        self.statusRaw = status.rawValue
        self.createdAt = createdAt
        self.updatedAt = createdAt
    }

    var status: CardRequestStatus {
        get { CardRequestStatus(rawValue: statusRaw) ?? .requested }
        set { statusRaw = newValue.rawValue }
    }

    var domain: PhysicalCardRequest {
        PhysicalCardRequest(id: id, cardID: cardID, status: status, createdAt: createdAt, updatedAt: updatedAt)
    }
}
