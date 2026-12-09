//
//  AppDatabase.swift
//  walletapp
//
//  Banco local do Nubo (SwiftData, que grava em SQLite). Documentação completa: docs/BANCO_DE_DADOS.md
//

import Foundation
import SwiftData

@MainActor
final class AppDatabase {

    static let demoUserID = "demo-user"
    private static let sessionKey = "current"

    static let schema = Schema([
        UserProfileEntity.self,
        SessionEntity.self,
        AccountEntity.self,
        CardEntity.self,
        CardPreferencesEntity.self,
        TransactionEntity.self,
        TransferEntity.self,
        NotificationEntity.self,
        CardRequestEntity.self
    ])

    // Banco do app. Se o arquivo não abrir (por exemplo, modelo alterado em desenvolvimento), usa memória e avisa no console.
    static let shared: AppDatabase = {
        do {
            return try AppDatabase(seedDemoData: true)
        } catch {
            print("Nubo DB: não foi possível abrir o banco em disco (\(error)). Usando memória nesta execução.")
            let fallback = try! AppDatabase(inMemory: true, seedDemoData: true)
            fallback.isUsingFallbackStorage = true
            fallback.startupError = String(describing: error)
            return fallback
        }
    }()

    let container: ModelContainer
    let secrets: any CardSecretStore
    private(set) var isUsingFallbackStorage = false
    private(set) var startupError: String?
    private(set) var secretsFallbackReason: String?

    var context: ModelContext { container.mainContext }

    init(inMemory: Bool = false, storeURL: URL? = nil, seedDemoData: Bool = false,
         secrets: (any CardSecretStore)? = nil) throws {
        let configuration: ModelConfiguration
        if let storeURL {
            configuration = ModelConfiguration(schema: Self.schema, url: storeURL)
        } else {
            configuration = ModelConfiguration("NuboWallet", schema: Self.schema, isStoredInMemoryOnly: inMemory)
        }

        container = try ModelContainer(for: Self.schema, configurations: configuration)

        if let secrets {
            self.secrets = secrets
        } else if inMemory {
            self.secrets = InMemoryCardSecretStore()
        } else {
            let choice = Self.chooseSecretStore()
            self.secrets = choice.store
            self.secretsFallbackReason = choice.reason
        }

        if seedDemoData {
            try DemoSeed.populateIfNeeded(in: self)
        }
    }

    var repositories: WalletRepositories {
        WalletRepositories(database: self)
    }

    // Testa o Keychain com um item descartável. Sem o entitlement (erro -34018), o CVV fica só na memória.
    private static func chooseSecretStore() -> (store: any CardSecretStore, reason: String?) {
        let keychain = KeychainCardSecretStore()
        let probeID = "probe-\(UUID().uuidString)"

        do {
            try keychain.saveCVV("0", forCardID: probeID)
            try keychain.deleteCVV(forCardID: probeID)
            return (keychain, nil)
        } catch {
            let code = (error as? CardSecretStoreError)?.status ?? 0
            let reason = "Keychain indisponível (código \(code)): o CVV fica só na memória desta execução. Adicione Keychain Sharing em Signing & Capabilities."
            print("Nubo DB: \(reason)")
            return (InMemoryCardSecretStore(), reason)
        }
    }

    // MARK: Usuário ativo

    func activeUserID() throws -> String {
        try session()?.userID ?? Self.demoUserID
    }

    func session() throws -> SessionEntity? {
        let key = Self.sessionKey
        var descriptor = FetchDescriptor<SessionEntity>(predicate: #Predicate { $0.key == key })
        descriptor.fetchLimit = 1
        return try context.fetch(descriptor).first
    }

    func sessionEnsured() throws -> SessionEntity {
        if let existing = try session() { return existing }
        let created = SessionEntity(key: Self.sessionKey)
        context.insert(created)
        return created
    }

    func profile(id: String) throws -> UserProfileEntity? {
        var descriptor = FetchDescriptor<UserProfileEntity>(predicate: #Predicate { $0.id == id })
        descriptor.fetchLimit = 1
        return try context.fetch(descriptor).first
    }

    // MARK: Consultas e gravação

    func card(id: String, userID: String) throws -> CardEntity? {
        var descriptor = FetchDescriptor<CardEntity>(predicate: #Predicate { $0.id == id && $0.userID == userID })
        descriptor.fetchLimit = 1
        return try context.fetch(descriptor).first
    }

    func preferences(cardID: String, userID: String) throws -> CardPreferencesEntity? {
        var descriptor = FetchDescriptor<CardPreferencesEntity>(
            predicate: #Predicate { $0.cardID == cardID && $0.userID == userID }
        )
        descriptor.fetchLimit = 1
        return try context.fetch(descriptor).first
    }

    // Cria a conta (saldo zero) na primeira vez que o usuário precisa dela
    func account(for userID: String) throws -> AccountEntity {
        var descriptor = FetchDescriptor<AccountEntity>(predicate: #Predicate { $0.userID == userID })
        descriptor.fetchLimit = 1
        if let existing = try context.fetch(descriptor).first { return existing }

        let created = AccountEntity(id: "\(userID)-main", userID: userID)
        context.insert(created)
        return created
    }

    // Não grava: quem chama decide quando fazer save(), para a operação inteira ser atômica
    @discardableResult
    func insertTransaction(userID: String, draft: NewTransaction, adjustBalance: Bool) throws -> TransactionEntity {
        let cents = Money.cents(from: draft.amount)
        guard cents > 0 else { throw WalletDatabaseError.invalidAmount }
        if let cardID = draft.cardID, try card(id: cardID, userID: userID) == nil {
            throw WalletDatabaseError.notFound("o cartão associado à transação")
        }

        let account = try account(for: userID)
        let entity = TransactionEntity(
            userID: userID, accountID: account.id, cardID: draft.cardID,
            merchant: draft.merchant, detail: draft.detail, amountCents: cents,
            direction: draft.direction, category: draft.category, iconName: draft.iconName,
            logoDomain: draft.logoDomain, date: draft.date
        )
        context.insert(entity)

        if adjustBalance {
            account.balanceCents += draft.direction == .income ? cents : -cents
            account.updatedAt = .now
        }
        return entity
    }

    func save() throws {
        do {
            try context.save()
        } catch {
            context.rollback()
            throw WalletDatabaseError.storageFailure(error.localizedDescription)
        }
    }

    func withSecrets<T>(_ body: () throws -> T) throws -> T {
        do {
            return try body()
        } catch let error as CardSecretStoreError {
            throw WalletDatabaseError.secretStoreFailure(error.status)
        } catch {
            throw WalletDatabaseError.secretStoreFailure(0)
        }
    }
}

// Ponto único para obter os repositórios prontos: AppDatabase.shared.repositories
@MainActor
struct WalletRepositories {
    let cards: SwiftDataWalletCardRepository
    let session: SwiftDataSessionRepository
    let accounts: SwiftDataAccountRepository
    let transactions: SwiftDataTransactionRepository
    let transfers: SwiftDataTransferRepository
    let notifications: SwiftDataNotificationRepository
    let cardRequests: SwiftDataCardRequestRepository

    init(database: AppDatabase) {
        cards = SwiftDataWalletCardRepository(database: database)
        session = SwiftDataSessionRepository(database: database)
        accounts = SwiftDataAccountRepository(database: database)
        transactions = SwiftDataTransactionRepository(database: database)
        transfers = SwiftDataTransferRepository(database: database)
        notifications = SwiftDataNotificationRepository(database: database)
        cardRequests = SwiftDataCardRequestRepository(database: database)
    }
}
