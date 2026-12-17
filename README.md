<div align="center">

# 💳 Nubo — Smart Wallet

### Seus cartões, gastos e limites. Tudo em um só lugar.

![Swift](https://img.shields.io/badge/Swift-5-F05138?style=for-the-badge&logo=swift&logoColor=white)
![SwiftUI](https://img.shields.io/badge/SwiftUI-6E34B8?style=for-the-badge&logo=swift&logoColor=white)
![iOS](https://img.shields.io/badge/iOS-000000?style=for-the-badge&logo=apple&logoColor=white)
![Xcode](https://img.shields.io/badge/Xcode-147EFB?style=for-the-badge&logo=xcode&logoColor=white)

![Firebase](https://img.shields.io/badge/Firebase-FFCA28?style=for-the-badge&logo=firebase&logoColor=black)
![SwiftData](https://img.shields.io/badge/SwiftData-6E34B8?style=for-the-badge&logo=swift&logoColor=white)
![SQLite](https://img.shields.io/badge/SQLite-003B57?style=for-the-badge&logo=sqlite&logoColor=white)
![MVVM](https://img.shields.io/badge/Architecture-MVVM-6E34B8?style=for-the-badge)

![Platform](https://img.shields.io/badge/Platform-iOS-6E34B8?style=flat-square&logo=apple)
![GitHub](https://img.shields.io/badge/Repository-GitHub-181717?style=flat-square&logo=github)
![UI](https://img.shields.io/badge/UI%2FUX-Native%20SwiftUI-6E34B8?style=flat-square)

**Carteira digital para gerenciamento de cartões e organização financeira,
desenvolvida nativamente para iOS.**

</div>

---

## 📋 Índice

- [Sobre o Projeto](#sobre-o-projeto)
- [Problema](#problema)
- [Proposta](#proposta)
- [Funcionalidades](#funcionalidades)
- [Arquitetura](#arquitetura)
- [Componentes](#componentes)
- [Fluxo de Navegação](#fluxo-de-navegacao)
- [Autenticação](#autenticacao)
- [Tecnologias](#tecnologias)
- [Integrações e APIs](#integracoes-e-apis)
- [Banco de Dados](#banco-de-dados)
- [Segurança e Privacidade](#seguranca-e-privacidade)
- [UI/UX e Identidade Visual](#ui-ux)
- [Como Executar](#como-executar)
- [Verificação da Persistência](#verificacao-da-persistencia)
- [Estrutura do Projeto](#estrutura-do-projeto)
- [Equipe de Desenvolvimento](#equipe)
- [Documentação Adicional](#documentacao-adicional)

---

<a name="sobre-o-projeto"></a>

## 📱 Sobre o Projeto

O **Nubo — Smart Wallet** é um aplicativo iOS desenvolvido para
centralizar a organização de cartões e informações financeiras em uma
experiência digital moderna, intuitiva e personalizada.

O projeto combina tecnologias nativas do ecossistema Apple com
serviços de autenticação, persistência local e integrações com APIs
externas.

A aplicação utiliza SwiftUI para construção das interfaces,
Firebase Authentication para autenticação, SwiftData para
persistência e uma arquitetura baseada em MVVM e repositórios.

### 🎯 Objetivos

- Centralizar o gerenciamento de cartões.
- Facilitar o acompanhamento de gastos e limites.
- Simplificar a consulta de transações financeiras.
- Oferecer uma interface intuitiva e responsiva.
- Organizar preferências individuais dos cartões.
- Aplicar boas práticas de arquitetura e desenvolvimento iOS.
- Proporcionar uma experiência de navegação moderna.

> [!NOTE]
> O Nubo é um projeto demonstrativo de gerenciamento financeiro.
> A geração e solicitação de cartões utilizam dados fictícios.
> O aplicativo não representa uma instituição financeira nem
> realiza emissão bancária real de cartões.

---

<a name="problema"></a>

## 🎯 Problema

Pessoas que possuem vários cartões podem enfrentar dificuldades
para acompanhar seus gastos, saldos, limites e configurações.

A distribuição dessas informações entre diferentes aplicativos
e instituições financeiras torna o gerenciamento cotidiano
mais complexo.

### Principais dificuldades identificadas

- ❌ Informações financeiras descentralizadas.
- ❌ Dificuldade para acompanhar limites individuais.
- ❌ Falta de uma visão consolidada dos gastos.
- ❌ Necessidade de navegar entre diferentes aplicativos.
- ❌ Dificuldade de consultar compras e transações.
- ❌ Gerenciamento fragmentado das preferências dos cartões.

---

<a name="proposta"></a>

## 💡 Proposta

O Nubo propõe uma experiência unificada para organização
de cartões e acompanhamento financeiro.

A aplicação reúne informações relevantes em uma única interface,
permitindo ao usuário consultar sua carteira digital, acompanhar
transações e modificar preferências dos cartões.

### Solução proposta

- ✅ Carteira digital centralizada.
- ✅ Gerenciamento de múltiplos cartões.
- ✅ Visualização de limites e gastos.
- ✅ Consulta de transações.
- ✅ Configurações individuais por cartão.
- ✅ Autenticação integrada ao Firebase.
- ✅ Persistência local com SwiftData.
- ✅ Interface nativa desenvolvida com SwiftUI.
- ✅ Experiência visual com animações e microinterações.

---

<a name="funcionalidades"></a>

## 🚀 Funcionalidades

### 🔐 Autenticação e conta

- ✅ Login com e-mail e senha.
- ✅ Autenticação com Google.
- ✅ Cadastro de usuários.
- ✅ Gerenciamento de sessão.
- ✅ Identificação individual dos usuários.
- ✅ Visualização de informações do perfil.

### 💳 Gerenciamento de cartões

- ✅ Cadastro de cartões.
- ✅ Geração de cartões fictícios por API.
- ✅ Organização de cartões físicos e virtuais.
- ✅ Visualização dos detalhes dos cartões.
- ✅ Consulta de bandeira, titular e validade.
- ✅ Alteração do limite.
- ✅ Bloqueio e desbloqueio no contexto da aplicação.
- ✅ Configuração de pagamentos online.
- ✅ Configuração de pagamentos por aproximação.
- ✅ Configuração de saques em terminais eletrônicos.
- ✅ Fluxo demonstrativo de solicitação de cartão físico.

### 📊 Organização financeira

- ✅ Visualização de saldo.
- ✅ Consulta de limite do cartão selecionado.
- ✅ Histórico de compras.
- ✅ Histórico de transações.
- ✅ Visualização de renda e despesas por gráficos.
- ✅ Consulta de atividade financeira recente.
- ✅ Identificação dos estabelecimentos por logotipos.

### 🎨 Experiência do usuário

- ✅ Interfaces nativas em SwiftUI.
- ✅ Identidade visual personalizada.
- ✅ Animações e transições entre interfaces.
- ✅ Componentes visuais de cartões.
- ✅ Apresentação de notificações e feedback visual.
- ✅ Organização das funcionalidades por telas.

---

<a name="arquitetura"></a>

## 🏗️ Arquitetura

O projeto utiliza uma arquitetura baseada em **MVVM
(Model-View-ViewModel)**, complementada pelo uso de repositórios
para gerenciamento e persistência dos dados.

Essa abordagem organiza as responsabilidades da aplicação,
separando a interface visual, os estados das telas, as regras
de negócio e o acesso aos dados.

### 📐 Diagrama da Arquitetura

O diagrama apresenta uma visão conceitual das camadas da aplicação.

```mermaid
graph TB

    User(["👤 Usuário"])

    subgraph Presentation["🎨 Camada de Apresentação"]
        Views["SwiftUI Views"]
        Components["Componentes Visuais"]
        Navigation["Navegação e Animações"]
    end

    subgraph Application["⚙️ Camada de Aplicação"]
        ViewModels["ViewModels"]
        State["Estados da Interface"]
    end

    subgraph Domain["📦 Camada de Domínio"]
        Models["Models"]
        Rules["Regras de Negócio"]
    end

    subgraph Data["💾 Camada de Dados"]
        Repositories["Repositories"]
        Persistence["SwiftData"]
        SQLite[("SQLite")]
        Keychain["iOS Keychain"]
    end

    subgraph External["🌐 Integrações Externas"]
        Firebase["Firebase Authentication"]
        Google["Google Sign-In"]
        CardAPI["CardGenr API"]
        LogoAPI["Hunter.io Logos API"]
    end

    User --> Views

    Views --> Components
    Views --> Navigation
    Views --> ViewModels

    ViewModels --> State
    ViewModels --> Models
    ViewModels --> Rules
    ViewModels --> Repositories

    Repositories --> Persistence
    Persistence --> SQLite

    Repositories --> Keychain

    ViewModels --> Firebase
    Google --> Firebase

    ViewModels --> CardAPI
    Views --> LogoAPI

    style User fill:#F0E5FF,stroke:#6E34B8,color:#25113F
    style Views fill:#6E34B8,stroke:#51218D,color:#FFFFFF
    style ViewModels fill:#8951CE,stroke:#6E34B8,color:#FFFFFF
    style Models fill:#E9D9FC,stroke:#6E34B8,color:#25113F
    style Repositories fill:#B48CE7,stroke:#6E34B8,color:#25113F
    style Persistence fill:#D5B9F5,stroke:#6E34B8,color:#25113F
    style SQLite fill:#003B57,stroke:#003B57,color:#FFFFFF
    style Firebase fill:#FFCA28,stroke:#F57C00,color:#222222
    style Keychain fill:#DDF4E5,stroke:#218A52,color:#174D30
```

### 🔄 Fluxo de comunicação

1. O usuário interage com uma View.
2. A View encaminha a ação ao ViewModel correspondente.
3. O ViewModel atualiza o estado e processa a ação.
4. Os repositórios gerenciam o acesso aos dados locais.
5. A persistência é realizada por meio do SwiftData.
6. Serviços externos fornecem autenticação e informações
   complementares.
7. A interface apresenta os dados atualizados.

### 📡 Diagrama de Sequência

```mermaid
sequenceDiagram

    actor U as 👤 Usuário
    participant V as SwiftUI View
    participant VM as ViewModel
    participant R as Repository
    participant SD as SwiftData
    participant DB as SQLite

    U->>V: Seleciona uma funcionalidade
    V->>VM: Envia ação do usuário
    VM->>R: Solicita informações
    R->>SD: Consulta os registros
    SD->>DB: Acessa os dados locais

    DB-->>SD: Retorna os registros
    SD-->>R: Retorna os modelos
    R-->>VM: Entrega os dados
    VM-->>V: Atualiza o estado
    V-->>U: Apresenta as informações
```

### 🧩 Responsabilidades das camadas

| Camada | Responsabilidade |
|---|---|
| 🎨 View | Apresentação visual e interação com o usuário |
| ⚙️ ViewModel | Gerenciamento de estados e ações da interface |
| 📦 Model | Representação das entidades e dados |
| 🔄 Repository | Abstração e acesso aos dados |
| 💾 Persistence | Armazenamento local com SwiftData |
| 🔐 Keychain | Armazenamento do CVV dos cartões demonstrativos |
| 🌐 External Services | Comunicação com serviços e APIs externas |

### Benefícios da arquitetura

- Separação de responsabilidades.
- Maior organização do código.
- Facilidade de manutenção.
- Reutilização de componentes.
- Menor acoplamento entre interface e persistência.
- Possibilidade de evolução para armazenamento externo.
- Facilidade de verificação das regras de dados.

---

<a name="componentes"></a>

## 🧩 Componentes

### 👋 OnboardingView

**Responsabilidade:** apresentação inicial do Nubo.

Funcionalidades:

- ✅ Apresentação da identidade visual.
- ✅ Introdução à proposta do aplicativo.
- ✅ Acesso ao fluxo de autenticação.
- ✅ Animações de apresentação.

### 🔐 LoginView

**Responsabilidade:** autenticação do usuário.

Funcionalidades:

- ✅ Login por e-mail e senha.
- ✅ Autenticação com Google.
- ✅ Integração com Firebase Authentication.
- ✅ Entrada no fluxo principal do aplicativo.
- ✅ Acesso ao cadastro.

### 📝 RegisterView

**Responsabilidade:** criação de contas.

Funcionalidades:

- ✅ Cadastro de novos usuários.
- ✅ Registro de informações pessoais.
- ✅ Integração com Firebase.
- ✅ Organização dos dados do usuário.

### 🏠 HomeView

**Responsabilidade:** apresentação da carteira digital.

Funcionalidades:

- ✅ Visualização do cartão selecionado.
- ✅ Apresentação do saldo e informações financeiras.
- ✅ Consulta de atividade recente.
- ✅ Resumo financeiro.
- ✅ Acesso ao histórico de compras.
- ✅ Navegação para as principais funcionalidades.

### 📊 CardLimitView

**Responsabilidade:** acompanhamento financeiro e limites.

Funcionalidades:

- ✅ Visualização de renda.
- ✅ Visualização de despesas.
- ✅ Gráficos financeiros.
- ✅ Consulta do limite do cartão.
- ✅ Gerenciamento de limite.

### ⚙️ CardSettingsView

**Responsabilidade:** configuração dos cartões.

Funcionalidades:

- ✅ Visualização dos cartões cadastrados.
- ✅ Bloqueio e desbloqueio.
- ✅ Alteração de limite.
- ✅ Configuração de pagamentos online.
- ✅ Configuração de pagamentos por aproximação.
- ✅ Configuração de saques.

### 💳 CardDetailsView

**Responsabilidade:** apresentação das informações do cartão.

Funcionalidades:

- ✅ Visualização da bandeira.
- ✅ Identificação do titular.
- ✅ Identificação do banco.
- ✅ Consulta da validade.
- ✅ Consulta do limite.
- ✅ Visualização do status.
- ✅ Apresentação da numeração parcial.

### ➕ YourCardView

**Responsabilidade:** cadastro e solicitação de cartões.

Funcionalidades:

- ✅ Cadastro de novos cartões.
- ✅ Fluxo demonstrativo de solicitação de cartão físico.
- ✅ Organização dos cartões da carteira.

### 🛍️ PurchasesView

**Responsabilidade:** consulta do histórico de compras.

Funcionalidades:

- ✅ Visualização de compras realizadas.
- ✅ Consulta de transações do cartão selecionado.
- ✅ Identificação dos estabelecimentos.
- ✅ Apresentação dos valores das compras.

### 📋 Resumo das Views

| View | Funcionalidade |
|---|---|
| `OnboardingView` | Apresentação inicial |
| `LoginView` | Autenticação |
| `RegisterView` | Cadastro de usuários |
| `HomeView` | Carteira digital |
| `CardLimitView` | Estatísticas e limites |
| `CardSettingsView` | Configurações dos cartões |
| `CardDetailsView` | Detalhes dos cartões |
| `YourCardView` | Cadastro e solicitação de cartões |
| `PurchasesView` | Histórico de compras |

---

<a name="fluxo-de-navegacao"></a>

## 🧭 Fluxo de Navegação

O aplicativo organiza suas funcionalidades a partir de um
fluxo inicial de autenticação e de uma área principal de
gerenciamento financeiro.

### Diagrama geral de navegação

```mermaid
flowchart TD

    Start(["📱 Nubo"])

    Onboarding["👋 Onboarding"]
    Login["🔐 Login"]
    Register["📝 Cadastro"]

    Auth{"Autenticação válida?"}

    Home["🏠 Home"]

    Cards["💳 Meus cartões"]
    Details["📋 Detalhes do cartão"]
    NewCard["➕ Adicionar cartão"]

    Stats["📊 Visão financeira"]
    Limit["🎚️ Gerenciamento de limite"]

    Purchases["🛍️ Compras e transações"]

    Settings["⚙️ Configurações"]
    Profile["👤 Perfil"]

    Logout["🚪 Encerrar sessão"]

    Start --> Onboarding
    Onboarding --> Login

    Login --> Register
    Register --> Auth
    Login --> Auth

    Auth -->|Sim| Home
    Auth -->|Não| Login

    Home --> Cards
    Home --> Stats
    Home --> Purchases
    Home --> NewCard
    Home --> Settings

    Cards --> Details
    Cards --> NewCard
    Cards --> Limit

    Stats --> Limit

    Settings --> Profile
    Settings --> Logout

    Logout --> Login

    style Start fill:#6E34B8,stroke:#51218D,color:#FFFFFF
    style Home fill:#6E34B8,stroke:#51218D,color:#FFFFFF
    style Login fill:#E9D9FC,stroke:#6E34B8,color:#25113F
    style Register fill:#E9D9FC,stroke:#6E34B8,color:#25113F
    style Cards fill:#B48CE7,stroke:#6E34B8,color:#25113F
    style Stats fill:#D5B9F5,stroke:#6E34B8,color:#25113F
    style Auth fill:#FFF1D6,stroke:#D99528,color:#25113F
    style Logout fill:#FCE5E8,stroke:#D33C4A,color:#852330
```

---

<a name="autenticacao"></a>

## 🔐 Autenticação

O Nubo utiliza o **Firebase Authentication** para gerenciamento
da autenticação dos usuários.

A aplicação possui integração com autenticação por e-mail
e senha, além do Google Sign-In.

### Métodos de autenticação

| Método | Tecnologia |
|---|---|
| E-mail e senha | Firebase Authentication |
| Google | Google Sign-In for iOS |
| Cadastro de conta | Firebase Authentication |
| Gerenciamento de sessão | Modelo local `Session` |

### 🔄 Fluxo de autenticação com Google

```mermaid
sequenceDiagram

    actor U as Usuário
    participant L as LoginView
    participant VM as LoginViewModel
    participant G as Google Sign-In
    participant F as Firebase Auth
    participant DB as Persistência Local
    participant H as HomeView

    U->>L: Seleciona entrar com Google

    L->>VM: Inicia autenticação
    VM->>G: Solicita credenciais

    G->>U: Apresenta seleção de conta
    U-->>G: Seleciona e autoriza a conta

    G-->>VM: Retorna credencial Google
    VM->>F: Autentica com a credencial

    alt Autenticação bem-sucedida

        F-->>VM: Retorna usuário autenticado
        VM->>DB: Atualiza perfil e sessão local
        VM-->>L: Informa sucesso
        L->>H: Acessa a carteira

    else Falha na autenticação

        F-->>VM: Retorna erro
        VM-->>L: Atualiza o estado de erro
        L-->>U: Apresenta mensagem

    end
```

### Recursos associados à autenticação

- ✅ Identificação dos usuários.
- ✅ Cadastro de novas contas.
- ✅ Integração com Google.
- ✅ Gerenciamento do perfil local.
- ✅ Associação dos dados ao identificador do usuário.
- ✅ Gerenciamento de sessão.

---

<a name="tecnologias"></a>

## 🛠️ Tecnologias

### 📱 Desenvolvimento Mobile

| Tecnologia | Descrição |
|---|---|
| ![Swift](https://img.shields.io/badge/Swift-5-F05138?logo=swift&logoColor=white) | Linguagem principal da aplicação |
| ![SwiftUI](https://img.shields.io/badge/SwiftUI-6E34B8?logo=swift&logoColor=white) | Construção das interfaces nativas |
| ![Xcode](https://img.shields.io/badge/Xcode-147EFB?logo=xcode&logoColor=white) | Ambiente de desenvolvimento |
| ![iOS](https://img.shields.io/badge/iOS-000000?logo=apple&logoColor=white) | Plataforma de execução |

### 💾 Persistência de Dados

| Tecnologia | Descrição |
|---|---|
| ![SwiftData](https://img.shields.io/badge/SwiftData-6E34B8?logo=swift&logoColor=white) | Modelagem e persistência local |
| ![SQLite](https://img.shields.io/badge/SQLite-003B57?logo=sqlite&logoColor=white) | Armazenamento utilizado pelo SwiftData |
| ![Keychain](https://img.shields.io/badge/Keychain-333333?logo=apple&logoColor=white) | Armazenamento do CVV demonstrativo |

### 🔐 Autenticação e Segurança

| Tecnologia | Descrição |
|---|---|
| ![Firebase](https://img.shields.io/badge/Firebase%20Authentication-FFCA28?logo=firebase&logoColor=black) | Autenticação dos usuários |
| ![Firebase Core](https://img.shields.io/badge/Firebase%20Core-FFCA28?logo=firebase&logoColor=black) | Configuração e integração do Firebase |
| ![Google](https://img.shields.io/badge/Google%20Sign--In-4285F4?logo=google&logoColor=white) | Autenticação com contas Google |

### 🌐 Integrações

| Tecnologia | Finalidade |
|---|---|
| CardGenr API | Geração de cartões fictícios |
| Hunter.io Logos API | Consulta de logotipos dos estabelecimentos |

### 🏗️ Arquitetura e Design

- MVVM — Model-View-ViewModel.
- Repository Pattern.
- Separação de responsabilidades.
- Componentização de interfaces.
- Gerenciamento de estados.
- Persistência local.
- Animações nativas em SwiftUI.

### 🔧 Versionamento

![Git](https://img.shields.io/badge/Git-F05032?style=flat-square&logo=git&logoColor=white)
![GitHub](https://img.shields.io/badge/GitHub-181717?style=flat-square&logo=github&logoColor=white)

- Git para controle de versão.
- GitHub para hospedagem do código-fonte.
- Organização colaborativa do desenvolvimento.
- Revisão de código.

---

<a name="integracoes-e-apis"></a>

## 🌐 Integrações e APIs

O Nubo utiliza serviços externos para complementar
suas funcionalidades.

### 📡 Diagrama de Integrações

```mermaid
graph LR

    Nubo["📱 Nubo App"]

    Firebase["🔥 Firebase Auth"]
    Google["Google Sign-In"]
    Cards["💳 CardGenr API"]
    Logos["🖼️ Hunter.io Logos API"]

    Data[("💾 SwiftData")]
    Keychain["🔐 iOS Keychain"]

    Nubo <-->|Autenticação| Firebase
    Google -->|Credenciais| Firebase

    Nubo <-->|Cartões fictícios| Cards
    Nubo <-->|Logotipos| Logos

    Nubo <-->|Persistência| Data
    Nubo <-->|CVV demonstrativo| Keychain

    style Nubo fill:#6E34B8,stroke:#51218D,color:#FFFFFF
    style Firebase fill:#FFCA28,stroke:#F57C00,color:#222222
    style Google fill:#4285F4,stroke:#3367D6,color:#FFFFFF
    style Cards fill:#E9D9FC,stroke:#6E34B8,color:#25113F
    style Logos fill:#E9D9FC,stroke:#6E34B8,color:#25113F
    style Data fill:#003B57,stroke:#003B57,color:#FFFFFF
    style Keychain fill:#DDF4E5,stroke:#218A52,color:#174D30
```

### 💳 CardGenr API

API responsável pela geração de dados fictícios de cartões.

**Endpoint:**

```text
https://cardgenr.com/api/v1/generate
```

**Finalidade no projeto:**

- Geração de informações demonstrativas.
- Apoio ao fluxo de cadastro de cartões.
- Representação de cartões na carteira digital.
- Utilização de dados fictícios durante o desenvolvimento.

> [!IMPORTANT]
> Os cartões gerados são fictícios e destinados à
> demonstração e ao desenvolvimento da aplicação.
> Não representam cartões bancários emitidos de verdade.

### 🖼️ Hunter.io Logos API

API utilizada para consultar logotipos de estabelecimentos
a partir de seus domínios.

**Endpoint:**

```text
https://logos.hunter.io/{dominio}
```

**Exemplos de domínios:**

| Estabelecimento | Domínio |
|---|---|
| Netflix | `netflix.com` |
| Amazon | `amazon.com` |
| Spotify | `spotify.com` |
| Steam | `steampowered.com` |
| Adidas | `adidas.com` |
| PayPal | `paypal.com` |

**Exemplo de URL:**

```text
https://logos.hunter.io/netflix.com
```

Essa integração contribui para a identificação visual
dos estabelecimentos nas listas de compras e transações.

### 🔥 Firebase Authentication

Responsável pela autenticação e gerenciamento das contas.

- Cadastro de usuários.
- Login com e-mail e senha.
- Autenticação integrada ao Google.
- Identificação dos usuários autenticados.

### Resumo das integrações

| Serviço | Finalidade | Tipo |
|---|---|---|
| Firebase Authentication | Autenticação | Serviço externo |
| Firebase Core | Inicialização do Firebase | SDK |
| Google Sign-In | Autenticação Google | SDK |
| CardGenr | Geração de cartões fictícios | API |
| Hunter.io Logos | Consulta de logotipos | API |
| SwiftData | Persistência | Framework nativo |
| Keychain | Armazenamento protegido | Serviço nativo |

---

<a name="banco-de-dados"></a>

## 🗄️ Banco de Dados

### 📌 Configuração Geral

O banco de dados utiliza **SwiftData com armazenamento SQLite**.

A persistência é organizada localmente no dispositivo,
com separação lógica dos registros por usuário.

Os relacionamentos utilizam identificadores em texto,
facilitando a organização dos registros e permitindo uma
possível evolução futura para armazenamento externo.

### Principais características

- ✅ Persistência local.
- ✅ Organização dos dados por usuário.
- ✅ Relacionamentos por identificadores.
- ✅ Valores monetários armazenados em centavos.
- ✅ Separação dos dados financeiros.
- ✅ Armazenamento parcial da numeração dos cartões.
- ✅ Utilização do Keychain para o CVV demonstrativo.

### 📦 Entidades

| Entidade | Responsabilidade |
|---|---|
| `UserProfile` | Dados e identificação do usuário |
| `Session` | Gerenciamento da sessão local |
| `Account` | Informações da conta financeira |
| `Card` | Dados dos cartões cadastrados |
| `CardPreferences` | Preferências individuais dos cartões |
| `Transaction` | Registro de movimentações financeiras |
| `Transfer` | Registro de transferências |
| `Notification` | Armazenamento de notificações |
| `CardRequest` | Controle de solicitações de cartões |

### 📐 Diagrama de Classes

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

### 🔗 Diagrama Entidade-Relacionamento

Visão simplificada dos relacionamentos lógicos
entre as entidades do projeto.

```mermaid
erDiagram

    USER_PROFILE ||--o| ACCOUNT : possui
    USER_PROFILE ||--o{ CARD : possui
    USER_PROFILE ||--o{ TRANSACTION : registra
    USER_PROFILE ||--o{ TRANSFER : realiza
    USER_PROFILE ||--o{ NOTIFICATION : recebe
    USER_PROFILE ||--o{ CARD_REQUEST : solicita
    USER_PROFILE ||--o| SESSION : identifica

    CARD ||--|| CARD_PREFERENCES : configura
    CARD o|--o{ TRANSACTION : registra
    CARD o|--o{ CARD_REQUEST : associa

    ACCOUNT ||--o{ TRANSACTION : movimenta

    TRANSFER ||--o| TRANSACTION : gera

    USER_PROFILE {
        string id PK
        string name
        string email
        string providerRaw
        datetime createdAt
    }

    SESSION {
        string key PK
        string userID
        datetime signedInAt
    }

    ACCOUNT {
        string id PK
        string userID
        string bankName
        string currencyCode
        int balanceCents
    }

    CARD {
        string id PK
        string userID
        string brand
        string last4
        string holderName
        int creditLimitCents
        string status
        boolean isVirtual
    }

    CARD_PREFERENCES {
        string cardID
        string userID
        boolean onlinePayments
        boolean contactlessPayments
        boolean atmWithdrawals
        boolean isBlocked
    }

    TRANSACTION {
        string id PK
        string userID
        string accountID
        string cardID
        string merchant
        int amountCents
        string category
        datetime date
    }

    TRANSFER {
        string id PK
        string userID
        string accountID
        string transactionID
        int amountCents
        string statusRaw
    }

    NOTIFICATION {
        string id PK
        string userID
        string title
        string message
        boolean isRead
    }

    CARD_REQUEST {
        string id PK
        string userID
        string cardID
        string statusRaw
    }
```

> Os relacionamentos e identificadores representados acima
> descrevem a modelagem lógica. O diagrama não representa
> necessariamente chaves estrangeiras físicas do SQLite.

### 💰 Representação de valores monetários

Os valores financeiros são armazenados em centavos,
utilizando números inteiros.

| Valor apresentado | Valor armazenado |
|---|---:|
| R$ 1,00 | `100` |
| R$ 29,90 | `2990` |
| R$ 500,00 | `50000` |
| R$ 5.896,00 | `589600` |
| R$ 50.000,00 | `5000000` |

Essa abordagem facilita a representação de valores monetários
sem depender diretamente de números de ponto flutuante
para o armazenamento.

### 🗂️ Organização dos dados por usuário

```mermaid
graph TD

    Auth["Firebase Authentication"]

    Auth --> User1["👤 Usuário A"]
    Auth --> User2["👤 Usuário B"]

    User1 --> Data1["Dados vinculados ao userID A"]
    User2 --> Data2["Dados vinculados ao userID B"]

    Data1 --> A1["Conta A"]
    Data1 --> C1["Cartões A"]
    Data1 --> T1["Transações A"]

    Data2 --> A2["Conta B"]
    Data2 --> C2["Cartões B"]
    Data2 --> T2["Transações B"]

    style Auth fill:#FFCA28,stroke:#F57C00,color:#222222
    style User1 fill:#6E34B8,color:#FFFFFF
    style User2 fill:#6E34B8,color:#FFFFFF
    style Data1 fill:#E9D9FC,stroke:#6E34B8,color:#25113F
    style Data2 fill:#E9D9FC,stroke:#6E34B8,color:#25113F
```

A associação dos registros ao `userID` permite
organizar os dados correspondentes a cada perfil.

Para informações adicionais, consulte a
[Documentação do Banco de Dados](docs/BANCO_DE_DADOS.md).

---

<a name="seguranca-e-privacidade"></a>

## 🛡️ Segurança e Privacidade

O projeto utiliza mecanismos de autenticação e armazenamento
do ecossistema Apple, buscando reduzir a exposição
desnecessária de informações sensíveis no contexto demonstrativo.

### 🔐 Organização das informações

| Informação | Armazenamento |
|---|---|
| Dados do perfil | SwiftData |
| Identificador do usuário | Firebase e persistência local |
| Sessão local | SwiftData |
| Informações da conta | SwiftData |
| Dados dos cartões | SwiftData |
| Preferências dos cartões | SwiftData |
| Transações | SwiftData |
| Últimos quatro dígitos | SwiftData |
| Número completo do cartão | Não armazenado no SQLite |
| CVV dos cartões fictícios | iOS Keychain |

### Diagrama de armazenamento

```mermaid
flowchart TD

    App["📱 Nubo"]

    App --> Auth["🔐 Autenticação"]
    App --> Local["💾 Dados locais"]
    App --> Sensitive["🛡️ CVV demonstrativo"]

    Auth --> Firebase["Firebase Authentication"]

    Local --> SwiftData["SwiftData"]
    SwiftData --> SQLite[("SQLite")]

    Sensitive --> Keychain["iOS Keychain"]

    SQLite --> Profile["Perfis e contas"]
    SQLite --> Cards["Cartões e últimos 4 dígitos"]
    SQLite --> Transactions["Transações"]
    SQLite --> Preferences["Preferências"]

    style App fill:#6E34B8,color:#FFFFFF
    style Firebase fill:#FFCA28,color:#222222
    style SQLite fill:#003B57,color:#FFFFFF
    style Keychain fill:#DDF4E5,stroke:#218A52,color:#174D30
```

### Práticas adotadas no projeto

- ✅ Autenticação centralizada.
- ✅ Associação dos registros aos usuários.
- ✅ Separação entre dados financeiros e CVV demonstrativo.
- ✅ Armazenamento parcial da numeração dos cartões.
- ✅ Utilização do Keychain.
- ✅ Verificação da persistência e das regras de dados.

> [!WARNING]
> O armazenamento de CVV descrito nesta documentação é
> destinado exclusivamente aos cartões fictícios do projeto.
> O Nubo não deve ser utilizado para armazenar CVVs reais.
> Uma aplicação financeira de produção exige uma avaliação
> específica de segurança, privacidade e conformidade.

---

<a name="ui-ux"></a>

## 🎨 UI/UX e Identidade Visual

A identidade visual do Nubo foi desenvolvida com foco em
simplicidade, modernidade e organização das informações.

O design combina elementos visuais de fintechs modernas
com componentes nativos do iOS.

### 🎨 Paleta de identidade visual

| Cor | Hexadecimal | Aplicação |
|---|---|---|
| ![Primary](https://img.shields.io/badge/Color-6E34B8?color=6E34B8) | `#6E34B8` | Roxo principal da aplicação |
| ![White](https://img.shields.io/badge/Color-FFFFFF?color=FFFFFF) | `#FFFFFF` | Fundos e contraste |

### ✨ Direção de Design

- Interface minimalista.
- Identidade visual personalizada.
- Cartões com artes e gradientes.
- Hierarquia das informações financeiras.
- Ícones de fácil identificação.
- Componentes arredondados.
- Experiência de navegação integrada.
- Animações e microinterações.

### 🎬 Experiência de movimento

As animações fazem parte da proposta visual do aplicativo,
com o objetivo de melhorar a percepção de continuidade
entre as interfaces.

Entre os conceitos trabalhados estão:

- Apresentação animada da tela inicial.
- Transições entre telas.
- Seleção horizontal de cartões.
- Apresentação de cartões empilhados.
- Interações com componentes financeiros.
- Feedback visual nas ações do usuário.

### 📱 Interfaces do aplicativo

| Interface | Objetivo de UX |
|---|---|
| Onboarding | Apresentar a identidade e proposta do Nubo |
| Login | Simplificar o acesso à conta |
| Cadastro | Facilitar a criação de conta |
| Home | Centralizar as informações relevantes |
| Meus cartões | Organizar a carteira digital |
| Detalhes | Facilitar a consulta dos dados |
| Estatísticas | Apresentar informações financeiras |
| Compras | Organizar o histórico de transações |
| Configurações | Centralizar as preferências |

---

<a name="como-executar"></a>

## 🚀 Como Executar

### 📋 Pré-requisitos

Certifique-se de possuir:

- ✅ Computador com macOS.
- ✅ Xcode instalado.
- ✅ Git instalado.
- ✅ Simulador de iPhone ou dispositivo compatível.
- ✅ Conexão com a internet.
- ✅ Acesso ao repositório.
- ✅ Configuração válida do Firebase.

### 📥 Passo 1 — Clonar o repositório

Abra o Terminal e execute:

```bash
git clone https://github.com/taniacsrocha/nubo.git
cd nubo
```

### 🔄 Passo 2 — Verificar a branch

```bash
git fetch --all --prune
git branch -a
```

Certifique-se de estar na branch que contém os
arquivos do aplicativo.

### 📂 Passo 3 — Abrir o projeto

Na raiz do repositório, execute:

```bash
open nubo/nubo.xcodeproj/project.xcworkspace
```

Ou abra diretamente o projeto:

```bash
open nubo/nubo.xcodeproj
```

Também é possível abrir o projeto manualmente pelo Xcode.

### 📦 Passo 4 — Resolver as dependências

Aguarde o Xcode realizar a resolução dos pacotes
Swift utilizados pelo projeto.

As dependências incluem:

- Firebase Authentication.
- Firebase Core.
- Google Sign-In for iOS.

Caso seja necessário resolver os pacotes novamente,
utilize as opções de gerenciamento de pacotes do Xcode.

### 📱 Passo 5 — Selecionar um simulador

Na barra superior do Xcode:

1. Selecione o Scheme do aplicativo.
2. Escolha um simulador de iPhone compatível.
3. Aguarde a inicialização do dispositivo.

### ▶️ Passo 6 — Executar o aplicativo

Utilize o atalho:

```text
Command + R
```

Ou clique no botão **Run** do Xcode.

### 🔥 Configuração do Firebase

O projeto possui o arquivo de configuração:

```text
nubo/nubo/GoogleService-Info.plist
```

Esse arquivo contém as informações necessárias
para a configuração atual do Firebase.

> [!IMPORTANT]
> A execução com outro Bundle Identifier pode exigir
> o cadastro de um novo aplicativo no Firebase Console
> e a obtenção de um novo GoogleService-Info.plist.

### ✅ Verificação da instalação

Após iniciar a aplicação, verifique:

| Componente | Resultado esperado |
|---|---|
| Inicialização | Tela de abertura apresentada |
| Navegação | Acesso à tela de login |
| Firebase | Autenticação disponível |
| Cadastro | Criação de conta disponível |
| Carteira | Apresentação da Home após autenticação |
| SwiftData | Persistência dos dados locais |
| CardGenr | Geração de cartões fictícios com internet |
| Hunter.io | Consulta de logotipos com internet |

### ⌨️ Atalhos úteis do Xcode

| Atalho | Funcionalidade |
|---|---|
| `Cmd + R` | Executar o aplicativo |
| `Cmd + B` | Compilar o projeto |
| `Cmd + .` | Interromper a execução |
| `Cmd + Shift + K` | Limpar a compilação |
| `Cmd + 0` | Mostrar ou ocultar navegador |
| `Cmd + Shift + Y` | Mostrar ou ocultar console |

---

<a name="verificacao-da-persistencia"></a>

## 🧪 Verificação da Persistência

O projeto disponibiliza um script para executar
as verificações da camada de banco de dados fora do Xcode.

### Executar as verificações

Na raiz do repositório:

```bash
./docs/verificacao/rodar.sh
```

Caso o arquivo não possua permissão de execução:

```bash
chmod +x docs/verificacao/rodar.sh

./docs/verificacao/rodar.sh
```

### Funcionalidades verificadas pelo script

- SwiftData.
- Repositórios.
- Persistência local.
- Regras de dados.
- Proteção das informações sensíveis.

### 🔬 Fluxo de verificação

```mermaid
flowchart LR

    Start(["▶️ Executar script"])

    Start --> Models["Verificação dos modelos"]
    Models --> Repositories["Verificação dos repositórios"]
    Repositories --> Persistence["Verificação da persistência"]
    Persistence --> Rules["Verificação das regras"]
    Rules --> Check["Verificação dos dados sensíveis"]

    Check --> Result{"Resultado"}

    Result -->|Sucesso| Success["✅ Verificações aprovadas"]
    Result -->|Falha| Failure["❌ Identificar inconsistências"]

    style Start fill:#6E34B8,color:#FFFFFF
    style Success fill:#DDF4E5,stroke:#218A52,color:#174D30
    style Failure fill:#FCE5E8,stroke:#D33C4A,color:#852330
```

O resultado das verificações deve ser avaliado
a partir da execução do script no ambiente local.

---

<a name="estrutura-do-projeto"></a>

## 📁 Estrutura do Projeto

### Organização geral

A estrutura abaixo apresenta os caminhos informados
na documentação do Nubo.

```text
nubo/
│
├── 📂 docs/
│   ├── 📄 BANCO_DE_DADOS.md
│   ├── 📄 GUIA_DA_EQUIPE_BANCO.md
│   ├── 📄 IMPLEMENTACAO_TECNICA.md
│   ├── 📄 PLANEJAMENTO_DESENVOLVIMENTO.md
│   │
│   └── 📂 verificacao/
│       └── 📄 rodar.sh
│
├── 📂 nubo/
│   │
│   ├── 📂 nubo/
│   │   └── 📄 GoogleService-Info.plist
│   │
│   └── 📂 nubo.xcodeproj/
│       └── 📂 project.xcworkspace/
│
└── 📄 README.md
```

### Organização conceitual dos componentes

```text
Aplicação Nubo
│
├── 🎨 Apresentação
│   ├── OnboardingView
│   ├── LoginView
│   ├── RegisterView
│   ├── HomeView
│   ├── CardLimitView
│   ├── CardSettingsView
│   ├── CardDetailsView
│   ├── YourCardView
│   └── PurchasesView
│
├── ⚙️ ViewModels
│   └── Estados e ações das interfaces
│
├── 📦 Models
│   ├── UserProfile
│   ├── Session
│   ├── Account
│   ├── Card
│   ├── CardPreferences
│   ├── Transaction
│   ├── Transfer
│   ├── Notification
│   └── CardRequest
│
├── 🔄 Repositories
│   └── Acesso e gerenciamento dos dados
│
├── 💾 Persistência
│   ├── SwiftData
│   └── SQLite
│
├── 🔐 Segurança
│   ├── Firebase Authentication
│   └── Keychain
│
└── 🌐 Integrações
    ├── Google Sign-In
    ├── CardGenr API
    └── Hunter.io Logos API
```

A organização conceitual representa as responsabilidades
das camadas e não necessariamente os nomes físicos
de todas as pastas do repositório.

---

<a name="equipe"></a>

## 👥 Equipe de Desenvolvimento

O Nubo foi desenvolvido de forma colaborativa.

Todos os integrantes participaram dos refinamentos
e da modelagem conforme a proposta do projeto.

### Integrantes

| Integrante | Área de atuação |
|---|---|
| Antonio Luiz Magalhães Junior | Banco de dados e persistência |
| Italo Cristovão Regis da Rocha | UI/UX, interfaces e animações |
| Luara Gesteria | Interfaces e materiais de apresentação |
| Lucas Maximo Queiroz de Andrade | Animações, revisão de código e segurança |
| Tania Cristina dos Santos Rocha | Autenticação, integrações e interfaces |

### 🗄️ Antonio Luiz Magalhães Junior

**Responsabilidades:**

- Modelagem do banco de dados.
- Implementação da persistência com SwiftData.

### 🎨 Italo Cristovão Regis da Rocha

**Responsabilidades:**

- Design UX do aplicativo.
- Animações.
- Desenvolvimento das telas de boas-vindas.
- Desenvolvimento da tela de login.
- Desenvolvimento da tela de cadastro.
- Desenvolvimento da tela de perfil.
- Desenvolvimento da tela de status da renda.

### 📱 Luara Gesteria

**Responsabilidades:**

- Desenvolvimento dos materiais de apresentação.
- Desenvolvimento da tela de cadastro de cartão.
- Desenvolvimento da tela de confirmação do cadastro.

### ⚙️ Lucas Maximo Queiroz de Andrade

**Responsabilidades:**

- Desenvolvimento de animações.
- Code review.
- Tratamento do CVV.
- Desenvolvimento das documentações.

### 🔥 Tania Cristina dos Santos Rocha

**Responsabilidades:**

- Integração com o login do Firebase.
- Cadastro de contas no Firebase.
- Integração com a API de cartões.
- Integração com a API de logotipos.
- Desenvolvimento da Home.
- Desenvolvimento da tela Meus cartões.
- Desenvolvimento dos detalhes dos cartões.
- Desenvolvimento das telas de transações.

---

<a name="documentacao-adicional"></a>

## 📚 Documentação Adicional

O projeto possui documentos complementares para
apoio ao desenvolvimento, implementação e manutenção.

| Documento | Descrição |
|---|---|
| [🗄️ Banco de Dados](docs/BANCO_DE_DADOS.md) | Modelagem e persistência |
| [👥 Guia da Equipe de Banco](docs/GUIA_DA_EQUIPE_BANCO.md) | Orientações sobre a camada de dados |
| [⚙️ Implementação Técnica](docs/IMPLEMENTACAO_TECNICA.md) | Detalhes técnicos da implementação |
| [📋 Planejamento do Desenvolvimento](docs/PLANEJAMENTO_DESENVOLVIMENTO.md) | Organização e planejamento do projeto |
| [🧪 Script de Verificação](docs/verificacao/rodar.sh) | Verificações da persistência |

### 🔗 Referências Técnicas

- [Swift](https://www.swift.org/)
- [SwiftUI](https://developer.apple.com/swiftui/)
- [SwiftData](https://developer.apple.com/documentation/swiftdata)
- [Apple Developer](https://developer.apple.com/)
- [Human Interface Guidelines](https://developer.apple.com/design/human-interface-guidelines/)
- [Firebase Authentication](https://firebase.google.com/docs/auth)
- [Google Sign-In for iOS](https://developers.google.com/identity/sign-in/ios)
- [Keychain Services](https://developer.apple.com/documentation/security/keychain-services)
- [SQLite](https://www.sqlite.org/)
- [CardGenr](https://cardgenr.com/)
- [Hunter.io](https://hunter.io/)
- [Mermaid](https://mermaid.js.org/)

---

## 🎓 Aprendizados e Competências

O desenvolvimento do Nubo envolve a aplicação de
conhecimentos relacionados ao desenvolvimento mobile
e à engenharia de software.

- Desenvolvimento nativo para iOS.
- Linguagem Swift.
- Construção de interfaces declarativas com SwiftUI.
- Arquitetura MVVM.
- Modelagem de dados.
- Persistência com SwiftData.
- Integração com APIs externas.
- Autenticação com Firebase.
- Gerenciamento de estados.
- Design UI/UX.
- Animações e microinterações.
- Versionamento com Git e GitHub.
- Revisão de código.
- Documentação técnica.
- Desenvolvimento colaborativo.

---

<div align="center">

## 💜 Nubo — Smart Wallet

**Seus cartões, gastos e limites, tudo em um só lugar.**

![Swift](https://img.shields.io/badge/Made%20with-Swift-F05138?style=flat-square&logo=swift&logoColor=white)
![SwiftUI](https://img.shields.io/badge/Designed%20with-SwiftUI-6E34B8?style=flat-square&logo=swift&logoColor=white)
![Apple](https://img.shields.io/badge/Developed%20for-iOS-000000?style=flat-square&logo=apple&logoColor=white)

Desenvolvido colaborativamente com foco em tecnologia,
design e experiência do usuário.

[Nubo Repository](https://github.com/taniacsrocha/nubo)

</div>
