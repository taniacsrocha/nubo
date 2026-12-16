import Foundation
import SwiftData

var ok = 0, falhas = 0
func all(_ c: Bool...) -> Bool { c.allSatisfy { $0 } }
func check(_ c: Bool, _ nome: String) { if c { ok += 1 } else { falhas += 1; print("FALHOU: \(nome)") } }

func expectThrows<T>(_ esperado: WalletDatabaseError, _ nome: String, _ corpo: () async throws -> T) async {
    do { _ = try await corpo(); check(false, "\(nome) (nao lancou)") }
    catch let e as WalletDatabaseError { check(e == esperado, "\(nome): veio \(e)") }
    catch { check(false, "\(nome): erro inesperado \(error)") }
}

let amostra = #"{"success":true,"count":2,"cards":[{"number":"4609763259081206","type":"VISA","expiry":"03/2029","expiryMonth":"03","expiryYear":"2029","name":"HARPER MOORE","cvv":"831","address":"8169 Main St","city":"Chicago","state":"WA","zipcode":"66141","country":"United States"},{"number":"4272120748055059","type":"VISA","expiry":"05/2027","expiryMonth":"05","expiryYear":"2027","name":"JOHN DAVIS","cvv":"610","address":"9708 Hill Ln","city":"Boston","state":"OH","zipcode":"81471","country":"United States"}]}"#
let resposta = try JSONDecoder().decode(CardGeneratorResponse.self, from: Data(amostra.utf8))

// ===== Dinheiro
check(Money.cents(from: Decimal(string: "12.34")!) == 1234 && Money.cents(from: 8640) == 864000 && Money.cents(from: Decimal(string: "0.005")!) == 1, "centavos e arredondamento")
check(Money.amount(fromCents: 864000) == 8640, "centavos para decimal")
check(Money.format(12, currencyCode: "BRL").contains("12,00") && Money.format(12, currencyCode: "BRL").contains("R$"), "formato BRL: \(Money.format(12))")

// ===== Seed e cartoes
let segredos = InMemoryCardSecretStore()
let db = try AppDatabase(inMemory: true, seedDemoData: true, secrets: segredos)
let repos = db.repositories

let perfil = try await repos.session.currentUser()
check(perfil?.id == "demo-user" && perfil?.name == "Italo Rocha", "perfil demo")
check(try await repos.session.isSignedIn() == false, "sem login")

var cartoes = try await repos.cards.fetchCards()
check(cartoes.count == 2, "2 cartoes no seed")
check(cartoes[0].number == "•••• •••• •••• 4242" && cartoes[0].lastFourDigits == "4242", "numero mascarado")
check(cartoes.allSatisfy { $0.cvv.isEmpty }, "WalletCard nunca traz CVV")
check(cartoes[0].expiry == "08/29" && cartoes[0].type == "visa" && cartoes[0].displayBrand == "Visa" && !cartoes[0].isVirtual && cartoes[1].isVirtual, "campos do cartao")
check(cartoes.allSatisfy { $0.status == "Ativo" && $0.bank == "Nubo Bank" }, "status e banco")

let visa = cartoes[0].id
check(try await repos.cards.fetchPreferences(for: visa) == .defaults, "preferencias padrao")

// Compatibilidade com o WalletViewModel da equipe, sem alterar nada nele
let vm = WalletViewModel(repository: repos.cards)
await vm.loadCards()
check(vm.cards.count == 2 && vm.errorMessage == nil && vm.preferences(for: visa) == .defaults, "WalletViewModel carrega do banco")
var prefs = vm.preferences(for: visa)
prefs.contactlessPayments = true
await vm.updatePreferences(prefs, for: visa)
check(try await repos.cards.fetchPreferences(for: visa).contactlessPayments == true && vm.errorMessage == nil, "WalletViewModel salva preferencia")
prefs.isBlocked = true
await vm.updatePreferences(prefs, for: visa)
check(try await repos.cards.fetchCards().first(where: { $0.id == visa })?.status == "Bloqueado", "bloquear muda o status")
prefs.isBlocked = false
await vm.updatePreferences(prefs, for: visa)
check(try await repos.cards.fetchCards().first(where: { $0.id == visa })?.status == "Ativo", "desbloquear volta a Ativo")
await expectThrows(.notFound("o cartão"), "preferencia de cartao inexistente") { try await repos.cards.savePreferences(.defaults, for: "nao-existe") }

// ===== Novo cartao a partir do JSON da CardGenr
let rascunho = NewWalletCard(generated: resposta.cards![0])!
check(rascunho.expiryMonth == 3 && rascunho.expiryYear == 2029 && rascunho.brand == "VISA", "converte a validade MM/YYYY")
let novo = try await repos.cards.addCard(rascunho)
check(novo.number == "•••• •••• •••• 1206" && novo.expiry == "03/29" && novo.type == "visa" && novo.name == "HARPER MOORE" && novo.cvv.isEmpty && novo.isVirtual, "cartao criado e mascarado")
check(try repos.cards.cvv(forCardID: novo.id) == "831", "CVV guardado no cofre, nao no banco")
check(try await repos.cards.fetchPreferences(for: novo.id) == .defaults, "cartao novo ja tem preferencias")
check(NewWalletCard(generated: GeneratedTestCard(number: "1", type: "VISA", expiry: "13-2029", cvv: "1", name: nil, address: nil, city: nil, state: nil, zipcode: nil, country: nil)) == nil, "validade invalida nao converte")
await expectThrows(.invalidInput("Número de cartão inválido."), "numero curto") { try await repos.cards.addCard(NewWalletCard(brand: "visa", number: "123", holderName: "A", bank: "B", expiryMonth: 1, expiryYear: 2030, cvv: nil, isVirtual: true)) }
await expectThrows(.invalidInput("Informe o nome do titular."), "titular vazio") { try await repos.cards.addCard(NewWalletCard(brand: "visa", number: "4242424242424242", holderName: " ", bank: "B", expiryMonth: 1, expiryYear: 2030, cvv: nil, isVirtual: true)) }
await expectThrows(.invalidInput("Validade inválida."), "validade invalida") { try await repos.cards.addCard(NewWalletCard(brand: "visa", number: "4242424242424242", holderName: "A", bank: "B", expiryMonth: 13, expiryYear: 2030, cvv: nil, isVirtual: true)) }
check(try await repos.cards.fetchCards().count == 3, "cartoes invalidos nao foram gravados")

try await repos.cards.deleteCard(id: novo.id)
check(try await repos.cards.fetchCards().count == 2 && (try repos.cards.cvv(forCardID: novo.id)) == nil, "excluir remove cartao e CVV")
check(try db.preferences(cardID: novo.id, userID: "demo-user") == nil, "excluir remove preferencias")
let excluidoPeloVM = await vm.deleteCard(id: cartoes[1].id)
check(all(excluidoPeloVM, try await repos.cards.fetchCards().count == 1), "WalletViewModel exclui no banco")

// ===== Conta e transacoes
let conta = try await repos.accounts.fetchAccount()
check(conta.balance == 8640 && conta.currencyCode == "BRL" && conta.bankName == "Nubo Bank", "conta do seed")

let todas = try await repos.transactions.fetchTransactions(limit: nil)
check(todas.count == 18, "18 transacoes no seed: \(todas.count)")
check(todas.first?.merchant == "Netflix" && todas.first?.amount == 12 && todas.first?.direction == .expense && todas.first?.iconName == "netflix", "mais recente primeiro")
check(zip(todas, todas.dropFirst()).allSatisfy { $0.date >= $1.date }, "ordenadas por data")
check(try await repos.transactions.fetchTransactions(limit: 3).map(\.merchant) == ["Netflix", "Paypal", "Paylater"], "limite de 3 (Home)")

let ano = Calendar(identifier: .gregorian).component(.year, from: .now)
let resumo = try await repos.transactions.monthlySummary(year: ano)
let cal = Calendar(identifier: .gregorian)
let doAno = todas.filter { cal.component(.year, from: $0.date) == ano }
check(resumo.count == 12 && resumo.map(\.month) == Array(1...12), "resumo mensal tem 12 meses")
check(resumo.reduce(Decimal(0)) { $0 + $1.income } == doAno.filter { $0.direction == .income }.reduce(Decimal(0)) { $0 + $1.amount }, "soma das entradas confere")
check(resumo.reduce(Decimal(0)) { $0 + $1.expense } == doAno.filter { $0.direction == .expense }.reduce(Decimal(0)) { $0 + $1.amount }, "soma das saidas confere")
check(resumo[0].id == ano * 100 + 1 && resumo[0].net == resumo[0].income - resumo[0].expense, "id e liquido do mes")
let faixa = try await repos.transactions.fetchTransactions(from: Date().addingTimeInterval(-3 * 86400 - 3600), to: Date().addingTimeInterval(60))
check(faixa.count == 3, "consulta por periodo: \(faixa.count)")

let despesa = try await repos.transactions.addTransaction(NewTransaction(merchant: "Padaria", detail: "Café", amount: Decimal(string: "50.50")!, direction: .expense))
check(try await repos.accounts.fetchAccount().balance == Decimal(string: "8589.50")!, "despesa debita o saldo")
_ = try await repos.transactions.addTransaction(NewTransaction(merchant: "Reembolso", detail: "Estorno", amount: 10.5, direction: .income))
check(try await repos.accounts.fetchAccount().balance == 8600, "entrada credita o saldo")
check(despesa.amount == Decimal(string: "50.5")! && despesa.category == "Geral", "valores guardados em centavos")
await expectThrows(.invalidAmount, "transacao zerada") { try await repos.transactions.addTransaction(NewTransaction(merchant: "x", detail: "x", amount: 0, direction: .expense)) }
check(try await repos.transactions.fetchTransactions(limit: nil).count == 20, "transacao invalida nao foi gravada")

// ===== Transferencias
let antesNotif = try await repos.notifications.unreadCount()
let transf = try await repos.transfers.transfer(NewTransfer(destinationName: "Marina Souza", destinationAccount: "0001-9", amount: 100, note: "Aluguel"))
check(transf.status == .completed && transf.amount == 100 && transf.note == "Aluguel", "transferencia concluida")
check(try await repos.accounts.fetchAccount().balance == 8500, "transferencia debita o saldo")
let aposTransf = try await repos.transactions.fetchTransactions(limit: nil)
check(aposTransf.count == 21 && aposTransf.contains { $0.merchant == "Marina Souza" && $0.category == "Transferência" }, "transferencia gera transacao")
check(try await repos.notifications.unreadCount() == antesNotif + 1, "transferencia gera notificacao")
check(try await repos.notifications.fetchNotifications().first?.message.contains("Marina Souza") == true, "texto da notificacao")
check(try await repos.transfers.fetchTransfers().count == 1, "lista de transferencias")
await expectThrows(.insufficientFunds, "saldo insuficiente") { try await repos.transfers.transfer(NewTransfer(destinationName: "Joao", destinationAccount: "1", amount: 1_000_000)) }
await expectThrows(.invalidAmount, "valor invalido") { try await repos.transfers.transfer(NewTransfer(destinationName: "Joao", destinationAccount: "1", amount: -5)) }
await expectThrows(.invalidInput("Informe o destinatário."), "sem destinatario") { try await repos.transfers.transfer(NewTransfer(destinationName: "  ", destinationAccount: "1", amount: 5)) }
check(all(try await repos.accounts.fetchAccount().balance == 8500, try await repos.transactions.fetchTransactions(limit: nil).count == 21, try await repos.transfers.fetchTransfers().count == 1, try await repos.notifications.unreadCount() == antesNotif + 1), "transferencia recusada nao deixa rastro")

// ===== Notificacoes
let notifs = try await repos.notifications.fetchNotifications()
check(notifs.count == 6 && zip(notifs, notifs.dropFirst()).allSatisfy { $0.date >= $1.date }, "6 notificacoes ordenadas")
let naoLida = notifs.first(where: { !$0.isRead })!
try await repos.notifications.markAsRead(id: naoLida.id)
check(try await repos.notifications.unreadCount() == antesNotif, "marcar uma como lida")
try await repos.notifications.markAllAsRead()
check(try await repos.notifications.unreadCount() == 0, "marcar todas como lidas")
await expectThrows(.notFound("a notificação"), "notificacao inexistente") { try await repos.notifications.markAsRead(id: "nao-existe") }
let criada = try await repos.notifications.addNotification(title: "Teste", message: "Mensagem", amount: 7.25, direction: .income)
check(all(criada.amount == Decimal(string: "7.25")!, criada.direction == .income, !criada.isRead, try await repos.notifications.unreadCount() == 1), "criar notificacao")

// ===== Solicitacao de cartao fisico
check(try await repos.cardRequests.openRequest() == nil, "sem solicitacao aberta")
let pedido = try await repos.cardRequests.requestPhysicalCard(forCardID: nil)
check(all(pedido.status == .requested, try await repos.cardRequests.openRequest()?.id == pedido.id), "primeira solicitacao")
await expectThrows(.duplicateOpenCardRequest, "segunda solicitacao") { try await repos.cardRequests.requestPhysicalCard(forCardID: nil) }
_ = try await repos.cardRequests.updateStatus(id: pedido.id, status: .processing)
await expectThrows(.duplicateOpenCardRequest, "em processamento ainda bloqueia") { try await repos.cardRequests.requestPhysicalCard(forCardID: nil) }
_ = try await repos.cardRequests.updateStatus(id: pedido.id, status: .cancelled)
check(try await repos.cardRequests.openRequest() == nil, "cancelada nao esta aberta")
await expectThrows(.notFound("o cartão"), "solicitacao para cartao inexistente") { try await repos.cardRequests.requestPhysicalCard(forCardID: "nao-existe") }
let segundo = try await repos.cardRequests.requestPhysicalCard(forCardID: visa)
check(all(segundo.cardID == visa, try await repos.cardRequests.fetchRequests().count == 2), "nova solicitacao apos cancelar")
_ = try await repos.cardRequests.updateStatus(id: segundo.id, status: .delivered)
check(try await repos.cardRequests.openRequest() == nil, "entregue fecha a solicitacao")
await expectThrows(.notFound("a solicitação"), "status de solicitacao inexistente") { try await repos.cardRequests.updateStatus(id: "x", status: .shipped) }

// ===== Sessao, isolamento por usuario e exclusao de conta
let demoCartoes = try await repos.cards.fetchCards().count
try await repos.session.signIn(UserProfile(id: "uid-maria", name: "Maria", email: "maria@x.com", provider: .google))
check(all(try await repos.session.isSignedIn(), try await repos.session.currentUser()?.name == "Maria"), "login")
check(all(try await repos.cards.fetchCards().isEmpty, try await repos.transactions.fetchTransactions(limit: nil).isEmpty, try await repos.notifications.fetchNotifications().isEmpty), "novo usuario comeca vazio")
check(try await repos.accounts.fetchAccount().balance == 0, "conta nova com saldo zero")
let cartaoMaria = try await repos.cards.addCard(NewWalletCard(generated: resposta.cards![1])!)
check(all(cartaoMaria.number.hasSuffix("5059"), try repos.cards.cvv(forCardID: cartaoMaria.id) == "610"), "cartao da Maria")
await expectThrows(.insufficientFunds, "Maria sem saldo") { try await repos.transfers.transfer(NewTransfer(destinationName: "x", destinationAccount: "1", amount: 1)) }
_ = try await repos.transactions.addTransaction(NewTransaction(merchant: "Salário", detail: "", amount: 500, direction: .income))
_ = try await repos.cardRequests.requestPhysicalCard(forCardID: cartaoMaria.id)
let atualizado = try await repos.session.updateProfile(UserProfile(id: "uid-maria", name: " Maria Silva ", email: "ms@x.com", provider: .google, avatarData: Data([1, 2, 3])))
check(atualizado.name == "Maria Silva" && atualizado.email == "ms@x.com" && atualizado.avatarData == Data([1, 2, 3]), "atualizar perfil")
await expectThrows(.invalidInput("Informe o nome."), "perfil sem nome") { try await repos.session.updateProfile(UserProfile(id: "uid-maria", name: " ", email: "", provider: .google)) }

try await repos.session.signOut()
check(all(try await repos.session.isSignedIn() == false, try await repos.cards.fetchCards().count == demoCartoes), "logout volta ao demo")
await expectThrows(.notFound("o cartão"), "demo nao enxerga cartao da Maria") { try await repos.cards.savePreferences(.defaults, for: cartaoMaria.id) }
try await repos.session.signIn(UserProfile(id: "uid-maria", name: "Maria", email: "m@x.com", provider: .google))
check(all(try await repos.cards.fetchCards().count == 1, try await repos.session.currentUser()?.name == "Maria Silva"), "login de novo mantem os dados e o nome")

try await repos.session.deleteAccountData()
check(try await repos.session.isSignedIn() == false, "excluir conta encerra a sessao")
for (nome, quantos) in [
    ("cartoes", try db.context.fetchCount(FetchDescriptor<CardEntity>(predicate: #Predicate { $0.userID == "uid-maria" }))),
    ("preferencias", try db.context.fetchCount(FetchDescriptor<CardPreferencesEntity>(predicate: #Predicate { $0.userID == "uid-maria" }))),
    ("transacoes", try db.context.fetchCount(FetchDescriptor<TransactionEntity>(predicate: #Predicate { $0.userID == "uid-maria" }))),
    ("solicitacoes", try db.context.fetchCount(FetchDescriptor<CardRequestEntity>(predicate: #Predicate { $0.userID == "uid-maria" }))),
    ("contas", try db.context.fetchCount(FetchDescriptor<AccountEntity>(predicate: #Predicate { $0.userID == "uid-maria" }))),
    ("perfil", try db.context.fetchCount(FetchDescriptor<UserProfileEntity>(predicate: #Predicate { $0.id == "uid-maria" })))
] { check(quantos == 0, "excluir conta apagou \(nome)") }
check((try repos.cards.cvv(forCardID: cartaoMaria.id)) == nil, "excluir conta apagou o CVV")
check(all(try await repos.cards.fetchCards().count == demoCartoes, try await repos.transactions.fetchTransactions(limit: nil).count == 21), "dados do demo intactos")

// ===== Persistencia em disco e seed idempotente
let arquivo = URL(fileURLWithPath: ProcessInfo.processInfo.environment["NUBO_STORE"] ?? "/tmp/nubo_disco.store")
let segredosDisco = InMemoryCardSecretStore()
var bancoA: AppDatabase? = try AppDatabase(storeURL: arquivo, seedDemoData: true, secrets: segredosDisco)
let cartaoDisco = try await bancoA!.repositories.cards.addCard(NewWalletCard(generated: resposta.cards![0])!)
_ = try await bancoA!.repositories.transfers.transfer(NewTransfer(destinationName: "Disco", destinationAccount: "9", amount: 1))
bancoA = nil
let bancoB = try AppDatabase(storeURL: arquivo, seedDemoData: true, secrets: segredosDisco)
let reposB = bancoB.repositories
check(try await reposB.cards.fetchCards().count == 3, "cartoes sobrevivem a reabertura (sem seed duplicado)")
check(try await reposB.transactions.fetchTransactions(limit: nil).count == 19, "transacoes sobrevivem")
check(try await reposB.accounts.fetchAccount().balance == 8639, "saldo sobrevive")
check(try await reposB.cards.fetchCards().contains { $0.id == cartaoDisco.id && $0.number.hasSuffix("1206") }, "cartao novo sobrevive")
check(try await reposB.notifications.unreadCount() == 3, "notificacoes sobrevivem")

// ===== Prova de seguranca: numero completo nunca chega ao arquivo
var bytes = Data()
for sufixo in ["", "-wal", "-shm"] { if let d = try? Data(contentsOf: URL(fileURLWithPath: arquivo.path + sufixo)) { bytes.append(d) } }
check(bytes.count > 10_000, "arquivo do banco lido (\(bytes.count) bytes)")
for pan in ["4609763259081206", "4272120748055059", "4242424242424242"] { check(bytes.range(of: Data(pan.utf8)) == nil, "numero completo \(pan) ausente do arquivo") }
check(bytes.range(of: Data("4609 7632 5908 1206".utf8)) == nil, "numero formatado ausente do arquivo")

// ===== Keychain real
let servico = "app.nubo.teste.\(UUID().uuidString)"
let cofre = KeychainCardSecretStore(service: servico)
do {
    try cofre.saveCVV("999", forCardID: "k1")
    check(try cofre.cvv(forCardID: "k1") == "999", "keychain grava e le")
    try cofre.saveCVV("888", forCardID: "k1")
    check(try cofre.cvv(forCardID: "k1") == "888", "keychain atualiza")
    check(try cofre.cvv(forCardID: "outro") == nil, "keychain devolve nil se nao existe")
    try cofre.deleteCVV(forCardID: "k1")
    check(try cofre.cvv(forCardID: "k1") == nil, "keychain apaga")
    try cofre.deleteCVV(forCardID: "k1")
    check(true, "apagar inexistente nao falha")
} catch { check(false, "keychain: \(error)") }

print("OK: \(ok)  FALHAS: \(falhas)")
