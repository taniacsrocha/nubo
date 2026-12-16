# Guia da equipe: banco de dados do Nubo

Este guia é para **todo o grupo**. Explica o que foi feito no banco, como ele funciona, o que ele não faz, como acrescentar coisas novas e para que serve a pasta `docs/verificacao`.

Para o detalhamento técnico de cada tabela e de cada operação, veja também [BANCO_DE_DADOS.md](./BANCO_DE_DADOS.md).

**Responsável pelo banco:** Antonio (branch `feature/nobu-database`).

---

## 1. Em uma página

- O app agora tem um **banco de dados local**: os dados ficam salvos no aparelho e **continuam lá depois de fechar o app**.
- A tecnologia é **SwiftData** (a mesma do curso). Por baixo, ela grava em um arquivo **SQLite**.
- As telas **não falam com o banco diretamente**. Elas pedem os dados a **repositórios**, que devolvem valores simples (structs).
- **Número completo do cartão e CVV não estão no banco.** O cartão guarda só os 4 últimos dígitos, e o CVV fica no **Keychain** do iOS.
- Os dados são **por usuário** (separados pelo id do Firebase). Antes do login, vale um usuário de demonstração (`demo-user`) com dados de exemplo.
- Já estão prontas as tabelas de **todas** as telas do Figma: perfil, conta/saldo, cartões, preferências do cartão, transações, transferências, notificações e solicitação de cartão físico. **Cada dono de tela só precisa conectar a sua tela** ao repositório certo.

---

## 2. O que mudou no repositório

| O quê | Onde | Para quê |
|---|---|---|
| Camada do banco | `walletapp/walletapp/Persistence/` | tabelas, repositórios, cofre do CVV, dados de demonstração |
| Tela de teste do banco | `Persistence/Debug/DatabaseDebugView.swift` | testar o banco sem depender das outras telas (só em DEBUG) |
| Ligação com a Home | `Views/HomeView.swift` (1 linha) | a Home passa a usar o banco em vez do mock |
| Capability Keychain Sharing | `walletapp/walletapp.entitlements` e `CODE_SIGN_ENTITLEMENTS` no `project.xcproj` | permitir o uso do Keychain (ver a seção 6) |
| Só iPhone e iPad | `SUPPORTED_PLATFORMS` e `TARGETED_DEVICE_FAMILY` no `project.xcproj` | o app é mobile; acaba o erro do UIKit ao escolher "My Mac" |
| Documentação | `docs/BANCO_DE_DADOS.md` e este guia | explicações |
| Verificação automática | `docs/verificacao/` | testar o banco fora do Xcode (ver a seção 9) |

O contrato `WalletCardRepository` (em `ViewModels/WalletViewModel.swift`) **não foi alterado**. O código que já existia continua funcionando do mesmo jeito.

---

## 3. Como o banco funciona

```
Tela (View) -> ViewModel -> Repositório (contrato) -> SwiftData/SQLite
                                                   -> Keychain (só o CVV)
```

1. A tela chama um **repositório** (por exemplo, `repos.transactions.fetchTransactions(limit: 3)`).
2. O repositório consulta o banco e devolve **structs simples** (`WalletTransaction`, `WalletCard`...). **A tela nunca recebe os objetos do SwiftData.**
3. Cada operação que grava mais de uma coisa é **atômica**: ou grava tudo, ou nada.

### Como obter os repositórios

```swift
let repos = AppDatabase.shared.repositories

repos.cards          // cartões, preferências, criar/excluir cartão, CVV
repos.session        // login, logout, perfil, excluir conta
repos.accounts       // saldo
repos.transactions   // transações e resumo mensal
repos.transfers      // transferências
repos.notifications  // notificações
repos.cardRequests   // solicitação de cartão físico
```

Todas as operações são `async throws`. Os erros são `WalletDatabaseError`, e `error.localizedDescription` já vem em português, pronto para mostrar ao usuário.

### Usuário e sessão

- Sem login, os dados são do usuário **`demo-user`** ("Italo Rocha", do Figma), com saldo, cartões, transações e notificações de exemplo.
- **Quem faz o login** (Italo) deve chamar, depois que o Firebase confirmar:

```swift
try await repos.session.signIn(
    UserProfile(id: user.uid, name: user.displayName ?? "", email: user.email ?? "", provider: .google)
)
```

- A partir daí, **todos os repositórios passam a mostrar só os dados desse usuário**. Um usuário novo começa **vazio** (saldo zero; os dados de demonstração não são copiados).
- `signOut()` volta ao demo. Os dados de quem saiu **continuam salvos**.

### Onde cada tela se conecta

| Tela / dono | Repositório | Exemplo |
|---|---|---|
| Home (Tania) | `accounts`, `transactions`, `session` | `fetchAccount()`, `fetchTransactions(limit: 3)`, `currentUser()` |
| Meus cartões (Tania) | `cards` (já ligado) | o `WalletViewModel` atual já usa o banco |
| Login e consolidado (Italo) | `session`, `transactions` | `signIn`, `signOut`, `fetchTransactions(from:to:)`, `monthlySummary(year:)` |
| Solicitar cartão (Luara) | `cardRequests` | `requestPhysicalCard(forCardID:)`, `openRequest()` |
| Animação e CVV (Lucas) | `cards` | `addCard(NewWalletCard(generated:))`, `cvv(forCardID:)` |
| Stats | `transactions` | `monthlySummary(year:)` devolve 12 meses |
| Transfer | `transfers` | `transfer(NewTransfer(...))` |
| Notificações | `notifications` | `fetchNotifications()`, `unreadCount()`, `markAsRead` |
| Perfil / Configurações | `session` | `updateProfile`, `deleteAccountData()` |

---

## 4. Valores que a tela recebe (e as armadilhas)

- **Dinheiro:** o banco guarda **centavos (Int)**. As telas recebem `Decimal`. Para mostrar: `Money.format(valor, currencyCode: "BRL")`. **Nunca use `Double` para dinheiro.**
- **Número do cartão:** a tela recebe `•••• •••• •••• 4242`. `lastFourDigits` continua funcionando.
- **CVV:** o `WalletCard` sempre tem `cvv = ""`. Para exibir, use `try repos.cards.cvv(forCardID: card.id)`. Se vier `nil`, mostre "indisponível".
- **Validade:** o `WalletCard.expiry` vem como `MM/AA` (por exemplo, `08/29`). A API CardGenr manda `MM/AAAA`. Use `NewWalletCard(generated:)`, que converte.
- **Status do cartão:** `Ativo` ou `Bloqueado`. Ele muda sozinho quando as preferências mudam (`isBlocked`).
- **Transação:** `amount` é sempre **positivo**. Quem diz se entrou ou saiu é `direction` (`.income` ou `.expense`).

---

## 5. Restrições e regras do banco

Estas regras são **garantidas pelo código** e cobertas por testes:

| Regra | Efeito para a sua tela |
|---|---|
| Sem número completo nem CVV no banco | não dá para ler o número completo de um cartão salvo |
| Só **uma solicitação de cartão físico aberta** por usuário | a 2ª recebe `WalletDatabaseError.duplicateOpenCardRequest` |
| Transferência exige **saldo suficiente** | `insufficientFunds`; nada é gravado |
| Valor zero ou negativo é recusado | `invalidAmount` |
| Transferência concluída debita o saldo, cria a transação e a notificação | tudo ou nada |
| Dados de um usuário **nunca aparecem** para outro | não precisa filtrar na tela |
| Excluir cartão apaga preferências e CVV | |
| Excluir conta apaga **tudo** do usuário | cartões, transações, transferências, notificações, solicitações, conta, perfil e CVVs |
| Login repetido **não sobrescreve** nome e avatar editados no app | |

**Limitações conhecidas:**

- **Os dados ficam no aparelho.** Dois aparelhos ou dois usuários **não compartilham** informação. Se o grupo quiser um banco compartilhado, o caminho é o Firestore (seção 8 do `BANCO_DE_DADOS.md`).
- `addTransaction` **não bloqueia saldo negativo** (ele registra um fato, como uma compra). Quem precisa bloquear por saldo usa `transfer`.
- O saldo é um valor guardado, mantido pelos repositórios. Não grave nele por fora.
- O banco **não conversa com o Firebase**: quem confirma login e quem reautentica para excluir conta são as telas de vocês.
- Não existe campo de **endereço de entrega, tarifa ou prazo** do cartão físico (o planejamento diz para não inventar). Quando o produto definir, acrescenta-se.
- A moeda é guardada em cada conta (`BRL`). **Como exibir** (símbolo e idioma) é decisão de produto.
- Nada disso foi testado em **iPhone físico** nem com o login Google passando pelo banco; os testes foram no simulador e no Mac.

---

## 6. Keychain e a capability "Keychain Sharing"

**Por quê:** o iOS só deixa o app usar o Keychain se o app tiver essa capability. Sem ela, todo acesso falha com o erro **-34018** ("A required entitlement is not present"). Isso afeta:

- o **CVV dos cartões**, que o banco guarda no Keychain;
- o **login do Firebase**, que não consegue lembrar a sessão (o log mostra `Error loading saved user ... -34018`).

**O que cada pessoa deve fazer:**

1. Dar `git pull` na `develop` (ou na branch que trouxer estas mudanças).
2. Abrir o projeto e rodar em um **simulador de iPhone**. **Não é preciso ativar a capability de novo**: ela já está no projeto.
3. **Não usar "My Mac"** como destino.
4. Se o Xcode pedir um Team, escolha um, mas **não faça commit** da mudança que ele gravar no `project.xcproj` (ela contém o ID de cada pessoa e gera conflito).

**Como confirmar que funciona:**

- No Console do Xcode, ao abrir o app, **não** deve aparecer `-34018`.
- Na tela de teste do banco, o campo **"Cofre do CVV"** mostra **Keychain**.

**Se alguém ficar sem a capability:** nada quebra. O banco continua em disco; só o CVV some ao fechar o app, e a tela de teste mostra um aviso laranja.

---

## 7. Como testar o banco (tela de teste)

Existe uma tela só para DEBUG: `Persistence/Debug/DatabaseDebugView.swift`. Ela lê e grava no banco de verdade e mostra o resultado de cada ação.

**No Canvas do Xcode (rápido):** abra o arquivo, abra o Canvas (Option+Cmd+Enter) e escolha um simulador de iPhone. Há dois previews: "Banco em disco" e "Banco em memória".

**Como app no simulador (para testar fechar e reabrir):**

1. Em `MyApp.swift`, troque **temporariamente** `ContentView()` por `DatabaseDebugView()`.
2. Rode (Cmd+R), faça os testes, pare e rode de novo para ver que os dados continuam.
3. **Desfaça a troca antes de qualquer commit.**

O que a tela testa: entrar e sair, bloquear e desbloquear cartão, excluir cartão, gerar cartão (API ou offline), registrar despesa e entrada, transferir (inclusive uma recusada), notificações, solicitação de cartão físico (inclusive a duplicada) e apagar os dados do usuário.

---

## 8. Como acrescentar coisas novas ao banco

**Regras de ouro antes de mexer:**

1. **Nunca grave número completo de cartão nem CVV.**
2. **Todo dado novo tem `userID`** e toda consulta filtra por ele.
3. **Dinheiro sempre em centavos (`Int`).**
4. **A tela não recebe o objeto do SwiftData.** Crie um struct em `Domain/`.
5. **Não altere os contratos que já existem** (`WalletCardRepository` em especial). Crie contratos novos.
6. Depois de mexer, **rode a verificação** (seção 9) e atualize o `BANCO_DE_DADOS.md`.

### 8.1 Acrescentar um campo a uma tabela existente

Exemplo: apelido do cartão.

1. Em `Entities/CardEntities.swift`, na `CardEntity`: `var nickname: String = ""`. **O valor padrão é obrigatório**: é ele que permite abrir um banco criado antes, sem apagar nada.
2. Se a tela precisa do campo, acrescente-o ao struct que ela recebe (com valor padrão) e preencha-o no mapeamento (`walletCard` na entidade).
3. Faça o repositório gravar o campo (em `SwiftDataWalletCardRepository`).
4. Acrescente uma checagem em `docs/verificacao/main.swift`.
5. Atualize a tabela no `BANCO_DE_DADOS.md`.

**Renomear ou remover um campo** é diferente: pede uma migração planejada. Durante o desenvolvimento, **apague o app do simulador** para recriar o banco.

### 8.2 Criar uma tabela nova

Exemplo: contatos para transferência.

**1. A entidade** (em `Entities/`):

```swift
@Model
final class ContactEntity {
    @Attribute(.unique) var id: String
    var userID: String
    var name: String
    var accountNumber: String

    init(id: String = UUID().uuidString, userID: String, name: String, accountNumber: String) {
        self.id = id
        self.userID = userID
        self.name = name
        self.accountNumber = accountNumber
    }
}
```

**2. O struct que a tela recebe** (em `Domain/WalletDomain.swift`):

```swift
nonisolated struct Contact: Identifiable, Hashable, Sendable {
    let id: String
    let name: String
    let accountNumber: String
}
```

**3. O contrato** (em `Repositories/RepositoryProtocols.swift`):

```swift
protocol ContactRepository: Sendable {
    func fetchContacts() async throws -> [Contact]
    func addContact(name: String, accountNumber: String) async throws -> Contact
}
```

**4. O repositório** (arquivo novo em `Repositories/`):

```swift
@MainActor
final class SwiftDataContactRepository: ContactRepository {
    private let db: AppDatabase
    init(database: AppDatabase) { db = database }

    func fetchContacts() async throws -> [Contact] {
        let userID = try db.activeUserID()
        let descriptor = FetchDescriptor<ContactEntity>(
            predicate: #Predicate { $0.userID == userID },
            sortBy: [SortDescriptor(\.name)]
        )
        return try db.context.fetch(descriptor).map { Contact(id: $0.id, name: $0.name, accountNumber: $0.accountNumber) }
    }

    func addContact(name: String, accountNumber: String) async throws -> Contact {
        let userID = try db.activeUserID()
        let entity = ContactEntity(userID: userID, name: name, accountNumber: accountNumber)
        db.context.insert(entity)
        try db.save()                       // grava e desfaz tudo se falhar
        return Contact(id: entity.id, name: name, accountNumber: accountNumber)
    }
}
```

**5. Os três lugares que não podem ser esquecidos:**

| Onde | O que fazer | Se esquecer |
|---|---|---|
| `AppDatabase.schema` (em `AppDatabase.swift`) | acrescentar `ContactEntity.self` | a tabela não é criada |
| `WalletRepositories` (em `AppDatabase.swift`) | acrescentar `let contacts` e criá-lo no `init` | a tela não consegue obter o repositório |
| `deleteAccountData()` (em `SwiftDataSessionRepository.swift`) | acrescentar `try context.delete(model: ContactEntity.self, where: #Predicate { $0.userID == userID })` | **a exclusão de conta deixa dados do usuário para trás** |

**6. Testes e documentação:** acrescente checagens em `docs/verificacao/main.swift` (inclusive "excluir conta apaga os contatos") e atualize o `BANCO_DE_DADOS.md`. O `rodar.sh` imprime as colunas de **todas** as tabelas, então confira que não apareceu nada sensível.

### 8.3 Nova operação em uma tabela existente

- Se o contrato é **novo** (como `TransactionRepository`), acrescente o método ao protocolo e implemente.
- Se o contrato é **antigo e de outra pessoa** (`WalletCardRepository`), **não mude as assinaturas**. Crie um contrato novo (como foi feito com `WalletCardManaging` para `addCard`).
- Use `try db.save()` no final, **uma vez**, para a operação ser atômica.

### 8.4 Dados de demonstração

Para os dados de exemplo (apresentação), acrescente em `Seed/DemoSeed.swift`. Eles só são criados quando o `demo-user` ainda não existe. Para ver o seed novo no simulador, **apague o app** e rode de novo.

### 8.5 Trocar por Firestore

Está descrito na seção 8 do `BANCO_DE_DADOS.md`: criar implementações novas **dos mesmos contratos**, sem mexer nas telas. O CVV continua fora do Firestore.

---

## 9. A pasta `docs/verificacao`

**O que é:** um **teste automático do banco** que roda fora do Xcode. Tem dois arquivos:

- `rodar.sh`: o script que você executa.
- `main.swift`: o programa com as **~100 checagens**.

**O que o script faz, passo a passo:**

1. Cria uma pasta temporária.
2. Copia para lá a camada do banco (`Persistence/`) e os modelos que ela usa (`WalletCard`, `GeneratedTestCard`, `WalletViewModel`).
3. Compila tudo junto com o `main.swift`.
4. Roda as checagens e imprime `OK: N  FALHAS: 0` (ou as linhas `FALHOU: ...`).
5. Abre o arquivo SQLite que foi gravado e **lista as colunas de todas as tabelas**, para provar que não há CVV nem número completo.
6. Apaga a pasta temporária. **Nada é gravado no repositório.**

**Como rodar:**

```bash
./docs/verificacao/rodar.sh
```

Leva cerca de um minuto. Precisa do Xcode instalado em `/Applications/Xcode.app` (ou da variável `DEVELOPER_DIR` apontando para ele).

**O que ele verifica:** seed, cartões, preferências, bloqueio e exclusão, criação de cartão a partir do JSON da CardGenr, transações e resumo mensal, transferências (inclusive as recusadas), notificações, cartão físico (inclusive a duplicada), isolamento entre usuários, login, logout e exclusão de conta, persistência em disco, Keychain, e a prova de segurança no arquivo.

**O que ele não verifica:** telas e visual, iPhone físico, a chamada de rede à CardGenr (ele usa um JSON de exemplo) e o login Google.

**Por que existe (e por que não é um "Unit Test" do Xcode):** o projeto não tem um alvo de testes, e criar um mudaria o arquivo do projeto, que é compartilhado e gera conflito. Fica em `docs/`, **fora** da pasta `walletapp/`, então o Xcode **não o compila** dentro do app.

**Quando rodar:** sempre que alguém mexer em `Persistence/` ou nos modelos que ela usa (`WalletCard`, `CardPreferences`, `GeneratedTestCard`, `WalletViewModel`), **antes de abrir o PR para a `develop`**.

**O que fazer com ele:**

- **Não apague.** É o que avisa quando uma mudança quebra o banco.
- Se aparecer `FALHOU`, **não faça o merge** até entender o motivo.
- Quando acrescentar uma tabela ou regra, **acrescente checagens no `main.swift`**. Use `check(condição, "descrição")` e, para testar erros, `expectThrows(.erroEsperado, "descrição") { ... }`.
- Se o código do banco passar a depender de **outro arquivo do app**, o script não o copia sozinho: acrescente uma linha `cp` no `rodar.sh` (o sinal é um erro `cannot find ... in scope`).

---

## 10. Problemas comuns

| O que aconteceu | Causa e solução |
|---|---|
| `Unable to resolve module dependency: 'UIKit'` | o destino está em "My Mac". Escolha um simulador de iPhone. |
| `-34018` no console | falta a capability de Keychain: faça `git pull` e confira o `walletapp.entitlements`. |
| "Banco: MEMÓRIA (fallback)" na tela de teste | o arquivo do banco não abriu (por exemplo, o modelo mudou). **Apague o app do simulador.** O motivo aparece na tela. |
| "Cofre do CVV: só memória" | Keychain indisponível: o CVV não persiste. Veja a seção 6. |
| Os dados de exemplo não mudaram depois de editar o seed | o seed só roda uma vez. Apague o app. |
| Um campo novo quebrou o banco | faltou o **valor padrão** no campo novo (seção 8.1). |
| Uma tabela nova não aparece | faltou acrescentar a entidade em `AppDatabase.schema`. |
| A tela mostra o CVV vazio | o `WalletCard.cvv` é sempre vazio de propósito: use `cvv(forCardID:)`. |

**Para ver o arquivo do banco no simulador:**

```bash
find ~/Library/Developer/CoreSimulator/Devices -name "NuboWallet.store" 2>/dev/null
sqlite3 "<caminho>" ".tables"
```

---

## 11. Checklist rápido

- [ ] `git pull` e rodar em um **simulador de iPhone**.
- [ ] Confirmar que **não** aparece `-34018` no console.
- [ ] Conectar a minha tela ao repositório certo (seção 3).
- [ ] Se eu precisar de um dado novo, seguir a seção 8 e **rodar `./docs/verificacao/rodar.sh`** antes do PR.
- [ ] **Nunca** gravar número completo de cartão ou CVV no banco.
