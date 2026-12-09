import Foundation
import Observation

struct CardPurchaseMonth: Identifiable {
    let date: Date
    let title: String
    let totalCents: Int
    let weeklyCents: [Int]
    var isSimulated = false

    var id: Date { date }
}

/// Screen-local editing state. Saved limits and selected card remain owned by WalletViewModel.
@MainActor
@Observable
final class CardLimitViewModel {
    let wallet: WalletViewModel
    private let calendar: Calendar
    private let referenceMonth: Date
    private var drafts: [String: Int] = [:]
    var selectedMonth: Date
    var periodOffset = 0
    var isSaving = false

    init(wallet: WalletViewModel, referenceDate: Date = .now, calendar: Calendar = .current) {
        self.wallet = wallet
        self.calendar = calendar
        let month = calendar.dateInterval(of: .month, for: referenceDate)?.start ?? referenceDate
        self.referenceMonth = month
        selectedMonth = month
    }

    var card: WalletCard? {
        wallet.cards.first { $0.id == wallet.selectedCardID }
    }

    var months: [CardPurchaseMonth] {
        let purchases = wallet.transactions(for: card?.id).filter { $0.direction == .expense }
        return (-2...2).compactMap { offset in
            guard let date = calendar.date(byAdding: .month, value: periodOffset + offset, to: referenceMonth),
                  let interval = calendar.dateInterval(of: .month, for: date) else { return nil }
            let transactions = purchases.filter { interval.contains($0.date) && $0.date < interval.end }
            let label = date.formatted(.dateTime.month(.abbreviated).locale(Locale(identifier: "pt_BR")))
                .replacingOccurrences(of: ".", with: "").capitalized
            if transactions.isEmpty, let card {
                return simulatedMonth(date: date, title: label, cardID: card.id)
            }
            var weeks = Array(repeating: 0, count: 5)
            for transaction in transactions {
                let day = calendar.component(.day, from: transaction.date)
                weeks[min((day - 1) / 7, 4)] += Money.cents(from: transaction.amount)
            }
            return CardPurchaseMonth(
                date: date, title: label,
                totalCents: transactions.reduce(0) { $0 + Money.cents(from: $1.amount) },
                weeklyCents: weeks
            )
        }
    }

    // Screen-only examples for empty months. Never inserted into the transaction
    // repository or included in used credit. The seed keeps values stable on revisit.
    private func simulatedMonth(date: Date, title: String, cardID: String) -> CardPurchaseMonth {
        let year = calendar.component(.year, from: date)
        let month = calendar.component(.month, from: date)
        let key = "\(cardID)|\(year)|\(month)"
        var seed: UInt64 = 14_695_981_039_346_656_037
        for byte in key.utf8 {
            seed = (seed ^ UInt64(byte)) &* 1_099_511_628_211
        }

        let weeks = (0..<5).map { _ -> Int in
            seed = seed &* 6_364_136_223_846_793_005 &+ 1_442_695_040_888_963_407
            // Same per-purchase range as develop's SampleCardTransactionSeeder.
            return 1_000 + Int((seed >> 32) % 29_001)
        }
        return CardPurchaseMonth(
            date: date, title: title, totalCents: weeks.reduce(0, +),
            weeklyCents: weeks, isSimulated: true
        )
    }

    var month: CardPurchaseMonth? {
        months.first { $0.date == selectedMonth }
    }

    var waveLevels: [CGFloat] {
        let maximum = max(months.flatMap(\.weeklyCents).max() ?? 0, 1)
        return (month?.weeklyCents ?? Array(repeating: 0, count: 5))
            .map { CGFloat($0) / CGFloat(maximum) }
    }

    var usedCents: Int {
        card.map { wallet.usedCreditCents(for: $0.id) } ?? 0
    }

    var availableCents: Int {
        max((card?.creditLimitCents ?? 0) - usedCents, 0)
    }

    var proposedCents: Int {
        guard let card else { return CardCreditLimit.maximumCents }
        return drafts[card.id] ?? min(max(card.creditLimitCents, CardCreditLimit.minimumCents), CardCreditLimit.maximumCents)
    }

    var canSave: Bool {
        card != nil && !isSaving && proposedCents >= usedCents
    }

    func propose(_ cents: Double) {
        guard let card, !isSaving else { return }
        drafts[card.id] = min(max(Int(cents.rounded()), CardCreditLimit.minimumCents), CardCreditLimit.maximumCents)
    }

    func changePeriod(by offset: Int) {
        periodOffset += offset
        selectedMonth = months[2].date
    }

    func cancel() {
        drafts.removeAll()
    }

    func save() async -> Bool {
        guard let card, canSave else { return false }
        let cents = proposedCents
        isSaving = true
        defer { isSaving = false }
        let saved = await wallet.updateCreditLimit(cents, for: card.id)
        if saved { drafts[card.id] = nil }
        return saved
    }
}
