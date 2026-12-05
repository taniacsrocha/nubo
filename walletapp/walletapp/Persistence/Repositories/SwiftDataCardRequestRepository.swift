//
//  SwiftDataCardRequestRepository.swift
//  walletapp
//

import Foundation
import SwiftData

@MainActor
final class SwiftDataCardRequestRepository: CardRequestRepository {
    private let db: AppDatabase

    init(database: AppDatabase) {
        db = database
    }

    // Só existe uma solicitação aberta por usuário; a segunda recebe duplicateOpenCardRequest
    func requestPhysicalCard(forCardID cardID: String?) async throws -> PhysicalCardRequest {
        let userID = try db.activeUserID()

        if try openEntity(userID: userID) != nil {
            throw WalletDatabaseError.duplicateOpenCardRequest
        }
        if let cardID, try db.card(id: cardID, userID: userID) == nil {
            throw WalletDatabaseError.notFound("o cartão")
        }

        let entity = CardRequestEntity(userID: userID, cardID: cardID)
        db.context.insert(entity)
        try db.save()
        return entity.domain
    }

    func fetchRequests() async throws -> [PhysicalCardRequest] {
        let userID = try db.activeUserID()
        return try allEntities(userID: userID).map(\.domain)
    }

    func openRequest() async throws -> PhysicalCardRequest? {
        try openEntity(userID: try db.activeUserID())?.domain
    }

    // Simula o retorno do backend de emissão (andamento, entrega ou cancelamento)
    func updateStatus(id: String, status: CardRequestStatus) async throws -> PhysicalCardRequest {
        let userID = try db.activeUserID()
        guard let entity = try allEntities(userID: userID).first(where: { $0.id == id }) else {
            throw WalletDatabaseError.notFound("a solicitação")
        }
        entity.status = status
        entity.updatedAt = .now
        try db.save()
        return entity.domain
    }

    private func allEntities(userID: String) throws -> [CardRequestEntity] {
        let descriptor = FetchDescriptor<CardRequestEntity>(
            predicate: #Predicate { $0.userID == userID },
            sortBy: [SortDescriptor(\.createdAt, order: .reverse)]
        )
        return try db.context.fetch(descriptor)
    }

    private func openEntity(userID: String) throws -> CardRequestEntity? {
        try allEntities(userID: userID).first(where: { $0.status.isOpen })
    }
}
