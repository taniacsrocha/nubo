//
//  Money.swift
//  walletapp
//

import Foundation

// O banco guarda dinheiro em centavos (Int) para evitar erro de arredondamento.
nonisolated enum Money {

    static func cents(from amount: Decimal) -> Int {
        var value = amount * 100
        var rounded = Decimal()
        NSDecimalRound(&rounded, &value, 0, .plain)
        return NSDecimalNumber(decimal: rounded).intValue
    }

    static func amount(fromCents cents: Int) -> Decimal {
        Decimal(cents) / 100
    }

    static func format(_ amount: Decimal, currencyCode: String = "BRL") -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = currencyCode
        formatter.locale = Locale(identifier: "pt_BR")
        return formatter.string(from: amount as NSDecimalNumber) ?? "\(amount)"
    }
}

nonisolated enum CardCreditLimit {
    static let maximumCents = 5_000_000
    static let minimumCents = 100

    static func validated(_ cents: Int, usedCents: Int) throws -> Int {
        guard (minimumCents...maximumCents).contains(cents) else {
            throw WalletDatabaseError.invalidInput("O limite deve ficar entre R$ 1,00 e R$ 50.000,00.")
        }
        guard cents >= usedCents else {
            throw WalletDatabaseError.invalidInput("O novo limite não pode ser menor que o valor já utilizado.")
        }
        return cents
    }

}
