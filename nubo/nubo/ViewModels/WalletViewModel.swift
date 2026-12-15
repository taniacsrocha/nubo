import Foundation
import Observation

protocol WalletCardRepository: Sendable {
    func fetchCards() async throws -> [WalletCard]
    func fetchPreferences(for cardID: String) async throws -> CardPreferences
    func savePreferences(_ preferences: CardPreferences, for cardID: String) async throws
    func deleteCard(id: String) async throws
}

actor MockWalletCardRepository: WalletCardRepository, WalletCardLimitManaging {
    private var preferencesByCardID: [String: CardPreferences] = [:]
    private var cards = [
        WalletCard(
            id: "visa-001",
            number: "4242 4242 4242 4242",
            type: "visa",
            expiry: "08/29",
            cvv: "123",
            name: "Ítalo Rocha",
            bank: "Nubo Bank",
            status: "Ativo",
            creditLimitCents: CardCreditLimit.maximumCents,
            isVirtual: false,
            address: "Rua da Colina",
            city: "Cabo Branco",
            state: "Paraiba",
            zipcode: "250.050-260",
            country: "Brasil"
        ),
        WalletCard(
            id: "mastercard-001",
            number: "5555 5555 5555 4444",
            type: "mastercard",
            expiry: "11/28",
            cvv: "456",
            name: "Ítalo Rocha",
            bank: "Nubo Bank",
            status: "Ativo",
            creditLimitCents: CardCreditLimit.maximumCents,
            isVirtual: true,
            address: "Rua da Colina",
            city: "Cabo Branco",
            state: "Paraiba",
            zipcode: "250.050-260",
            country: "Brasil"
        )
    ]

    func fetchCards() async throws -> [WalletCard] {
        cards
    }

    func fetchPreferences(for cardID: String) async throws -> CardPreferences {
        preferencesByCardID[cardID] ?? .defaults
    }

    func savePreferences(_ preferences: CardPreferences, for cardID: String) async throws {
        preferencesByCardID[cardID] = preferences
    }

    func updateCreditLimit(_ cents: Int, for cardID: String) async throws -> WalletCard {
        guard let index = cards.firstIndex(where: { $0.id == cardID }) else {
            throw WalletDatabaseError.notFound("o cartão")
        }
        cards[index].creditLimitCents = try CardCreditLimit.validated(cents, usedCents: 0)
        return cards[index]
    }

    func deleteCard(id: String) async throws {
        cards.removeAll { $0.id == id }
        preferencesByCardID[id] = nil
    }
}

actor CardGenrWalletCardRepository: WalletCardRepository, WalletCardManaging, WalletCardLimitManaging {
    private let cardRepository: SwiftDataWalletCardRepository
    private let sessionRepository: SwiftDataSessionRepository

    init(
        cardRepository: SwiftDataWalletCardRepository,
        sessionRepository: SwiftDataSessionRepository
    ) {
        self.cardRepository = cardRepository
        self.sessionRepository = sessionRepository
    }

    func fetchCards() async throws -> [WalletCard] {
        let storedCards = try await cardRepository.fetchCards()
        if !storedCards.isEmpty {
            return storedCards
        }

        let profile = try await sessionRepository.currentUser()
        var generatedCards: [GeneratedTestCard] = []
        for brand in CardBrand.defaultSearchBrands {
            generatedCards.append(contentsOf: try await CardGeneratorAPI.fetchCards(for: brand))
        }

        let drafts = generatedCards.compactMap {
            NewWalletCard(generated: $0, holderName: profile?.name)
        }
        guard drafts.count == generatedCards.count else {
            throw WalletDatabaseError.invalidInput("A API retornou uma validade de cartão inválida.")
        }

        for draft in drafts {
            _ = try await cardRepository.addCard(draft)
        }

        return try await cardRepository.fetchCards()
    }

    func addCard(_ draft: NewWalletCard) async throws -> WalletCard {
        try await cardRepository.addCard(draft)
    }

    func updateCreditLimit(_ cents: Int, for cardID: String) async throws -> WalletCard {
        try await cardRepository.updateCreditLimit(cents, for: cardID)
    }

    func fetchPreferences(for cardID: String) async throws -> CardPreferences {
        try await cardRepository.fetchPreferences(for: cardID)
    }

    func savePreferences(_ preferences: CardPreferences, for cardID: String) async throws {
        try await cardRepository.savePreferences(preferences, for: cardID)
    }

    func deleteCard(id: String) async throws {
        try await cardRepository.deleteCard(id: id)
    }
}

@MainActor
@Observable
final class WalletViewModel {
    private let repository: any WalletCardRepository
    private let cardManagingRepository: (any WalletCardManaging)?
    private let transactionRepository: (any TransactionRepository)?
    private let cardRequestRepository: (any CardRequestRepository)?
    private(set) var cards: [WalletCard] = [] {
        didSet {
            if !cards.contains(where: { $0.id == selectedCardID }) {
                selectedCardID = cards.first?.id
            }
        }
    }
    private(set) var selectedCardID: String?

    var selectedCardIndex: Int {
        get { cards.firstIndex(where: { $0.id == selectedCardID }) ?? 0 }
        set {
            guard cards.indices.contains(newValue) else { return }
            selectedCardID = cards[newValue].id
        }
    }
    private(set) var preferencesByCardID: [String: CardPreferences] = [:]
    private(set) var transactionsByCardID: [String: [WalletTransaction]] = [:]
    private(set) var isLoading = false
    private(set) var isSavingCard = false
    private(set) var isRequestingPhysicalCard = false
    private(set) var isCreatingVirtualCard = false

    var isRequestingCard: Bool {
        isRequestingPhysicalCard || isCreatingVirtualCard
    }
    private(set) var hasLoaded = false
    var errorMessage: String?

    init(
        repository: (any WalletCardRepository)? = nil,
        cardManagingRepository: (any WalletCardManaging)? = nil,
        transactionRepository: (any TransactionRepository)? = nil,
        cardRequestRepository: (any CardRequestRepository)? = nil
    ) {
        self.repository = repository ?? MockWalletCardRepository()
        self.cardManagingRepository = cardManagingRepository
        self.transactionRepository = transactionRepository
        self.cardRequestRepository = cardRequestRepository
    }

    func loadCards() async {
        guard !isLoading else { return }
        isLoading = true
        errorMessage = nil
        defer {
            isLoading = false
            hasLoaded = true
        }

        do {
            cards = try await repository.fetchCards()
            for card in cards {
                preferencesByCardID[card.id] = try await repository.fetchPreferences(for: card.id)
            }

            await refreshTransactions()
        } catch {
            errorMessage = "Não foi possível carregar seus cartões: \(error.localizedDescription)"
        }
    }

    private func refreshTransactions() async {
        guard let transactionRepository else {
            transactionsByCardID = [:]
            return
        }

        do {
            let transactions = try await transactionRepository.fetchTransactions(limit: nil)
            var groupedTransactions: [String: [WalletTransaction]] = [:]
            for transaction in transactions {
                guard let cardID = transaction.cardID else { continue }
                groupedTransactions[cardID, default: []].append(transaction)
            }
            transactionsByCardID = groupedTransactions
        } catch {
            errorMessage = "Não foi possível carregar as transações: \(error.localizedDescription)"
        }
    }

    func transactions(for cardID: String?) -> [WalletTransaction] {
        guard let cardID else { return [] }
        return transactionsByCardID[cardID] ?? []
    }

    func usedCreditCents(for cardID: String) -> Int {
        transactions(for: cardID)
            .filter { $0.direction == .expense }
            .reduce(0) { $0 + Money.cents(from: $1.amount) }
    }

    func creditUsageFraction(for card: WalletCard) -> Double {
        guard card.creditLimitCents > 0 else { return 0 }
        return min(max(Double(usedCreditCents(for: card.id)) / Double(card.creditLimitCents), 0), 1)
    }

    func updateCreditLimit(_ cents: Int, for cardID: String) async -> Bool {
        guard let manager = (repository as? any WalletCardLimitManaging)
            ?? (cardManagingRepository as? any WalletCardLimitManaging) else {
            errorMessage = "O ajuste de limite não está configurado."
            return false
        }
        do {
            let validated = try CardCreditLimit.validated(cents, usedCents: usedCreditCents(for: cardID))
            let updated = try await manager.updateCreditLimit(validated, for: cardID)
            guard let index = cards.firstIndex(where: { $0.id == cardID }) else { return false }
            cards[index] = updated
            return true
        } catch {
            errorMessage = "Não foi possível salvar o limite: \(error.localizedDescription)"
            return false
        }
    }

    func addCard(_ draft: NewWalletCard) async -> WalletCard? {
        guard let cardManagingRepository else {
            errorMessage = "O cadastro de cartões não está configurado."
            return nil
        }
        guard !isSavingCard else { return nil }

        isSavingCard = true
        errorMessage = nil
        defer { isSavingCard = false }

        do {
            let card = try await cardManagingRepository.addCard(draft)
            cards.append(card)
            selectedCardID = card.id
            preferencesByCardID[card.id] = .defaults
            await refreshTransactions()
            return card
        } catch {
            errorMessage = "Não foi possível salvar o cartão: \(error.localizedDescription)"
            return nil
        }
    }

    func requestVirtualCard(brand: CardBrand, holderName: String?) async -> WalletCardConfirmation? {
        guard !isRequestingCard else { return nil }
        isCreatingVirtualCard = true
        errorMessage = nil
        defer { isCreatingVirtualCard = false }

        do {
            let generatedCards = try await CardGeneratorAPI.fetchCards(for: brand)
            guard let generatedCard = generatedCards.first,
                  let draft = NewWalletCard(
                    generated: generatedCard,
                    holderName: holderName,
                    isVirtual: true
                  ) else {
                throw WalletDatabaseError.invalidInput("A API não retornou um cartão virtual válido.")
            }
            guard let card = await addCard(draft) else { return nil }
            return WalletCardConfirmation(card: card, fullNumber: generatedCard.number)
        } catch {
            errorMessage = "Não foi possível criar o cartão virtual: \(error.localizedDescription)"
            return nil
        }
    }

    func requestPhysicalCard(brand: CardBrand, holderName: String?) async -> WalletCardConfirmation? {
        guard let cardRequestRepository else {
            errorMessage = "A solicitação de cartão não está configurada."
            return nil
        }
        guard let cardManagingRepository else {
            errorMessage = "O cadastro de cartões não está configurado."
            return nil
        }
        guard !isRequestingCard else { return nil }

        isRequestingPhysicalCard = true
        errorMessage = nil
        defer { isRequestingPhysicalCard = false }

        do {
            let generatedCards = try await CardGeneratorAPI.fetchCards(for: brand)
            guard let generatedCard = generatedCards.first,
                  let draft = NewWalletCard(
                    generated: generatedCard,
                    holderName: holderName,
                    isVirtual: false
                  ) else {
                throw WalletDatabaseError.invalidInput("A API não retornou um cartão físico válido.")
            }

            let newCard = try await cardManagingRepository.addCard(draft)
            do {
                _ = try await cardRequestRepository.requestPhysicalCard(forCardID: newCard.id)
            } catch {
                let requestError = error
                do {
                    try await repository.deleteCard(id: newCard.id)
                } catch {
                    errorMessage = "O cartão foi criado, mas a solicitação falhou e não foi possível removê-lo: \(error.localizedDescription)"
                    return nil
                }
                throw requestError
            }

            cards.append(newCard)
            selectedCardID = newCard.id
            preferencesByCardID[newCard.id] = .defaults
            await refreshTransactions()
            return WalletCardConfirmation(card: newCard, fullNumber: generatedCard.number)
        } catch {
            errorMessage = "Não foi possível gerar e solicitar o cartão: \(error.localizedDescription)"
            return nil
        }
    }

    func preferences(for cardID: String) -> CardPreferences {
        preferencesByCardID[cardID] ?? .defaults
    }

    @discardableResult
    func updatePreferences(_ preferences: CardPreferences, for cardID: String) async -> Bool {
        let previousPreferences = self.preferences(for: cardID)
        preferencesByCardID[cardID] = preferences

        do {
            try await repository.savePreferences(preferences, for: cardID)
            return true
        } catch {
            preferencesByCardID[cardID] = previousPreferences
            errorMessage = "Não foi possível salvar as configurações: \(error.localizedDescription)"
            return false
        }
    }

    func deleteCard(id: String) async -> Bool {
        do {
            try await repository.deleteCard(id: id)
            cards.removeAll { $0.id == id }
            preferencesByCardID[id] = nil
            return true
        } catch {
            errorMessage = "Não foi possível excluir o cartão: \(error.localizedDescription)"
            return false
        }
    }
}
