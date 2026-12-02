import Foundation
import Observation

private enum CardGeneratorAPIError: LocalizedError {
    case invalidURL
    case invalidResponse
    case requestFailed(String)
    case noCards

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            "Não foi possível preparar a solicitação à CardGenr."
        case .invalidResponse:
            "A CardGenr retornou uma resposta inválida."
        case .requestFailed(let message):
            "Falha na CardGenr: \(message)"
        case .noCards:
            "A CardGenr não retornou cartões para esta bandeira."
        }
    }
}

@MainActor
@Observable
final class CardGeneratorViewModel {
    private(set) var cardsByBrand: [CardBrand: [GeneratedTestCard]] = [:]
    private(set) var errorsByBrand: [CardBrand: String] = [:]
    private(set) var isLoading = false
    private(set) var hasLoaded = false

    func fetchCards() async {
        guard !isLoading else { return }

        isLoading = true
        hasLoaded = false
        cardsByBrand = [:]
        errorsByBrand = [:]
        defer {
            isLoading = false
            hasLoaded = true
        }

        for brand in CardBrand.defaultSearchBrands {
            do {
                cardsByBrand[brand] = try await fetchCards(for: brand)
            } catch {
                errorsByBrand[brand] = error.localizedDescription
            }
        }
    }

    private func fetchCards(for brand: CardBrand) async throws -> [GeneratedTestCard] {
        try await CardGeneratorAPI.fetchCards(for: brand, count: 2, country: "US")
    }
}

enum CardGeneratorAPI {
    static func fetchCards(
        for brand: CardBrand,
        count: Int,
        country: String
    ) async throws -> [GeneratedTestCard] {
        var components = URLComponents(string: "https://cardgenr.com/api/v1/generate")
        components?.queryItems = [
            URLQueryItem(name: "type", value: brand.rawValue),
            URLQueryItem(name: "count", value: String(count)),
            URLQueryItem(name: "country", value: country)
        ]
        guard let url = components?.url else {
            throw CardGeneratorAPIError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.timeoutInterval = 20
        request.setValue("application/json", forHTTPHeaderField: "Accept")

        let (data, response) = try await URLSession.shared.data(for: request)
        guard let httpResponse = response as? HTTPURLResponse else {
            throw CardGeneratorAPIError.invalidResponse
        }
        guard (200..<300).contains(httpResponse.statusCode) else {
            throw CardGeneratorAPIError.requestFailed("HTTP \(httpResponse.statusCode)")
        }

        guard let envelope = try? JSONDecoder().decode(CardGeneratorResponse.self, from: data) else {
            throw CardGeneratorAPIError.invalidResponse
        }
        guard envelope.success, let cards = envelope.cards else {
            throw CardGeneratorAPIError.requestFailed(
                envelope.message ?? envelope.error ?? CardGeneratorAPIError.invalidResponse.localizedDescription
            )
        }
        guard !cards.isEmpty else {
            throw CardGeneratorAPIError.noCards
        }
        return cards
    }
}
