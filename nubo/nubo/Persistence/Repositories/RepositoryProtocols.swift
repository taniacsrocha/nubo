//
//  RepositoryProtocols.swift
//  walletapp
//
//  Contratos novos do banco. O WalletCardRepository original continua em WalletViewModel.swift, sem alteração.
//

import Foundation

protocol WalletCardManaging: Sendable {
    func addCard(_ draft: NewWalletCard) async throws -> WalletCard
}

protocol SessionRepository: Sendable {
    func currentUser() async throws -> UserProfile?       // perfil do usuário ativo (demo se ninguém entrou)
    func isSignedIn() async throws -> Bool
    func signIn(_ profile: UserProfile) async throws
    func signOut() async throws
    func updateProfile(_ profile: UserProfile) async throws -> UserProfile
    func deleteAccountData() async throws                 // apaga tudo do usuário ativo (tela "Deletar conta")
}

protocol AccountRepository: Sendable {
    func fetchAccount() async throws -> WalletAccount
}

protocol TransactionRepository: Sendable {
    func fetchTransactions(limit: Int?) async throws -> [WalletTransaction]     // mais recentes primeiro
    func fetchTransactions(from start: Date, to end: Date) async throws -> [WalletTransaction]
    func addTransaction(_ draft: NewTransaction) async throws -> WalletTransaction  // ajusta o saldo
    func monthlySummary(year: Int) async throws -> [MonthlyTotal]               // sempre 12 meses
}

protocol TransferRepository: Sendable {
    func transfer(_ request: NewTransfer) async throws -> WalletTransfer
    func fetchTransfers() async throws -> [WalletTransfer]
}

protocol NotificationRepository: Sendable {
    func fetchNotifications() async throws -> [WalletNotification]              // mais recentes primeiro
    func unreadCount() async throws -> Int
    func addNotification(title: String, message: String, amount: Decimal?,
                         direction: TransactionDirection?) async throws -> WalletNotification
    func markAsRead(id: String) async throws
    func markAllAsRead() async throws
}

protocol CardRequestRepository: Sendable {
    func requestPhysicalCard(forCardID cardID: String?) async throws -> PhysicalCardRequest
    func fetchRequests() async throws -> [PhysicalCardRequest]
    func openRequest() async throws -> PhysicalCardRequest?
    func updateStatus(id: String, status: CardRequestStatus) async throws -> PhysicalCardRequest
}

protocol WalletCardLimitManaging: Sendable {
    func updateCreditLimit(_ cents: Int, for cardID: String) async throws -> WalletCard
}
