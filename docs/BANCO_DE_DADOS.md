# Banco de dados do Nubo

Documento para a equipe. Explica o que existe, como usar cada parte, quais regras o banco garante e como evoluir ou trocar a tecnologia.

- **Tecnologia:** SwiftData (Apple), que grava num arquivo **SQLite** no aparelho.
- **Escolha:** banco local, no mesmo padrão dos projetos do curso. Foi desenhado para ser trocado por um serviço externo (por exemplo, Firestore) sem mexer nas telas (ver a seção 11).
- **Responsável:** Antonio (branch `feature/nobu-database`).
- **Código:** `walletapp/walletapp/Persistence/`.
- **Verificação automática:** `docs/verificacao/rodar.sh` (seção 12).

---

## 1. Visão geral em um minuto

1. As **telas nunca falam com o banco**. Elas chamam **repositórios** (contratos), que devolvem tipos simples (structs).
2. O banco guarda **tudo por usuário**. Antes do login, os dados pertencem ao usuário de demonstração `demo-user`.
3. **Número completo do cartão e CVV não existem no banco.** O cartão guarda só os 4 últimos dígitos. O CVV fica no **Keychain** do iOS.
4. Dinheiro é guardado em **centavos (inteiro)**, e as telas recebem `Decimal`.
5. Operações com mais de uma gravação (por exemplo, transferência) são **atômicas**: ou tudo é gravado, ou nada.

```mermaid
flowchart LR
    V[Views / ViewModels da equipe] --> P[Repositórios: protocolos]
    P --> R[Repositórios SwiftData]
    R --> D[(SQLite via SwiftData)]
    R --> K[(Keychain: CVV)]
```

---

## 2. Como usar (o essencial)

Quando o banco estiver ligado ao app (ver a seção 10), todos os repositórios saem de um único ponto:

```swift
let repos = AppDatabase.shared.repositories

repos.cards          // cartões, preferências, criar e excluir cartão, CVV
repos.session        // login, logout, perfil, excluir conta
repos.accounts       // saldo
repos.transactions   // transações e resumo mensal
repos.transfers      // transferências
repos.notifications  // notificações
repos.cardRequests   // solicitação de cartão físico
```

Todas as operações são `async throws`. Os erros são do tipo `WalletDatabaseError`, com mensagem pronta em português (`error.localizedDescription`).

### Exemplos por pessoa

**Tania (Home e Meus cartões)**

```swift
let conta = try await repos.accounts.fetchAccount()                 // saldo, banco e moeda
let recentes = try await repos.transactions.fetchTransactions(limit: 3)
let nome = try await repos.session.currentUser()?.name               // saudação
```

O `WalletViewModel` atual **já funciona** com o banco: ele só recebe `repos.cards` no lugar do mock.

**Italo (login e consolidado de transações)**

```swift
// Depois que o Firebase confirmar o login:
try await repos.session.signIn(
    UserProfile(id: user.uid, name: user.displayName ?? "", email: user.email ?? "", provider: .google)
)

try await repos.session.signOut()

// Consolidado e gráfico (Stats)
let doMes = try await repos.transactions.fetchTransactions(from: inicio, to: fim)
let totais = try await repos.transactions.monthlySummary(year: 2026)   // sempre 12 meses
```

**Luara (solicitar cartão e "seu cartão")**

```swift
do {
    let pedido = try await repos.cardRequests.requestPhysicalCard(forCardID: cartao.id)
} catch WalletDatabaseError.duplicateOpenCardRequest {
    // já existe uma solicitação em andamento
}
let aberta = try await repos.cardRequests.openRequest()               // nil se não houver
```

**Lucas (animação e CVV)**

```swift
// Ao gerar um cartão com a API CardGenr:
if let novo = NewWalletCard(generated: cartaoDaApi) {
    let cartao = try await repos.cards.addCard(novo)                  // o CVV vai para o Keychain
}

// Ao exibir o CVV:
let cvv = try repos.cards.cvv(forCardID: cartao.id)                   // nil = indisponível neste aparelho
```

**Quem fizer Configurações, Perfil e Notificações**

```swift
let perfil = try await repos.session.updateProfile(perfilEditado)     // nome, e-mail e avatar
try await repos.session.deleteAccountData()                           // tela "Deletar conta"

let lista = try await repos.notifications.fetchNotifications()        // mais recentes primeiro
let naoLidas = try await repos.notifications.unreadCount()
try await repos.notifications.markAsRead(id: lista[0].id)
try await repos.notifications.markAllAsRead()
```

---

## 3. Tabelas

Todas as tabelas têm `userID` (exceto o perfil, em que o `id` já é o usuário). Os relacionamentos são feitos **por id** (texto), não por relacionamento do SwiftData. Isso simplifica a troca por outro banco.

```mermaid
erDiagram
    UserProfile ||--o{ Account : possui
    UserProfile ||--o{ Card : possui
    UserProfile ||--o{ Transaction : possui
    UserProfile ||--o{ Transfer : possui
    UserProfile ||--o{ Notification : recebe
    UserProfile ||--o{ CardRequest : solicita
    Card ||--o| CardPreferences : "1 para 1"
    Account ||--o{ Transaction : movimenta
    Transfer ||--o| Transaction : gera
    CardRequest }o--o| Card : "opcional"
    Session }o--o| UserProfile : "usuário ativo"
```

### UserProfile (`UserProfileEntity`)

| Campo | Tipo | Observação |
|---|---|---|
| `id` | texto, único | uid do Firebase, ou `demo-user` |
| `name`, `email` | texto | |
| `providerRaw` | texto | `google`, `apple`, `email` ou `local` |
| `avatarData` | dados, opcional | armazenado fora da linha (`externalStorage`) |
| `createdAt`, `lastLoginAt` | data | |

### Session (`SessionEntity`)

Uma única linha (`key = "current"`) que diz qual usuário está ativo neste aparelho.

| Campo | Tipo | Observação |
|---|---|---|
| `key` | texto, único | sempre `current` |
| `userID` | texto, opcional | `nil` = ninguém entrou (usa o demo) |
| `signedInAt` | data, opcional | |

### Account (`AccountEntity`)

| Campo | Tipo | Observação |
|---|---|---|
| `id` | texto, único | `<userID>-main` |
| `userID`, `bankName` | texto | banco padrão: `Nubo Bank` |
| `currencyCode` | texto | `BRL`. **A moeda é explícita** para evitar a confusão ₦ / $ / R$ do Figma |
| `balanceCents` | inteiro | saldo em centavos |
| `updatedAt` | data | |

### Card (`CardEntity`)

| Campo | Tipo | Observação |
|---|---|---|
| `id` | texto, único | UUID |
| `userID` | texto | |
| `brand` | texto | `visa`, `mastercard`, ... em minúsculas |
| `last4` | texto | **só os 4 últimos dígitos** |
| `holderName`, `bank` | texto | |
| `expiryMonth`, `expiryYear` | inteiros | ano com 4 dígitos |
| `status` | texto | `Ativo` ou `Bloqueado` |
| `isVirtual` | booleano | |
| `createdAt` | data | |

**Não existe coluna de número completo nem de CVV.** Isso foi verificado no arquivo SQLite (seção 12).

### CardPreferences (`CardPreferencesEntity`)

| Campo | Tipo | Observação |
|---|---|---|
| `cardID` | texto, único | 1 linha por cartão |
| `userID` | texto | |
| `onlinePayments` | booleano | padrão: sim |
| `contactlessPayments` | booleano | padrão: não |
| `atmWithdrawals` | booleano | padrão: sim |
| `isBlocked` | booleano | ao mudar, o `status` do cartão acompanha |
| `updatedAt` | data | |

### Transaction (`TransactionEntity`)

| Campo | Tipo | Observação |
|---|---|---|
| `id` | texto, único | UUID |
| `userID`, `accountID` | texto | |
| `cardID` | texto, opcional | |
| `merchant`, `detail` | texto | por exemplo, `Netflix` e `Month subscription` |
| `amountCents` | inteiro | **sempre positivo** |
| `directionRaw` | texto | `income` (entrada) ou `expense` (saída) |
| `category` | texto | por exemplo, `Assinaturas`, `Renda` |
| `iconName` | texto, opcional | nome de imagem do catálogo (`netflix`, `paypal_logo`, `paylater`) |
| `date` | data | |

### Transfer (`TransferEntity`)

| Campo | Tipo | Observação |
|---|---|---|
| `id` | texto, único | |
| `userID`, `accountID` | texto | |
| `transactionID` | texto, opcional | transação gerada |
| `destinationName`, `destinationAccount` | texto | |
| `amountCents` | inteiro | |
| `statusRaw` | texto | `completed` ou `failed` |
| `note` | texto, opcional | |
| `createdAt` | data | |

### Notification (`NotificationEntity`)

| Campo | Tipo | Observação |
|---|---|---|
| `id` | texto, único | |
| `userID` | texto | |
| `title`, `message` | texto | |
| `amountCents` | inteiro, opcional | |
| `directionRaw` | texto, opcional | `income` ou `expense` |
| `date` | data | |
| `isRead` | booleano | padrão: não lida (alimenta "New" e "Recent" do Figma) |

### CardRequest (`CardRequestEntity`)

| Campo | Tipo | Observação |
|---|---|---|
| `id` | texto, único | |
| `userID` | texto | |
| `cardID` | texto, opcional | |
| `statusRaw` | texto | `requested`, `processing`, `shipped`, `delivered` ou `cancelled` |
| `createdAt`, `updatedAt` | data | |

Endereço de entrega, tarifa e prazo **não foram criados**, porque o planejamento diz para não inventar essas regras. Quando o produto definir, basta acrescentar campos com valor padrão.

### Tela Stats (gráfico de renda)

Não tem tabela. O gráfico é calculado a partir de `Transaction` por `monthlySummary(year:)`, que devolve os 12 meses (com zero nos meses sem movimento), com entradas, saídas e o líquido de cada mês.

---

## 4. Contratos (protocolos)

| Contrato | Para quê | Operações |
|---|---|---|
| `WalletCardRepository` (**original, sem alteração**, em `WalletViewModel.swift`) | Cartões e preferências | `fetchCards`, `fetchPreferences`, `savePreferences`, `deleteCard` |
| `WalletCardManaging` | Criar cartão | `addCard` |
| `SessionRepository` | Usuário e sessão | `currentUser`, `isSignedIn`, `signIn`, `signOut`, `updateProfile`, `deleteAccountData` |
| `AccountRepository` | Saldo | `fetchAccount` |
| `TransactionRepository` | Movimentações | `fetchTransactions(limit:)`, `fetchTransactions(from:to:)`, `addTransaction`, `monthlySummary` |
| `TransferRepository` | Transferências | `transfer`, `fetchTransfers` |
| `NotificationRepository` | Notificações | `fetchNotifications`, `unreadCount`, `addNotification`, `markAsRead`, `markAllAsRead` |
| `CardRequestRepository` | Cartão físico | `requestPhysicalCard`, `fetchRequests`, `openRequest`, `updateStatus` |

**Regra de convivência:** o contrato original **não foi alterado**. Operações novas entram em contratos novos. Assim o código existente não deixa de compilar. Se for necessário mudar algo que já existe, combinem no grupo antes.

---

## 5. Regras que o banco garante

| Regra | Onde |
|---|---|
| Número completo do cartão não é gravado, só `last4` | `addCard` |
| CVV é gravado só no Keychain, nunca no SwiftData | `addCard`, `CardSecretStore` |
| Valores em centavos; valor zero ou negativo é recusado (`invalidAmount`) | `addTransaction`, `transfer` |
| Transferência exige saldo suficiente (`insufficientFunds`) e destinatário | `transfer` |
| Transferência concluída debita o saldo, cria a transação e a notificação, em **uma única gravação** | `transfer` |
| Só existe **uma solicitação de cartão físico aberta** por usuário (`requested`, `processing` ou `shipped`) | `requestPhysicalCard` |
| Dados de um usuário não aparecem para outro | todos os repositórios |
| Excluir cartão apaga as preferências e o CVV | `deleteCard` |
| Bloquear cartão muda o `status` para `Bloqueado`; desbloquear volta para `Ativo` | `savePreferences` |
| Excluir conta apaga cartões, preferências, transações, transferências, notificações, solicitações, conta, perfil e CVVs do usuário | `deleteAccountData` |
| Falha na gravação desfaz a operação inteira (`rollback`) e devolve `storageFailure` | `AppDatabase.save()` |
| Num login repetido, nome e avatar editados no app são preservados | `signIn` |

**Atenção:** `addTransaction` **não bloqueia** saldo negativo (ele registra um fato, como uma compra no cartão). Quem precisa bloquear por saldo usa `transfer`.

---

## 6. Sessão e usuários

- Antes de qualquer login, o usuário ativo é `demo-user` (com os dados de demonstração).
- Depois do login do Firebase, chame `signIn`. Se for a primeira vez, o perfil e uma conta com **saldo zero** são criados. **Dados de demonstração não são copiados para usuários reais.**
- `signOut` volta ao `demo-user`. Os dados do usuário que saiu **continuam salvos**, e voltam no próximo login.
- `deleteAccountData` apaga tudo do usuário ativo (não pede reautenticação no Firebase; isso é da tela de quem implementar a exclusão da conta).

---

## 7. CVV (decisão do grupo)

O planejamento diz para **não persistir o CVV**, mas o CVV precisa bater com o do cartão. A decisão foi guardá-lo **fora do banco, no Keychain**:

- `addCard` recebe o CVV (opcional) e o salva no Keychain com a chave do cartão.
- Se o `save` do banco falhar, o CVV é removido (não sobra segredo órfão).
- O `WalletCard` que as telas recebem tem sempre `cvv = ""` e o número mascarado (`•••• •••• •••• 4242`).
- Para exibir o CVV, use `repos.cards.cvv(forCardID:)`. Ele devolve `nil` se não houver CVV guardado (por exemplo, em outro aparelho).
- O CVV usa `kSecAttrAccessibleWhenUnlockedThisDeviceOnly`: só com o aparelho desbloqueado e não sai do aparelho por backup.
- Excluir cartão ou conta apaga o CVV.

**Importante:** isso é uma interpretação da regra, porque o Keychain também é persistência. Se o grupo preferir seguir a regra ao pé da letra, basta não passar o CVV no `addCard` (ele fica só na memória da tela). Vale confirmar com a Tania e com o Lucas.

### O Keychain exige a capability "Keychain Sharing"

Sem ela, o iOS recusa qualquer acesso ao Keychain com o erro **-34018** ("A required entitlement is not present"). Isso acontece nos builds do simulador e também afeta o **Firebase Auth** (o log mostra `Error loading saved user when starting up ... -34018`, e a sessão de login não é lembrada).

- **Já ativado no projeto:** a capability foi adicionada (arquivo `walletapp/walletapp.entitlements` e a linha `CODE_SIGN_ENTITLEMENTS` no `project.xcproj`). Quem faz `git pull` já recebe tudo; **não é preciso repetir o passo no Xcode**.
- **Se ninguém ativar:** o banco **continua funcionando em disco**. Só o CVV deixa de ser persistido: ele fica na memória daquela execução. `AppDatabase.shared.secretsFallbackReason` explica o motivo (e a tela de teste mostra um aviso laranja).
- Verificado no simulador (seção 10.1): com a capability, os CVVs sobreviveram a fechar e reabrir o app; sem ela, os dados do banco sobreviveram e o CVV ficou só na memória.

---

## 8. Dados de demonstração

`DemoSeed` cria, uma única vez (quando `demo-user` ainda não existe), a persona "Italo Rocha" do Figma:

- Conta com **R$ 8.640,00**.
- 2 cartões: Visa final 4242 (físico, 08/2029) e Mastercard final 4444 (virtual, 11/2028). CVVs de demonstração `123` e `456`, no Keychain.
- 18 transações: Netflix R$ 12,00, Paypal R$ 10,00 e Paylater R$ 2,00 (iguais à Home), mais salário, mercado e transporte nos 5 meses anteriores (alimentam o gráfico).
- 5 notificações (2 não lidas).

Para **desligar** o seed, mude `seedDemoData: true` para `false` em `AppDatabase.shared`. Os dados são fictícios e servem para desenvolvimento e apresentação.

---

## 9. Valores monetários

- Gravados em **centavos** (`Int`), nunca em `Double`.
- As telas recebem `Decimal` (`amount`), convertido por `Money`.
- `Money.format(_, currencyCode:)` devolve texto em `pt_BR` (por exemplo, `R$ 12,00`).
- Cada conta tem seu `currencyCode`. O símbolo e a moeda de exibição são decisão de produto do grupo.

---

## 10. Ligar o banco ao app

O banco **já está ligado** à Home. A troca foi feita em **um único ponto**, em `HomeView.swift` (o repositório padrão deixou de ser o mock):

```swift
// HomeView.init
let repository = repository ?? MockWalletCardRepository()
// agora é:
let repository = repository ?? AppDatabase.shared.repositories.cards
```

Com isso, a Home e as telas de cartões passam a ler e gravar no banco, sem outra mudança. O `MockWalletCardRepository` continua útil em previews.

As outras telas (transações da Home, Stats, notificações, perfil) passam a usar os demais repositórios quando cada responsável adaptar a sua tela.

### 10.1 Testar no Xcode (tela de teste do banco)

Existe uma tela só para DEBUG, `Persistence/Debug/DatabaseDebugView.swift`, que lê e grava no banco de verdade e mostra o resultado de cada operação. Ela **não muda o app**: só é exibida se você pedir.

**Opção 1: Preview (mais rápido).** Abra `DatabaseDebugView.swift`, abra o Canvas (Option+Cmd+Enter) e escolha um **simulador de iPhone** como destino. Há dois previews: "Banco em disco" e "Banco em memória".

**Opção 2: rodar como app (para testar fechar e reabrir).**
1. Em `MyApp.swift`, troque temporariamente `ContentView()` por `DatabaseDebugView()`.
2. Escolha um simulador de iPhone e rode (Cmd+R).
3. Teste, pare o app, rode de novo e confira que os dados continuam.
4. **Desfaça a troca antes de fazer commit.**

O que cada botão testa:

| Na tela | O que prova |
|---|---|
| Topo: "Banco" e "Cofre do CVV" | se está gravando em disco e se o Keychain está disponível |
| Entrar como Maria Teste / Sair | login, sessão e isolamento: Maria começa vazia, e o demo volta ao sair |
| Cartões (toque / deslize) | bloquear e desbloquear (muda o status), excluir (apaga preferências e CVV) |
| Adicionar cartão da API CardGenr | fluxo completo: API, cartão mascarado e CVV no cofre |
| Adicionar cartão de teste (offline) | o mesmo, sem internet |
| Registrar despesa / entrada | saldo sobe e desce; últimas transações |
| Transferir R$ 50 / R$ 1.000.000 | sucesso (saldo, transação e notificação) e recusa por saldo insuficiente |
| Marcar notificações como lidas | contador de não lidas |
| Solicitar cartão físico (2ª vez) | recusa a duplicada; "Cancelar" libera uma nova |
| Apagar os dados do usuário ativo | exclusão de conta (o seed volta na próxima abertura do app) |

**Ver o arquivo SQLite do simulador:**

```bash
find ~/Library/Developer/CoreSimulator/Devices -name "NuboWallet.store" 2>/dev/null
sqlite3 "<caminho>" "select ZLAST4, ZSTATUS from ZCARDENTITY;"
```

O arquivo fica em `Library/Application Support/NuboWallet.store` dentro do app (verificado).

**Verificação feita no simulador (iPhone 18 Pro):** 3 cartões, 20 transações e saldo R$ 8.565,00 depois das ações; os mesmos valores após fechar e reabrir, e o número completo do cartão ausente do arquivo.

---

## 11. Como trocar por um banco externo (por exemplo, Firestore)

As telas só conhecem os **protocolos** e os **tipos simples** (`WalletCard`, `WalletTransaction` etc.). Para trocar:

1. Adicionar o produto **FirebaseFirestore** ao alvo (o pacote Firebase já está no projeto).
2. Criar classes `FirestoreWalletCardRepository`, `FirestoreTransactionRepository` etc. que cumpram os **mesmos protocolos** da seção 4.
3. Trocar `WalletRepositories` (em `AppDatabase.swift`) para montar as versões do Firestore.

Sugestão de estrutura de coleções (tudo sob o usuário, o que já isola os dados):

```
users/{uid}
users/{uid}/accounts/{id}
users/{uid}/cards/{id}               // last4, brand, holder, bank, expiry, status, isVirtual
users/{uid}/cards/{id}/preferences/current
users/{uid}/transactions/{id}
users/{uid}/transfers/{id}
users/{uid}/notifications/{id}
users/{uid}/cardRequests/{id}
```

Pontos de atenção:
- **O CVV continua fora do banco** (Keychain). Nunca no Firestore.
- Transferência precisa de **transação do Firestore** (ou `WriteBatch`) para continuar atômica.
- "Só uma solicitação aberta" precisa de uma regra de segurança ou de um documento fixo (por exemplo, `cardRequests/open`).
- O Firestore exige ativar o banco no console do projeto Firebase e definir **regras de segurança** (cada usuário só lê e grava em `users/{uid}`).
- O Firestore já mantém cache offline por padrão.

---

## 12. Verificação

`./docs/verificacao/rodar.sh` compila a camada de persistência junto com os modelos existentes e executa **101 checagens**. Nada é gravado no repositório (tudo em pasta temporária). Resultado atual: **101 OK, 0 falhas**.

O que é verificado:
- Seed, cartões, preferências, bloqueio e exclusão.
- Compatibilidade com o `WalletViewModel` da equipe, **sem alterá-lo**.
- Criação de cartão a partir do JSON da CardGenr, e validações.
- Transações: ordem, limite, período, saldo e resumo mensal (conferido por dois caminhos de cálculo).
- Transferências: sucesso, saldo insuficiente, valor inválido, destinatário vazio e **ausência de efeito colateral** quando recusada.
- Notificações e solicitações de cartão físico (incluindo o bloqueio de duplicidade).
- Isolamento entre usuários, login, logout, atualização de perfil e exclusão de conta.
- Persistência em disco e seed sem duplicar após reabrir.
- Keychain real (gravar, ler, atualizar e apagar).
- **Segurança:** o número completo do cartão não aparece nos bytes do arquivo do banco, e nenhuma tabela tem coluna de CVV ou de número.

O script ainda imprime as colunas de todas as tabelas gravadas em disco.

---

## 13. Arquivos

```
walletapp/walletapp/Persistence/
├── AppDatabase.swift                    contêiner, usuário ativo, gravação e WalletRepositories
├── Domain/
│   ├── WalletDomain.swift               structs e enums que as telas recebem
│   ├── Money.swift                      centavos e formatação
│   └── WalletDatabaseError.swift        erros em português
├── Entities/
│   ├── UserEntities.swift               perfil e sessão
│   ├── CardEntities.swift               cartão, preferências e solicitação
│   └── MoneyEntities.swift              conta, transação, transferência e notificação
├── Repositories/
│   ├── RepositoryProtocols.swift        contratos novos
│   ├── SwiftDataWalletCardRepository.swift
│   ├── SwiftDataSessionRepository.swift
│   ├── SwiftDataMoneyRepositories.swift     conta, transações, transferências, notificações
│   └── SwiftDataCardRequestRepository.swift
├── Security/
│   └── CardSecretStore.swift            Keychain (CVV) e versão em memória
├── Debug/
│   └── DatabaseDebugView.swift          tela de teste do banco (só DEBUG)
└── Seed/
    └── DemoSeed.swift                   dados de demonstração
docs/
├── BANCO_DE_DADOS.md                    este documento
└── verificacao/                         rodar.sh e main.swift
```

---

## 14. Dia a dia

**Mudei uma entidade. E agora?**
- Acrescentar um campo **com valor padrão** funciona sem apagar nada (migração leve do SwiftData).
- Renomear ou remover campo pede migração planejada. Em desenvolvimento, **apague o app do simulador**.
- Se o arquivo não abrir, o app usa memória naquela execução e escreve no console: `Nubo DB: não foi possível abrir o banco em disco...` (`AppDatabase.shared.isUsingFallbackStorage` fica `true`).

**Como ver o arquivo do banco no simulador?**

```bash
find ~/Library/Developer/CoreSimulator/Devices -name "NuboWallet.store*" 2>/dev/null
sqlite3 <caminho>/NuboWallet.store ".tables"
```

**Como apagar todos os dados de teste?** Desinstale o app do simulador (isso apaga o banco; o Keychain do simulador também é limpo ao apagar o simulador).

**Previews:** use `AppDatabase(inMemory: true, seedDemoData: true)`. Ele não grava nada em disco e usa um cofre de CVV em memória.

**Limites conhecidos**
- Os dados ficam **no aparelho**: não são compartilhados entre aparelhos ou usuários.
- O saldo é um valor guardado (não derivado das transações). As operações do repositório o mantêm coerente.
- O banco não faz reautenticação nem comunica com o Firebase. Isso é responsabilidade das telas de login e de exclusão de conta.

---

## 15. Glossário

- **Repositório:** objeto que esconde de onde vêm os dados. As telas pedem a ele.
- **Protocolo:** contrato com a lista de operações que um repositório oferece.
- **Entidade (`@Model`):** classe que vira uma tabela no SwiftData.
- **Centavos:** o valor `12,34` é guardado como `1234`.
- **Keychain:** cofre do iOS para segredos, separado do banco.
- **Seed:** dados de exemplo carregados na primeira abertura.
- **Atômico:** a operação inteira é gravada, ou nada é.
