//
//  WalletDomain.swift
//  walletapp
//
//  Tipos simples (sem SwiftData) que as telas recebem dos repositórios.
//

import Foundation

nonisolated enum TransactionDirection: String, Codable, Sendable {
    case income
    case expense
}

nonisolated enum TransferStatus: String, Codable, Sendable {
    case completed
    case failed
}

nonisolated enum CardRequestStatus: String, Codable, Sendable {
    case requested
    case processing
    case shipped
    case delivered
    case cancelled

    // Solicitação aberta bloqueia uma nova
    var isOpen: Bool {
        self == .requested || self == .processing || self == .shipped
    }
}

nonisolated enum AuthProviderKind: String, Codable, Sendable {
    case google
    case apple
    case email
    case local
}

nonisolated struct UserProfile: Identifiable, Hashable, Sendable {
    let id: String
    var name: String
    var email: String
    var provider: AuthProviderKind
    var avatarData: Data?
    var createdAt: Date
    var lastLoginAt: Date

    init(
        id: String,
        name: String,
        email: String,
        provider: AuthProviderKind,
        avatarData: Data? = nil,
        createdAt: Date = .now,
        lastLoginAt: Date = .now
    ) {
        self.id = id
        self.name = name
        self.email = email
        self.provider = provider
        self.avatarData = avatarData
        self.createdAt = createdAt
        self.lastLoginAt = lastLoginAt
    }
}

nonisolated struct WalletAccount: Identifiable, Hashable, Sendable {
    let id: String
    let bankName: String
    let currencyCode: String
    let balance: Decimal
}

nonisolated struct WalletTransaction: Identifiable, Hashable, Sendable {
    let id: String
    let merchant: String
    let detail: String
    let amount: Decimal          // sempre positivo; o sentido está em direction
    let direction: TransactionDirection
    let category: String
    let iconName: String?
    let logoDomain: String?
    let date: Date
    let cardID: String?
}

nonisolated struct NewTransaction: Sendable {
    var merchant: String
    var detail: String
    var amount: Decimal
    var direction: TransactionDirection
    var category: String = "Geral"
    var iconName: String? = nil
    var logoDomain: String? = nil
    var date: Date = .now
    var cardID: String? = nil
}

nonisolated struct MonthlyTotal: Identifiable, Hashable, Sendable {
    let year: Int
    let month: Int
    let income: Decimal
    let expense: Decimal

    var id: Int { year * 100 + month }
    var net: Decimal { income - expense }
}

nonisolated struct NewTransfer: Sendable {
    var destinationName: String
    var destinationAccount: String
    var amount: Decimal
    var note: String? = nil
}

nonisolated struct WalletTransfer: Identifiable, Hashable, Sendable {
    let id: String
    let destinationName: String
    let destinationAccount: String
    let amount: Decimal
    let status: TransferStatus
    let note: String?
    let createdAt: Date
}

nonisolated struct WalletNotification: Identifiable, Hashable, Sendable {
    let id: String
    let title: String
    let message: String
    let amount: Decimal?
    let direction: TransactionDirection?
    let date: Date
    let isRead: Bool
}

nonisolated struct PhysicalCardRequest: Identifiable, Hashable, Sendable {
    let id: String
    let cardID: String?
    let status: CardRequestStatus
    let createdAt: Date
    let updatedAt: Date
}

// Dados de um cartão novo. O número completo só serve para obter os 4 últimos dígitos e nunca é gravado.
nonisolated struct NewWalletCard: Sendable {
    var brand: String
    var number: String
    var holderName: String
    var bank: String
    var expiryMonth: Int
    var expiryYear: Int
    var cvv: String?
    var isVirtual: Bool
    var address: String? = nil
    var city: String? = nil
    var state: String? = nil
    var zipcode: String? = nil
    var country: String? = nil
}
