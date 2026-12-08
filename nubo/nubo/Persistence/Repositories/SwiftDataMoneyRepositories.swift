//
//  SwiftDataMoneyRepositories.swift
//  walletapp
//
//  Conta, transações, transferências e notificações.
//

import Foundation
import SwiftData

@MainActor
final class SwiftDataAccountRepository: AccountRepository {
    private let db: AppDatabase

    init(database: AppDatabase) {
        db = database
    }

    func fetchAccount() async throws -> WalletAccount {
        let account = try db.account(for: try db.activeUserID())
        try db.save()
        return account.domain
    }
}

@MainActor
final class SwiftDataTransactionRepository: TransactionRepository {
    private let db: AppDatabase

    init(database: AppDatabase) {
        db = database
    }

    func fetchTransactions(limit: Int? = nil) async throws -> [WalletTransaction] {
        let userID = try db.activeUserID()
        var descriptor = FetchDescriptor<TransactionEntity>(
            predicate: #Predicate { $0.userID == userID },
            sortBy: [SortDescriptor(\.date, order: .reverse)]
        )
        if let limit { descriptor.fetchLimit = limit }
        return try db.context.fetch(descriptor).map(\.domain)
    }

    func fetchTransactions(from start: Date, to end: Date) async throws -> [WalletTransaction] {
        let userID = try db.activeUserID()
        let descriptor = FetchDescriptor<TransactionEntity>(
            predicate: #Predicate { $0.userID == userID && $0.date >= start && $0.date < end },
            sortBy: [SortDescriptor(\.date, order: .reverse)]
        )
        return try db.context.fetch(descriptor).map(\.domain)
    }

    func addTransaction(_ draft: NewTransaction) async throws -> WalletTransaction {
        let userID = try db.activeUserID()
        let entity = try db.insertTransaction(userID: userID, draft: draft, adjustBalance: true)
        try db.save()
        return entity.domain
    }

    // Totais de entrada e saída por mês, para o gráfico da tela Stats
    func monthlySummary(year: Int) async throws -> [MonthlyTotal] {
        let userID = try db.activeUserID()
        let calendar = Calendar(identifier: .gregorian)
        guard let start = calendar.date(from: DateComponents(year: year, month: 1, day: 1)),
              let end = calendar.date(from: DateComponents(year: year + 1, month: 1, day: 1)) else {
            throw WalletDatabaseError.invalidInput("Ano inválido.")
        }

        let descriptor = FetchDescriptor<TransactionEntity>(
            predicate: #Predicate { $0.userID == userID && $0.date >= start && $0.date < end }
        )

        var income: [Int: Int] = [:]
        var expense: [Int: Int] = [:]
        for transaction in try db.context.fetch(descriptor) {
            let month = calendar.component(.month, from: transaction.date)
            if transaction.direction == .income {
                income[month, default: 0] += transaction.amountCents
            } else {
                expense[month, default: 0] += transaction.amountCents
            }
        }

        return (1...12).map { month in
            MonthlyTotal(
                year: year, month: month,
                income: Money.amount(fromCents: income[month] ?? 0),
                expense: Money.amount(fromCents: expense[month] ?? 0)
            )
        }
    }
}

@MainActor
final class SwiftDataTransferRepository: TransferRepository {
    private let db: AppDatabase

    init(database: AppDatabase) {
        db = database
    }

    // Debita a conta, registra a transação e cria a notificação, tudo em uma única gravação
    func transfer(_ request: NewTransfer) async throws -> WalletTransfer {
        let userID = try db.activeUserID()
        let cents = Money.cents(from: request.amount)
        guard cents > 0 else { throw WalletDatabaseError.invalidAmount }

        let name = request.destinationName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else { throw WalletDatabaseError.invalidInput("Informe o destinatário.") }

        let account = try db.account(for: userID)
        guard account.balanceCents >= cents else { throw WalletDatabaseError.insufficientFunds }

        let transaction = try db.insertTransaction(
            userID: userID,
            draft: NewTransaction(
                merchant: name, detail: "Transferência", amount: request.amount, direction: .expense,
                category: "Transferência", iconName: "transferencias"
            ),
            adjustBalance: true
        )

        let transfer = TransferEntity(
            userID: userID, accountID: account.id, transactionID: transaction.id,
            destinationName: name, destinationAccount: request.destinationAccount,
            amountCents: cents, status: .completed, note: request.note
        )
        db.context.insert(transfer)

        db.context.insert(NotificationEntity(
            userID: userID, title: "Transferência enviada",
            message: "Você enviou \(Money.format(Money.amount(fromCents: cents), currencyCode: account.currencyCode)) para \(name)",
            amountCents: cents, direction: .expense
        ))

        try db.save()
        return transfer.domain
    }

    func fetchTransfers() async throws -> [WalletTransfer] {
        let userID = try db.activeUserID()
        let descriptor = FetchDescriptor<TransferEntity>(
            predicate: #Predicate { $0.userID == userID },
            sortBy: [SortDescriptor(\.createdAt, order: .reverse)]
        )
        return try db.context.fetch(descriptor).map(\.domain)
    }
}

@MainActor
final class SwiftDataNotificationRepository: NotificationRepository {
    private let db: AppDatabase

    init(database: AppDatabase) {
        db = database
    }

    func fetchNotifications() async throws -> [WalletNotification] {
        let userID = try db.activeUserID()
        let descriptor = FetchDescriptor<NotificationEntity>(
            predicate: #Predicate { $0.userID == userID },
            sortBy: [SortDescriptor(\.date, order: .reverse)]
        )
        return try db.context.fetch(descriptor).map(\.domain)
    }

    func unreadCount() async throws -> Int {
        let userID = try db.activeUserID()
        let descriptor = FetchDescriptor<NotificationEntity>(
            predicate: #Predicate { $0.userID == userID && $0.isRead == false }
        )
        return try db.context.fetchCount(descriptor)
    }

    func addNotification(title: String, message: String, amount: Decimal?,
                         direction: TransactionDirection?) async throws -> WalletNotification {
        let userID = try db.activeUserID()
        let entity = NotificationEntity(
            userID: userID, title: title, message: message,
            amountCents: amount.map { Money.cents(from: $0) }, direction: direction
        )
        db.context.insert(entity)
        try db.save()
        return entity.domain
    }

    func markAsRead(id: String) async throws {
        let userID = try db.activeUserID()
        var descriptor = FetchDescriptor<NotificationEntity>(predicate: #Predicate { $0.id == id && $0.userID == userID })
        descriptor.fetchLimit = 1
        guard let entity = try db.context.fetch(descriptor).first else {
            throw WalletDatabaseError.notFound("a notificação")
        }
        entity.isRead = true
        try db.save()
    }

    func markAllAsRead() async throws {
        let userID = try db.activeUserID()
        let descriptor = FetchDescriptor<NotificationEntity>(
            predicate: #Predicate { $0.userID == userID && $0.isRead == false }
        )
        for entity in try db.context.fetch(descriptor) {
            entity.isRead = true
        }
        try db.save()
    }
}
