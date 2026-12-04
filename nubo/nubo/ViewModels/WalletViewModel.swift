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

private enum WalletCardRepositoryError: LocalizedError {
    case insufficientGeneratedCards

    var errorDescription: String? {
        "A CardGenr precisa retornar pelo menos dois cartões para a carteira."
    }
}

actor CardGenrWalletCardRepository: WalletCardRepository {
    private var cards: [WalletCard]?
    private var preferencesByCardID: [String: CardPreferences] = [:]

    func fetchCards() async throws -> [WalletCard] {
        if let cards {
            return cards
        }

        let generatedCards = try await CardGeneratorAPI.fetchCards(
            for: .visa,
            count: 2,
            country: "US"
        )
        guard generatedCards.count >= 2 else {
            throw WalletCardRepositoryError.insufficientGeneratedCards
        }

        let walletCards = generatedCards.enumerated().map { index, generatedCard in
            WalletCard(
                id: generatedCard.id,
                number: generatedCard.number,
                type: generatedCard.type,
                expiry: generatedCard.expiry,
                cvv: generatedCard.cvv,
                name: generatedCard.name ?? "Ítalo Rocha",
                bank: "Nubo Bank",
                status: "Ativo",
                isVirtual: !index.isMultiple(of: 2),
                address: generatedCard.address ?? "Rua da Colina",
                city: generatedCard.city ?? "Cabo Branco",
                state: generatedCard.state ?? "Paraiba",
                zipcode: generatedCard.zipcode ?? "250.050-260",
                country: generatedCard.country ?? "Brasil"
            )
        }
        cards = walletCards
        return walletCards
    }

    func fetchPreferences(for cardID: String) async throws -> CardPreferences {
        preferencesByCardID[cardID] ?? .defaults
    }

    func savePreferences(_ preferences: CardPreferences, for cardID: String) async throws {
        preferencesByCardID[cardID] = preferences
    }

    func deleteCard(id: String) async throws {
        cards?.removeAll { $0.id == id }
        preferencesByCardID[id] = nil
    }
}

@MainActor
@Observable
final class WalletViewModel {
    private let repository: any WalletCardRepository
    private(set) var cards: [WalletCard] = []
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
