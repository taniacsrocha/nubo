//
//  SwiftDataWalletCardRepository.swift
//  walletapp
//

import Foundation
import SwiftData

// Cumpre o contrato WalletCardRepository que as telas já usam (nada mudou nele) e acrescenta addCard.
@MainActor
final class SwiftDataWalletCardRepository: WalletCardRepository, WalletCardManaging, WalletCardLimitManaging {
    private let db: AppDatabase

    init(database: AppDatabase) {
        db = database
    }

    func fetchCards() async throws -> [WalletCard] {
        let userID = try db.activeUserID()
        let descriptor = FetchDescriptor<CardEntity>(
            predicate: #Predicate { $0.userID == userID },
            sortBy: [SortDescriptor(\.createdAt)]
        )
        let entities = try db.context.fetch(descriptor)
        let transactionDescriptor = FetchDescriptor<TransactionEntity>(
            predicate: #Predicate { $0.userID == userID }
        )
        let transactions = try db.context.fetch(transactionDescriptor)
        let cardsWithTransactions = Set(transactions.compactMap(\.cardID))
        var didChange = false
        for transaction in transactions
        where transaction.logoDomain != nil || (transaction.userID == AppDatabase.demoUserID && transaction.cardID != nil) {
            let boundedAmount = min(max(transaction.amountCents, 1_000), 30_000)
            if transaction.amountCents != boundedAmount {
                transaction.amountCents = boundedAmount
                didChange = true
            }
        }
        for entity in entities where entity.creditLimitCents == nil {
            entity.creditLimitCents = CardCreditLimit.maximumCents
            didChange = true
        }
        for entity in entities where !cardsWithTransactions.contains(entity.id) {
            try SampleCardTransactionSeeder.insert(for: entity.id, userID: userID, in: db)
            didChange = true
        }
        if didChange { try db.save() }
        return try entities.map { entity in
            let cvv = try db.withSecrets { try db.secrets.cvv(forCardID: entity.id) } ?? ""
            return entity.walletCard(cvv: cvv)
        }
    }

    func fetchPreferences(for cardID: String) async throws -> CardPreferences {
        let userID = try db.activeUserID()
        return try db.preferences(cardID: cardID, userID: userID)?.domain ?? .defaults
    }

    func savePreferences(_ preferences: CardPreferences, for cardID: String) async throws {
        let userID = try db.activeUserID()
        guard let card = try db.card(id: cardID, userID: userID) else {
            throw WalletDatabaseError.notFound("o cartão")
        }

        if let existing = try db.preferences(cardID: cardID, userID: userID) {
            existing.onlinePayments = preferences.onlinePayments
            existing.contactlessPayments = preferences.contactlessPayments
            existing.atmWithdrawals = preferences.atmWithdrawals
            existing.isBlocked = preferences.isBlocked
            existing.updatedAt = .now
        } else {
            db.context.insert(CardPreferencesEntity(cardID: cardID, userID: userID, preferences: preferences))
        }

        card.status = preferences.isBlocked ? "Bloqueado" : "Ativo"
        try db.save()
    }

    func updateCreditLimit(_ cents: Int, for cardID: String) async throws -> WalletCard {
        let userID = try db.activeUserID()
        guard let card = try db.card(id: cardID, userID: userID) else {
            throw WalletDatabaseError.notFound("o cartão")
        }
        let descriptor = FetchDescriptor<TransactionEntity>(
            predicate: #Predicate { $0.userID == userID && $0.cardID == cardID }
        )
        let usedCents = try db.context.fetch(descriptor)
            .filter { $0.direction == .expense }
            .reduce(0) { $0 + $1.amountCents }
        let limit = try CardCreditLimit.validated(cents, usedCents: usedCents)
        let cvv = try db.withSecrets { try db.secrets.cvv(forCardID: cardID) } ?? ""
        let previous = card.creditLimitCents
        card.creditLimitCents = limit
        do {
            try db.save()
        } catch {
            card.creditLimitCents = previous
            throw error
        }
        return card.walletCard(cvv: cvv)
    }

    func deleteCard(id: String) async throws {
        let userID = try db.activeUserID()
        guard let card = try db.card(id: id, userID: userID) else {
            throw WalletDatabaseError.notFound("o cartão")
        }

        if let preferences = try db.preferences(cardID: id, userID: userID) {
            db.context.delete(preferences)
        }
        db.context.delete(card)
        try db.save()
        try db.withSecrets { try db.secrets.deleteCVV(forCardID: id) }
    }

    func addCard(_ draft: NewWalletCard) async throws -> WalletCard {
        let userID = try db.activeUserID()
        let digits = draft.number.filter(\.isNumber)

        guard (12...19).contains(digits.count) else {
            throw WalletDatabaseError.invalidInput("Número de cartão inválido.")
        }
        guard !draft.holderName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw WalletDatabaseError.invalidInput("Informe o nome do titular.")
        }
        guard (1...12).contains(draft.expiryMonth), draft.expiryYear >= 2000 else {
            throw WalletDatabaseError.invalidInput("Validade inválida.")
        }

        let card = CardEntity(
            userID: userID,
            brand: draft.brand.lowercased(),
            last4: String(digits.suffix(4)),
            holderName: draft.holderName,
            bank: draft.bank,
            expiryMonth: draft.expiryMonth,
            expiryYear: draft.expiryYear,
            creditLimitCents: CardCreditLimit.maximumCents,
            isVirtual: draft.isVirtual,
            address: draft.address,
            city: draft.city,
            state: draft.state,
            zipcode: draft.zipcode,
            country: draft.country
        )

        // O CVV vai para o Keychain antes; se o banco falhar, ele é removido em seguida
        if let cvv = draft.cvv, !cvv.isEmpty {
            try db.withSecrets { try db.secrets.saveCVV(cvv, forCardID: card.id) }
        }

        db.context.insert(card)
        db.context.insert(CardPreferencesEntity(cardID: card.id, userID: userID))

        do {
            try SampleCardTransactionSeeder.insert(for: card.id, userID: userID, in: db)
            try db.save()
        } catch {
            db.context.rollback()
            try? db.secrets.deleteCVV(forCardID: card.id)
            throw error
        }
        return card.walletCard(cvv: draft.cvv ?? "")
    }

    // CVV de um cartão, para a tela que o exibe. Nil se não estiver disponível neste aparelho.
    func cvv(forCardID cardID: String) throws -> String? {
        try db.withSecrets { try db.secrets.cvv(forCardID: cardID) }
    }
}

@MainActor
enum SampleCardTransactionSeeder {
    static func insert(for cardID: String, userID: String, in db: AppDatabase) throws {
        let count = Int.random(in: 1...20)
        for _ in 0..<count {
            guard let merchant = merchants.randomElement() else {
                throw WalletDatabaseError.invalidInput("A lista de empresas de exemplo está vazia.")
            }
            let date = Date.now.addingTimeInterval(-TimeInterval.random(in: 0...(90 * 24 * 60 * 60)))
            let draft = NewTransaction(
                merchant: merchant.name,
                detail: "Compra",
                amount: Money.amount(fromCents: Int.random(in: 1_000...30_000)),
                direction: .expense,
                category: merchant.category,
                logoDomain: merchant.domain,
                date: date,
                cardID: cardID
            )
            _ = try db.insertTransaction(userID: userID, draft: draft, adjustBalance: false)
        }
    }

    private struct Merchant {
        let name: String
        let domain: String
        let category: String
    }

    private static let merchants = [
        Merchant(name: "Netflix", domain: "netflix.com", category: "Assinaturas"),
        Merchant(name: "Spotify", domain: "spotify.com", category: "Assinaturas"),
        Merchant(name: "Amazon", domain: "amazon.com.br", category: "Compras"),
        Merchant(name: "iFood", domain: "ifood.com.br", category: "Alimentação"),
        Merchant(name: "Uber", domain: "uber.com", category: "Transporte"),
        Merchant(name: "Google", domain: "google.com", category: "Serviços digitais"),
        Merchant(name: "Apple", domain: "apple.com", category: "Tecnologia"),
        Merchant(name: "Steam", domain: "steampowered.com", category: "Jogos"),
        Merchant(name: "PlayStation", domain: "playstation.com", category: "Jogos"),
        Merchant(name: "Adidas", domain: "adidas.com", category: "Vestuário"),
        Merchant(name: "Nike", domain: "nike.com", category: "Vestuário"),
        Merchant(name: "McDonald's", domain: "mcdonalds.com", category: "Alimentação"),
        Merchant(name: "Starbucks", domain: "starbucks.com", category: "Alimentação"),
        Merchant(name: "Mercado Livre", domain: "mercadolivre.com.br", category: "Compras"),
        Merchant(name: "Disney+", domain: "disneyplus.com", category: "Assinaturas")
    ]
}

extension NewWalletCard {
    // Converte a validade "MM/YYYY" da API e mantém os componentes estruturados.
    nonisolated init?(
        generated card: GeneratedTestCard,
        holderName: String? = nil,
        bank: String = "Nubo Bank",
        isVirtual: Bool = true
    ) {
        let parts = card.expiry.split(separator: "/")
        guard parts.count == 2,
              let month = card.expiryMonth.flatMap(Int.init) ?? Int(parts[0]),
              var year = card.expiryYear.flatMap(Int.init) ?? Int(parts[1]) else { return nil }
        if year < 100 { year += 2000 }
        guard (1...12).contains(month), year >= 2000 else { return nil }
        let profileName = holderName?.trimmingCharacters(in: .whitespacesAndNewlines)
        let resolvedHolderName: String
        if let profileName, !profileName.isEmpty {
            resolvedHolderName = profileName
        } else {
            resolvedHolderName = card.name ?? ""
        }

        self.init(
            brand: card.type,
            number: card.number,
            holderName: resolvedHolderName,
            bank: bank,
            expiryMonth: month,
            expiryYear: year,
            cvv: card.cvv,
            isVirtual: isVirtual,
            address: card.address,
            city: card.city,
            state: card.state,
            zipcode: card.zipcode,
            country: card.country
        )
    }
}
