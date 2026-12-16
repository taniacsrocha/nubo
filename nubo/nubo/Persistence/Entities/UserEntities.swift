//
//  UserEntities.swift
//  walletapp
//

import Foundation
import SwiftData

@Model
final class UserProfileEntity {
    @Attribute(.unique) var id: String          // uid do Firebase (ou "demo-user" sem login)
    var name: String
    var email: String
    var providerRaw: String
    @Attribute(.externalStorage) var avatarData: Data?
    var createdAt: Date
    var lastLoginAt: Date

    init(id: String, name: String, email: String, provider: AuthProviderKind, avatarData: Data? = nil,
         createdAt: Date = .now, lastLoginAt: Date = .now) {
        self.id = id
        self.name = name
        self.email = email
        self.providerRaw = provider.rawValue
        self.avatarData = avatarData
        self.createdAt = createdAt
        self.lastLoginAt = lastLoginAt
    }

    var domain: UserProfile {
        UserProfile(
            id: id, name: name, email: email,
            provider: AuthProviderKind(rawValue: providerRaw) ?? .local,
            avatarData: avatarData, createdAt: createdAt, lastLoginAt: lastLoginAt
        )
    }
}

// Uma única linha (key = "current") com o usuário ativo neste aparelho
@Model
final class SessionEntity {
    @Attribute(.unique) var key: String
    var userID: String?
    var signedInAt: Date?

    init(key: String = "current", userID: String? = nil, signedInAt: Date? = nil) {
        self.key = key
        self.userID = userID
        self.signedInAt = signedInAt
    }
}
