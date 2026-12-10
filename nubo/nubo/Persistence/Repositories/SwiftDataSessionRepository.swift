//
//  SwiftDataSessionRepository.swift
//  walletapp
//

import Foundation
import SwiftData

@MainActor
final class SwiftDataSessionRepository: SessionRepository {
    private let db: AppDatabase

    init(database: AppDatabase) {
        db = database
    }

    func currentUser() async throws -> UserProfile? {
        try db.profile(id: try db.activeUserID())?.domain
    }

    func isSignedIn() async throws -> Bool {
        try db.session()?.userID != nil
    }

    // Chamar depois que o Firebase confirmar o login. Cria o perfil e a conta se for a primeira vez.
    // Num login repetido, nome e avatar editados pelo usuário no app são preservados.
    func signIn(_ profile: UserProfile) async throws {
        if let existing = try db.profile(id: profile.id) {
            if existing.name.isEmpty { existing.name = profile.name }
            if !profile.email.isEmpty { existing.email = profile.email }
            if existing.avatarData == nil { existing.avatarData = profile.avatarData }
            existing.providerRaw = profile.provider.rawValue
            existing.lastLoginAt = .now
        } else {
            db.context.insert(UserProfileEntity(
                id: profile.id, name: profile.name, email: profile.email, provider: profile.provider,
                avatarData: profile.avatarData, createdAt: profile.createdAt, lastLoginAt: .now
            ))
        }

        _ = try db.account(for: profile.id)

        let session = try db.sessionEnsured()
        session.userID = profile.id
        session.signedInAt = .now
        try db.save()
    }

    func signOut() async throws {
        let session = try db.sessionEnsured()
        session.userID = nil
        session.signedInAt = nil
        try db.save()
    }

    func updateProfile(_ profile: UserProfile) async throws -> UserProfile {
        let userID = try db.activeUserID()
        guard profile.id == userID, let entity = try db.profile(id: userID) else {
            throw WalletDatabaseError.notFound("o perfil")
        }

        let name = profile.name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else { throw WalletDatabaseError.invalidInput("Informe o nome.") }

        let previous = entity.domain
        entity.name = name
        entity.email = profile.email
        entity.avatarData = profile.avatarData
        do {
            try db.save()
        } catch {
            entity.name = previous.name
            entity.email = previous.email
            entity.avatarData = previous.avatarData
            throw error
        }
        return entity.domain
    }

    func deleteAccountData() async throws {
        let userID = try db.activeUserID()
        let context = db.context

        let cards = try context.fetch(FetchDescriptor<CardEntity>(predicate: #Predicate { $0.userID == userID }))
        for card in cards {
            try db.withSecrets { try db.secrets.deleteCVV(forCardID: card.id) }
        }

        try context.delete(model: CardPreferencesEntity.self, where: #Predicate { $0.userID == userID })
        try context.delete(model: CardEntity.self, where: #Predicate { $0.userID == userID })
        try context.delete(model: CardRequestEntity.self, where: #Predicate { $0.userID == userID })
        try context.delete(model: TransferEntity.self, where: #Predicate { $0.userID == userID })
        try context.delete(model: TransactionEntity.self, where: #Predicate { $0.userID == userID })
        try context.delete(model: NotificationEntity.self, where: #Predicate { $0.userID == userID })
        try context.delete(model: AccountEntity.self, where: #Predicate { $0.userID == userID })
        try context.delete(model: UserProfileEntity.self, where: #Predicate { $0.id == userID })

        if let session = try db.session() {
            session.userID = nil
            session.signedInAt = nil
        }
        try db.save()
    }
}
