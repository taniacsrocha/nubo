import Foundation
import Observation

protocol WalletCardRepository: Sendable {
    func fetchCards() async throws -> [WalletCard]
    func fetchPreferences(for cardID: String) async throws -> CardPreferences
    func savePreferences(_ preferences: CardPreferences, for cardID: String) async throws
    func deleteCard(id: String) async throws
}

actor MockWalletCardRepository: WalletCardRepository {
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

    func deleteCard(id: String) async throws {
        cards.removeAll { $0.id == id }
        preferencesByCardID[id] = nil
    }
}

actor CardGenrWalletCardRepository: WalletCardRepository {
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
    private(set) var isLoading = false
    private(set) var hasLoaded = false
    var errorMessage: String?

    init(repository: (any WalletCardRepository)? = nil) {
        self.repository = repository ?? MockWalletCardRepository()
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
        } catch {
            errorMessage = "Não foi possível carregar seus cartões: \(error.localizedDescription)"
        }
    }

    func preferences(for cardID: String) -> CardPreferences {
        preferencesByCardID[cardID] ?? .defaults
    }

    func updatePreferences(_ preferences: CardPreferences, for cardID: String) async {
        let previousPreferences = self.preferences(for: cardID)
        preferencesByCardID[cardID] = preferences

        do {
            try await repository.savePreferences(preferences, for: cardID)
        } catch {
            preferencesByCardID[cardID] = previousPreferences
            errorMessage = "Não foi possível salvar as configurações: \(error.localizedDescription)"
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
