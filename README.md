# Nubo - Smart Wallet

O Nubo é um aplicativo iOS para organização de cartões e controle de gastos em uma carteira digital.

## Integrantes

- Antonio Luiz Magalhães Junior
- Italo Cristovão Regis da Rocha
- Luara Gesteria
- Lucas Maximo Queiroz de Andrade
- Tania Cristina dos Santos Rocha

## Responsabilidades

Todos os integrantes participaram dos refinamentos e da modelagem conforme a proposta do projeto.

- **Antonio Luiz Magalhães Junior:** modelagem e implementação do banco de dados com SwiftData.
- **Italo Cristovão Regis da Rocha:** design UX, animações, telas de boas-vindas, telas de login e cadastro, tela de perfil e tela de status da renda.
- **Luara Gesteria:** materiais de apresentação, tela de cadastro de cartão e tela de confirmação do cadastro.
- **Lucas Maximo Queiroz de Andrade:** animações, code review e tratamento do CVV, documentações.
- **Tania Cristina dos Santos Rocha:** integração com o login do Firebase, cadastro de contas no Firebase, integração das APIs de cartões e logos, tela inicial (Home), meus cartões, detalhes dos cartões e transações.

## Problema

Pessoas que possuem vários cartões podem encontrar dificuldades para acompanhar saldos, gastos, limites e configurações em um único lugar. Informações espalhadas entre aplicativos e bancos dificultam o controle diário das finanças.

## Proposta

O Nubo reúne a gestão de cartões e a consulta de informações financeiras em uma interface única. O aplicativo permite visualizar a carteira, acompanhar transações e ajustar preferências dos cartões, com armazenamento local seguro e fluxo de autenticação.

## Funcionalidades por View

1. **`OnboardingView`:** apresentação inicial do aplicativo e acesso ao fluxo de entrada.
2. **`LoginView`:** acesso por e-mail e senha ou autenticação com Google integrada ao Firebase.
3. **`RegisterView`:** criação da conta e registro das informações do usuário.
4. **`HomeView`:** visualização do cartão selecionado, saldo, atividade recente, resumo financeiro e acesso às compras.
5. **`CardLimitView`:** acompanhamento da renda, despesas e limite do cartão por meio de gráficos.
6. **`CardSettingsView`:** visualização dos cartões, alteração do limite e configuração de bloqueio, pagamentos online, aproximação e saques.
7. **`CardDetailsView`:** consulta dos dados do cartão, incluindo bandeira, titular, banco, validade, limite e status.
8. **`YourCardView`:** cadastro de novos cartões e solicitação de cartão físico.
9. **`PurchasesView`:** consulta do histórico de compras e das transações realizadas no cartão selecionado.

## Tecnologias utilizadas

- **Swift 5**
- **SwiftUI**
- **Xcode**
- **SwiftData** para persistência local
- **SQLite**, utilizado pelo SwiftData
- **iOS Keychain** para guardar o CVV
- **Firebase Authentication** para autenticação
- **Firebase Core**
- **Google Sign-In for iOS**
- **CardGenr API** para geração de cartões fictícios:
  `https://cardgenr.com/api/v1/generate`
- **Logos API do Hunter.io** para consulta das logos dos estabelecimentos:
  `https://logos.hunter.io/{dominio}`
- Arquitetura baseada em View, ViewModel e repositórios

## Modelagem do banco de dados

O banco utiliza **SwiftData com armazenamento SQLite** e separa os dados por usuário. Os relacionamentos são feitos por identificadores em texto, simplificando a troca por um banco externo no futuro.

```mermaid
classDiagram
    direction LR

    class UserProfile {
        +String id
        +String name
        +String email
        +String providerRaw
        +Data? avatarData
        +Date createdAt
        +Date lastLoginAt
    }

    class Session {
        +String key
        +String? userID
        +Date? signedInAt
    }

    class Account {
        +String id
        +String userID
        +String bankName
        +String currencyCode
        +Int balanceCents
        +Date updatedAt
    }

    class Card {
        +String id
        +String userID
        +String brand
        +String last4
        +String holderName
        +String bank
        +Int expiryMonth
        +Int expiryYear
        +Int? creditLimitCents
        +String status
        +Bool isVirtual
        +Date createdAt
    }

    class CardPreferences {
        +String cardID
        +String userID
        +Bool onlinePayments
        +Bool contactlessPayments
        +Bool atmWithdrawals
        +Bool isBlocked
        +Date updatedAt
    }

    class Transaction {
        +String id
        +String userID
        +String accountID
        +String? cardID
        +String merchant
        +String detail
        +Int amountCents
        +String directionRaw
        +String category
        +String? iconName
        +String? logoDomain
        +Date date
    }

    class Transfer {
        +String id
        +String userID
        +String accountID
        +String? transactionID
        +String destinationName
        +String destinationAccount
        +Int amountCents
        +String statusRaw
        +String? note
        +Date createdAt
    }

    class Notification {
        +String id
        +String userID
        +String title
        +String message
        +Int? amountCents
        +String? directionRaw
        +Date date
        +Bool isRead
    }

    class CardRequest {
        +String id
        +String userID
        +String? cardID
        +String statusRaw
        +Date createdAt
        +Date updatedAt
    }

    UserProfile "1" --> "0..1" Account : possui
    UserProfile "1" --> "0..*" Card : possui
    UserProfile "1" --> "0..*" Transaction : possui
    UserProfile "1" --> "0..*" Transfer : realiza
    UserProfile "1" --> "0..*" Notification : recebe
    UserProfile "1" --> "0..*" CardRequest : solicita
    Session "0..1" --> "1" UserProfile : identifica
    Card "1" --> "1" CardPreferences : possui
    Account "1" --> "0..*" Transaction : movimenta
    Transfer "1" --> "0..1" Transaction : gera
    CardRequest "0..*" --> "0..1" Card : utiliza
    Card "0..1" --> "0..*" Transaction : registra
```

O número completo dos cartões e o CVV não são armazenados no banco SQLite. Apenas os quatro últimos dígitos ficam no registro do cartão, e o CVV é guardado no iOS Keychain.

## Pré-requisitos

- macOS com Xcode instalado.
- iOS Simulator ou dispositivo com iOS.
- Conexão com a internet para autenticação e geração de cartões pela API.

## Como executar

1. Clone o repositório:

```bash
git clone https://github.com/taniacsrocha/walletapp.git
cd walletapp
```

2. Abra o projeto no Xcode:

```bash
open nubo/nubo.xcodeproj/project.xcworkspace
```

Ou abra manualmente a pasta `nubo/nubo.xcodeproj` no Xcode.

3. Aguarde a resolução dos pacotes Swift. O projeto utiliza Firebase e Google Sign-In.
4. Selecione um simulador de iPhone.
5. Execute o app com `Cmd + R`.

> O arquivo `nubo/nubo/GoogleService-Info.plist` já está no projeto para a configuração atual do Firebase. A execução em outro Bundle ID pode exigir um novo arquivo no console do Firebase.

## Verificação da persistência

Para executar as verificações da camada de banco fora do Xcode:

```bash
./docs/verificacao/rodar.sh
```

O script verifica o SwiftData, os repositórios, a persistência, as regras de dados e a proteção de informações sensíveis.

## Documentação adicional

- [Documentação do banco de dados](docs/BANCO_DE_DADOS.md)
- [Guia da equipe de banco](docs/GUIA_DA_EQUIPE_BANCO.md)
- [Implementação técnica](docs/IMPLEMENTACAO_TECNICA.md)
- [Planejamento do desenvolvimento](docs/PLANEJAMENTO_DESENVOLVIMENTO.md)
