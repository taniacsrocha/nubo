//
//  DemoSeed.swift
//  walletapp
//
//  Dados fictícios para desenvolvimento e apresentação (persona "Italo Rocha" do Figma).
//  Só roda quando o usuário "demo-user" ainda não existe. Para desligar: AppDatabase(seedDemoData: false).
//

import Foundation
import SwiftData

@MainActor
enum DemoSeed {

    static func populateIfNeeded(in db: AppDatabase) throws {
        let userID = AppDatabase.demoUserID
        guard try db.profile(id: userID) == nil else { return }

        let context = db.context
        context.insert(UserProfileEntity(id: userID, name: "Italo Rocha", email: "demo@nubo.app", provider: .local))

        let account = AccountEntity(id: "\(userID)-main", userID: userID, balanceCents: 864_000)
        context.insert(account)

        let visa = CardEntity(userID: userID, brand: "visa", last4: "4242", holderName: "Italo Rocha",
                              bank: "Nubo Bank", expiryMonth: 8, expiryYear: 2029, isVirtual: false)
        let mastercard = CardEntity(userID: userID, brand: "mastercard", last4: "4444", holderName: "Italo Rocha",
                                    bank: "Nubo Bank", expiryMonth: 11, expiryYear: 2028, isVirtual: true)
        for card in [visa, mastercard] {
            context.insert(card)
            context.insert(CardPreferencesEntity(cardID: card.id, userID: userID))
        }

        // CVVs fictícios de demonstração, no Keychain (nunca no banco)
        try db.withSecrets {
            try db.secrets.saveCVV("123", forCardID: visa.id)
            try db.secrets.saveCVV("456", forCardID: mastercard.id)
        }

        func transaction(_ merchant: String, _ detail: String, _ cents: Int, _ direction: TransactionDirection,
                         _ category: String, _ icon: String?, daysAgo: Int) {
            context.insert(TransactionEntity(
                userID: userID, accountID: account.id, merchant: merchant, detail: detail, amountCents: cents,
                direction: direction, category: category, iconName: icon, date: day(daysAgo)
            ))
        }

        transaction("Netflix", "Month subscription", 1_200, .expense, "Assinaturas", "netflix", daysAgo: 1)
        transaction("Paypal", "Tax", 1_000, .expense, "Impostos", "paypal_logo", daysAgo: 2)
        transaction("Paylater", "Buy item", 200, .expense, "Compras", "paylater", daysAgo: 3)

        for offset in 0...4 {
            let base = offset * 30
            transaction("Salário", "Depósito mensal", 350_000, .income, "Renda", nil, daysAgo: base + 10)
            transaction("Mercado", "Compras do mês", 42_000 + offset * 3_500, .expense, "Mercado", nil, daysAgo: base + 7)
            transaction("Transporte", "Corridas", 15_000, .expense, "Transporte", nil, daysAgo: base + 4)
        }

        func notification(_ title: String, _ message: String, _ cents: Int, _ direction: TransactionDirection,
                          daysAgo: Int, isRead: Bool) {
            context.insert(NotificationEntity(
                userID: userID, title: title, message: message, amountCents: cents, direction: direction,
                date: day(daysAgo), isRead: isRead
            ))
        }

        notification("Dinheiro recebido", "Você recebeu R$ 100,00 de Alexander Gibson", 10_000, .income, daysAgo: 0, isRead: false)
        notification("Pagamento realizado", "Você pagou R$ 32,00 na Cafeteria Central", 3_200, .expense, daysAgo: 0, isRead: false)
        notification("Pagamento realizado", "Você pagou R$ 210,00 na Papelaria Central", 21_000, .expense, daysAgo: 4, isRead: true)
        notification("Pagamento realizado", "Você pagou R$ 210,00 na Livraria Norte", 21_000, .expense, daysAgo: 5, isRead: true)
        notification("Dinheiro recebido", "Você recebeu R$ 80,00 de Marina Souza", 8_000, .income, daysAgo: 6, isRead: true)

        try db.save()
    }

    private static func day(_ daysAgo: Int) -> Date {
        Calendar.current.date(byAdding: .day, value: -daysAgo, to: .now) ?? .now
    }
}
