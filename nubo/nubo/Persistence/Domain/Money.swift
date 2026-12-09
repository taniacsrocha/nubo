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
    static func randomCents() -> Int {
        Int.random(in: 1_500...10_000) * 100
    }
}
