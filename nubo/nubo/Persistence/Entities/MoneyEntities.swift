//
//  MoneyEntities.swift
//  walletapp
//

import Foundation
import SwiftData

@Model
final class AccountEntity {
    @Attribute(.unique) var id: String
    var userID: String
    var bankName: String
    var currencyCode: String
    var balanceCents: Int
    var updatedAt: Date

    init(id: String, userID: String, bankName: String = "Nubo Bank", currencyCode: String = "BRL",
         balanceCents: Int = 0, updatedAt: Date = .now) {
        self.id = id
        self.userID = userID
        self.bankName = bankName
        self.currencyCode = currencyCode
        self.balanceCents = balanceCents
        self.updatedAt = updatedAt
    }

    var domain: WalletAccount {
        WalletAccount(id: id, bankName: bankName, currencyCode: currencyCode, balance: Money.amount(fromCents: balanceCents))
    }
}

@Model
final class TransactionEntity {
    @Attribute(.unique) var id: String
    var userID: String
    var accountID: String
    var cardID: String?
    var merchant: String
    var detail: String
    var amountCents: Int             // sempre positivo
    var directionRaw: String
    var category: String
    var iconName: String?            // nome de imagem do catálogo (netflix, paypal_logo...)
    var logoDomain: String?
    var date: Date

    init(id: String = UUID().uuidString, userID: String, accountID: String, cardID: String? = nil,
         merchant: String, detail: String, amountCents: Int, direction: TransactionDirection,
         category: String, iconName: String? = nil, logoDomain: String? = nil, date: Date) {
        self.id = id
        self.userID = userID
        self.accountID = accountID
        self.cardID = cardID
        self.merchant = merchant
        self.detail = detail
        self.amountCents = amountCents
        self.directionRaw = direction.rawValue
        self.category = category
        self.iconName = iconName
        self.logoDomain = logoDomain
        self.date = date
    }

    var direction: TransactionDirection {
        TransactionDirection(rawValue: directionRaw) ?? .expense
    }

    var domain: WalletTransaction {
        WalletTransaction(
            id: id, merchant: merchant, detail: detail, amount: Money.amount(fromCents: amountCents),
            direction: direction, category: category, iconName: iconName,
            logoDomain: logoDomain, date: date, cardID: cardID
        )
    }
}

@Model
final class TransferEntity {
    @Attribute(.unique) var id: String
    var userID: String
    var accountID: String
    var transactionID: String?
    var destinationName: String
    var destinationAccount: String
    var amountCents: Int
    var statusRaw: String
    var note: String?
    var createdAt: Date

    init(id: String = UUID().uuidString, userID: String, accountID: String, transactionID: String?,
         destinationName: String, destinationAccount: String, amountCents: Int,
         status: TransferStatus, note: String?, createdAt: Date = .now) {
        self.id = id
        self.userID = userID
        self.accountID = accountID
        self.transactionID = transactionID
        self.destinationName = destinationName
        self.destinationAccount = destinationAccount
        self.amountCents = amountCents
        self.statusRaw = status.rawValue
        self.note = note
        self.createdAt = createdAt
    }

    var domain: WalletTransfer {
        WalletTransfer(
            id: id, destinationName: destinationName, destinationAccount: destinationAccount,
            amount: Money.amount(fromCents: amountCents),
            status: TransferStatus(rawValue: statusRaw) ?? .completed, note: note, createdAt: createdAt
        )
    }
}

@Model
final class NotificationEntity {
    @Attribute(.unique) var id: String
    var userID: String
    var title: String
    var message: String
    var amountCents: Int?
    var directionRaw: String?
    var date: Date
    var isRead: Bool

    init(id: String = UUID().uuidString, userID: String, title: String, message: String,
         amountCents: Int? = nil, direction: TransactionDirection? = nil, date: Date = .now, isRead: Bool = false) {
        self.id = id
        self.userID = userID
        self.title = title
        self.message = message
        self.amountCents = amountCents
        self.directionRaw = direction?.rawValue
        self.date = date
        self.isRead = isRead
    }

    var domain: WalletNotification {
        WalletNotification(
            id: id, title: title, message: message,
            amount: amountCents.map { Money.amount(fromCents: $0) },
            direction: directionRaw.flatMap { TransactionDirection(rawValue: $0) },
            date: date, isRead: isRead
        )
    }
}
