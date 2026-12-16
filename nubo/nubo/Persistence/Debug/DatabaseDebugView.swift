//
//  DatabaseDebugView.swift
//  walletapp
//
//  Tela de teste do banco (somente DEBUG): mostra os dados e permite exercitar cada repositório.
//

#if DEBUG
import SwiftUI

struct DebugCard: Identifiable {
    let card: WalletCard
    let preferences: CardPreferences
    let cvv: String?
    var id: String { card.id }
}

@MainActor
@Observable
final class DatabaseDebugModel {
    let database: AppDatabase
    private var repos: WalletRepositories { database.repositories }

    var userName = ""
    var isSignedIn = false
    var balance = ""
    var cards: [DebugCard] = []
    var transactions: [WalletTransaction] = []
    var unreadCount = 0
    var openRequest: PhysicalCardRequest?
    var message = "Toque nas ações abaixo para testar."
    var isBusy = false

    init(database: AppDatabase) {
        self.database = database
    }

    func reload() async {
        do {
            let session = repos.session
            userName = try await session.currentUser()?.name ?? "(sem perfil)"
            isSignedIn = try await session.isSignedIn()

            let account = try await repos.accounts.fetchAccount()
            balance = Money.format(account.balance, currencyCode: account.currencyCode)

            var items: [DebugCard] = []
            for card in try await repos.cards.fetchCards() {
                items.append(DebugCard(
                    card: card,
                    preferences: try await repos.cards.fetchPreferences(for: card.id),
                    cvv: try? repos.cards.cvv(forCardID: card.id)
                ))
            }
            cards = items

            transactions = try await repos.transactions.fetchTransactions(limit: 5)
            unreadCount = try await repos.notifications.unreadCount()
            openRequest = try await repos.cardRequests.openRequest()
        } catch {
            message = "Erro ao carregar: \(error.localizedDescription)"
        }
    }

    // Executa uma ação, mostra o resultado e recarrega a tela
    func run(_ success: String, _ action: () async throws -> Void) async {
        guard !isBusy else { return }
        isBusy = true
        defer { isBusy = false }

        do {
            try await action()
            message = "OK: \(success)"
        } catch {
            message = "Recusado: \(error.localizedDescription)"
        }
        await reload()
    }

    func signInTestUser() async {
        await run("entrou como Maria Teste (conta nova, saldo zero)") {
            try await repos.session.signIn(UserProfile(id: "uid-teste", name: "Maria Teste", email: "maria@teste.com", provider: .google))
        }
    }

    func signOut() async {
        await run("saiu; voltou ao usuário demo") { try await repos.session.signOut() }
    }

    func addGeneratedCard() async {
        await run("cartão da API CardGenr criado; CVV no Keychain") {
            let generator = CardGeneratorViewModel()
            await generator.fetchCards()
            let profileName = try await repos.session.currentUser()?.name
            guard let generated = generator.cardsByBrand[.visa]?.first,
                  let draft = NewWalletCard(generated: generated, holderName: profileName) else {
                throw WalletDatabaseError.invalidInput("A API CardGenr não respondeu. Use o cartão offline.")
            }
            _ = try await repos.cards.addCard(draft)
        }
    }

    func addOfflineCard() async {
        await run("cartão de teste offline criado; CVV no Keychain") {
            let cvv = String(format: "%03d", Int.random(in: 100...999))
            _ = try await repos.cards.addCard(NewWalletCard(
                brand: "visa", number: "4111111111111111", holderName: "TESTE OFFLINE", bank: "Nubo Bank",
                expiryMonth: 12, expiryYear: 2030, cvv: cvv, isVirtual: true
            ))
        }
    }

    func toggleBlock(_ item: DebugCard) async {
        var preferences = item.preferences
        preferences.isBlocked.toggle()
        await run(preferences.isBlocked ? "cartão bloqueado" : "cartão desbloqueado") {
            try await repos.cards.savePreferences(preferences, for: item.id)
        }
    }

    func deleteCard(_ id: String) async {
        await run("cartão excluído (preferências e CVV também)") { try await repos.cards.deleteCard(id: id) }
    }

    func addTransaction(_ direction: TransactionDirection) async {
        let isExpense = direction == .expense
        await run(isExpense ? "despesa de R$ 25,00 registrada" : "entrada de R$ 100,00 registrada") {
            let cards = try await repos.cards.fetchCards()
            guard let card = cards.first else {
                throw WalletDatabaseError.notFound("um cartão para associar à transação")
            }
            _ = try await repos.transactions.addTransaction(NewTransaction(
                merchant: isExpense ? "Padaria" : "Reembolso", detail: "Teste do banco",
                amount: isExpense ? 25 : 100, direction: direction, cardID: card.id
            ))
        }
    }

    func transfer(_ amount: Decimal) async {
        await run("transferência de \(Money.format(amount)) concluída (saldo, transação e notificação)") {
            _ = try await repos.transfers.transfer(NewTransfer(destinationName: "Marina Souza", destinationAccount: "0001-9", amount: amount))
        }
    }

    func markAllRead() async {
        await run("todas as notificações marcadas como lidas") { try await repos.notifications.markAllAsRead() }
    }

    func requestPhysicalCard() async {
        await run("solicitação de cartão físico criada") { _ = try await repos.cardRequests.requestPhysicalCard(forCardID: nil) }
    }

    func cancelRequest() async {
        await run("solicitação cancelada (já dá para pedir outra)") {
            guard let open = try await repos.cardRequests.openRequest() else {
                throw WalletDatabaseError.notFound("uma solicitação aberta")
            }
            _ = try await repos.cardRequests.updateStatus(id: open.id, status: .cancelled)
        }
    }

    func deleteMyData() async {
        await run("dados do usuário ativo apagados") { try await repos.session.deleteAccountData() }
    }
}

struct DatabaseDebugView: View {
    @State private var model: DatabaseDebugModel

    init() {
        self.init(database: AppDatabase.shared)
    }

    init(database: AppDatabase) {
        _model = State(initialValue: DatabaseDebugModel(database: database))
    }

    var body: some View {
        NavigationStack {
            List {
                Section("Resultado da última ação") {
                    LabeledContent("Banco", value: model.database.isUsingFallbackStorage ? "MEMÓRIA (fallback)" : "disco")
                    LabeledContent("Cofre do CVV", value: model.database.secretsFallbackReason == nil ? "Keychain" : "só memória")
                    if let reason = model.database.secretsFallbackReason {
                        Text(reason).font(.caption2).foregroundStyle(.orange)
                    }
                    if let startupError = model.database.startupError {
                        Text(startupError).font(.caption2).foregroundStyle(.red)
                    }
                    Text(model.message)
                        .font(.footnote)
                        .foregroundStyle(model.message.hasPrefix("Recusado") || model.message.hasPrefix("Erro") ? .red : .primary)
                }

                Section("Usuário") {
                    LabeledContent("Ativo", value: model.userName)
                    LabeledContent("Logado", value: model.isSignedIn ? "sim" : "não (demo)")
                    LabeledContent("Saldo", value: model.balance)
                    Button("Entrar como Maria Teste") { Task { await model.signInTestUser() } }
                    Button("Sair") { Task { await model.signOut() } }
                }

                Section("Cartões (toque: bloquear/desbloquear; deslize: excluir)") {
                    ForEach(model.cards) { item in
                        VStack(alignment: .leading, spacing: 4) {
                            HStack {
                                Text(item.card.number).font(.system(.body, design: .monospaced))
                                Spacer()
                                Text(item.card.status)
                                    .font(.caption.bold())
                                    .foregroundStyle(item.card.status == "Ativo" ? .green : .red)
                            }
                            Text("\(item.card.displayBrand) · \(item.card.name) · \(item.card.expiry) · \(item.card.isVirtual ? "virtual" : "físico")")
                                .font(.caption)
                            Text("CVV no Keychain: \(item.cvv ?? "indisponível")")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        .contentShape(Rectangle())
                        .onTapGesture { Task { await model.toggleBlock(item) } }
                        .swipeActions {
                            // Sem role: .destructive, que remove a linha antes do dado ser apagado
                            Button("Excluir") { Task { await model.deleteCard(item.id) } }.tint(.red)
                        }
                    }
                    Button("Adicionar cartão da API CardGenr") { Task { await model.addGeneratedCard() } }
                    Button("Adicionar cartão de teste (offline)") { Task { await model.addOfflineCard() } }
                }

                Section("Transações (últimas 5)") {
                    ForEach(model.transactions) { transaction in
                        HStack {
                            VStack(alignment: .leading) {
                                Text(transaction.merchant)
                                Text(transaction.detail).font(.caption).foregroundStyle(.secondary)
                            }
                            Spacer()
                            Text("\(transaction.direction == .income ? "+" : "-") \(Money.format(transaction.amount))")
                                .foregroundStyle(transaction.direction == .income ? .green : .primary)
                        }
                    }
                    Button("Registrar despesa de R$ 25") { Task { await model.addTransaction(.expense) } }
                    Button("Registrar entrada de R$ 100") { Task { await model.addTransaction(.income) } }
                    Button("Transferir R$ 50 para Marina") { Task { await model.transfer(50) } }
                    Button("Transferir R$ 1.000.000 (deve recusar)") { Task { await model.transfer(1_000_000) } }
                }

                Section("Notificações") {
                    LabeledContent("Não lidas", value: "\(model.unreadCount)")
                    Button("Marcar todas como lidas") { Task { await model.markAllRead() } }
                }

                Section("Cartão físico") {
                    LabeledContent("Solicitação aberta", value: model.openRequest?.status.rawValue ?? "nenhuma")
                    Button("Solicitar cartão físico") { Task { await model.requestPhysicalCard() } }
                    Button("Cancelar solicitação") { Task { await model.cancelRequest() } }
                }

                Section("Armazenamento") {
                    LabeledContent("Banco", value: model.database.isUsingFallbackStorage ? "memória (fallback)" : "disco")
                    Button("Apagar os dados do usuário ativo", role: .destructive) { Task { await model.deleteMyData() } }
                }
            }
            .navigationTitle("Teste do banco")
            .navigationBarTitleDisplayMode(.inline)
            .disabled(model.isBusy)
            .task { await model.reload() }
            .refreshable { await model.reload() }
        }
    }
}

#Preview("Banco em disco") {
    DatabaseDebugView()
}

#Preview("Banco em memória") {
    DatabaseDebugView(database: try! AppDatabase(inMemory: true, seedDemoData: true))
}
#endif
