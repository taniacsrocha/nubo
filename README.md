<div align="center">

# 💳 Nubo — Smart Wallet

### Seus cartões, gastos e limites. Tudo em um só lugar.

![Swift](https://img.shields.io/badge/Swift-Language%20Mode%205-F05138?style=for-the-badge&logo=swift&logoColor=white)
![SwiftUI](https://img.shields.io/badge/SwiftUI-6E34B8?style=for-the-badge&logo=swift&logoColor=white)
![iOS](https://img.shields.io/badge/iOS-000000?style=for-the-badge&logo=apple&logoColor=white)
![Xcode](https://img.shields.io/badge/Xcode-147EFB?style=for-the-badge&logo=xcode&logoColor=white)

![Firebase](https://img.shields.io/badge/Firebase-FFCA28?style=for-the-badge&logo=firebase&logoColor=black)
![SwiftData](https://img.shields.io/badge/SwiftData-6E34B8?style=for-the-badge&logo=swift&logoColor=white)
![SQLite](https://img.shields.io/badge/SQLite-003B57?style=for-the-badge&logo=sqlite&logoColor=white)
![MVVM](https://img.shields.io/badge/Architecture-MVVM-6E34B8?style=for-the-badge)

![Observation](https://img.shields.io/badge/State-Observation-6E34B8?style=flat-square)
![Concurrency](https://img.shields.io/badge/Concurrency-async%2Fawait-6E34B8?style=flat-square)
![Platform](https://img.shields.io/badge/Platform-iOS-6E34B8?style=flat-square&logo=apple)
![Scope](https://img.shields.io/badge/Scope-Demonstrativo-6E34B8?style=flat-square)

**Carteira digital demonstrativa para gerenciamento de cartões e organização financeira, desenvolvida nativamente para iOS.**

</div>

---

## 📋 Índice

- [Sobre o Projeto](#sobre)
- [Problema e Proposta](#proposta)
- [Funcionalidades](#funcionalidades)
- [Estado Atual e Limitações](#estado)
- [Arquitetura](#arquitetura)
- [Telas e Componentes](#componentes)
- [Fluxo de Navegação](#navegacao)
- [Autenticação e Perfil](#autenticacao)
- [Tecnologias](#tecnologias)
- [Integrações e APIs](#integracoes)
- [Banco de Dados](#banco)
- [Regras Financeiras](#regras)
- [Segurança e Privacidade](#seguranca)
- [UI/UX e Animações](#design)
- [Como Executar](#executar)
- [Verificação da Persistência](#verificacao)
- [Estrutura do Projeto](#estrutura)
- [Equipe de Desenvolvimento](#equipe)
- [Documentação Adicional](#documentacao)
- [Aprendizados e Competências](#aprendizados)

---

<a name="sobre"></a>

## 📱 Sobre o Projeto

O **Nubo — Smart Wallet** é um aplicativo iOS desenvolvido para centralizar a organização de múltiplos cartões, a consulta de compras, o acompanhamento de limites e o gerenciamento de preferências individuais em uma interface nativa, moderna e personalizada.

O projeto combina tecnologias do ecossistema Apple com serviços de autenticação, persistência local e integrações com APIs externas.

A aplicação utiliza:

- SwiftUI para construção das interfaces.
- Observation e ViewModels para gerenciamento de estados.
- Firebase Authentication e Google Sign-In para autenticação.
- SwiftData para persistência local.
- SQLite como armazenamento utilizado pelo SwiftData.
- Keychain para armazenamento do CVV dos cartões fictícios.
- APIs externas para geração de cartões demonstrativos e consulta de logotipos.

O desenvolvimento também explora conceitos de arquitetura de software, experiência do usuário, animações nativas e reutilização de componentes.

### 🎯 Objetivos

- Centralizar o gerenciamento de cartões físicos e virtuais.
- Facilitar o acompanhamento de gastos e limites.
- Simplificar a consulta de transações financeiras.
- Oferecer configurações individuais por cartão.
- Demonstrar fluxos de cadastro, solicitação e pagamentos.
- Aplicar boas práticas de arquitetura e desenvolvimento iOS.
- Desenvolver componentes reutilizáveis.
- Proporcionar uma experiência de navegação moderna e fluida.

> [!IMPORTANT]
> O Nubo é um projeto demonstrativo. Os cartões gerados,
> as compras de exemplo e os pagamentos simulados não
> representam operações bancárias reais.
>
> O aplicativo não representa uma instituição financeira,
> não emite cartões bancários reais e não executa pagamentos,
> Pix ou transferências por uma rede bancária.
>
> Utilize exclusivamente cartões e CVVs fictícios.

---

<a name="proposta"></a>

## 💡 Problema e Proposta

### Problema

Pessoas que possuem vários cartões podem encontrar dificuldades
para acompanhar seus gastos, limites, transações e preferências.

A distribuição dessas informações entre diferentes aplicativos
e instituições financeiras torna o gerenciamento cotidiano
mais complexo.

### Principais dificuldades identificadas

- ❌ Informações financeiras descentralizadas.
- ❌ Dificuldade para acompanhar limites individuais.
- ❌ Histórico de compras fragmentado.
- ❌ Necessidade de navegar entre diferentes aplicativos.
- ❌ Gerenciamento fragmentado das preferências dos cartões.
- ❌ Falta de uma visão organizada das informações financeiras.

### Proposta

O Nubo propõe uma experiência unificada para organização
de cartões e acompanhamento de informações financeiras.

A aplicação reúne informações relevantes em uma única interface,
permitindo ao usuário consultar sua carteira digital, acompanhar
transações e modificar preferências dos cartões.

| Problema identificado | Solução proposta |
|---|---|
| Informações financeiras fragmentadas | Carteira digital centralizada |
| Dificuldade de consultar limites | Resumo do cartão e barra de utilização |
| Histórico de compras disperso | Transações associadas ao cartão selecionado |
| Preferências distribuídas | Gerenciamento individual de cartões |
| Interfaces complexas | Navegação nativa, componentes e animações |
| Dificuldade de acompanhar pagamentos | Resumo mensal demonstrativo |

---

<a name="funcionalidades"></a>

## 🚀 Funcionalidades

### 🔐 Autenticação e Conta

- ✅ Login com e-mail e senha.
- ✅ Cadastro de usuário com nome, e-mail e senha.
- ✅ Autenticação com Google.
- ✅ Integração com Firebase Authentication.
- ✅ Gerenciamento de sessão local.
- ✅ Associação dos dados ao identificador do usuário.
- ✅ Consulta das informações do perfil.
- ✅ Seleção e alteração da foto do perfil.
- ✅ Processamento e persistência local da imagem.
- ✅ Confirmação de saída da conta.
- ✅ Encerramento da sessão local e dos provedores de autenticação.

### 🏠 Home — Nubo Wallet

- ✅ Identificação Nubo Wallet.
- ✅ Saudação em português conforme o horário de Brasília.
- ✅ Apresentação do nome e foto do usuário.
- ✅ Carrossel horizontal para seleção dos cartões.
- ✅ Identificação da bandeira do cartão.
- ✅ Apresentação dos últimos quatro dígitos.
- ✅ Identificação da categoria visual do cartão.
- ✅ Nubo Platinum, Nubo Black e Nubo Infinite.
- ✅ Visualização do limite total.
- ✅ Barra animada de utilização do limite.
- ✅ Percentual do limite utilizado.
- ✅ Consulta de transações recentes do cartão selecionado.
- ✅ Atualização dos dados com gesto de puxar para atualizar.
- ✅ Atalhos para as principais funcionalidades.
- ✅ Tab Bar personalizada.
- ✅ Indicador de seleção com fundo branco e ícone roxo.
- ✅ Sincronização do destaque ao retornar das telas internas.

### 💳 Gerenciamento de Cartões

- ✅ Cadastro manual de cartões demonstrativos.
- ✅ Geração de cartões fictícios utilizando CardGenr.
- ✅ Organização de cartões físicos e virtuais.
- ✅ Criação de cartão virtual pela aba Virtual.
- ✅ Solicitação demonstrativa de cartão físico pela aba Físico.
- ✅ Seleção automática do cartão recém-criado.
- ✅ Pilha interativa de cartões com profundidade.
- ✅ Troca de cartão por arraste, toque ou indicadores.
- ✅ Animação elástica utilizando mola.
- ✅ Visualização dos detalhes dos cartões.
- ✅ Interação entre frente e verso.
- ✅ Exclusão de cartões mediante confirmação.
- ✅ Bloqueio e desbloqueio local.
- ✅ Configuração de pagamentos online.
- ✅ Configuração de pagamentos por aproximação.
- ✅ Configuração de saques em terminais eletrônicos.
- ✅ Avisos de confirmação das operações.

### 📊 Limites e Compras

- ✅ Visualização do limite utilizado.
- ✅ Visualização do limite disponível.
- ✅ Ajuste individual do limite por slider.
- ✅ Validação de valor mínimo e máximo.
- ✅ Impedimento de salvar limite inferior ao utilizado.
- ✅ Rascunhos de edição individuais por cartão.
- ✅ Cancelamento de alterações.
- ✅ Gráfico de compras por mês e grupos semanais.
- ✅ Seleção de meses e períodos.
- ✅ Apresentação de valores simulados quando não há compras.
- ✅ Identificação dos dados simulados.
- ✅ Reutilização da pilha interativa de cartões.

### 💸 Pagamentos Demonstrativos

- ✅ Resumo mensal do total pago.
- ✅ Comparação percentual com o mês anterior.
- ✅ Contadores de pagamentos realizados.
- ✅ Contadores de pagamentos agendados.
- ✅ Seleção de meses.
- ✅ Identificação do próximo pagamento.
- ✅ Histórico de pagamentos.
- ✅ Filtro Todos.
- ✅ Filtro Pagos.
- ✅ Filtro Agendados.
- ✅ Tratamento da ausência de base válida para comparação.

### 🛍️ Transações

- ✅ Histórico associado ao cartão selecionado.
- ✅ Identificação dos estabelecimentos.
- ✅ Apresentação da categoria da compra.
- ✅ Apresentação da data.
- ✅ Apresentação dos valores.
- ✅ Diferenciação entre entradas e despesas.
- ✅ Formatação monetária em reais.
- ✅ Logotipos remotos dos estabelecimentos.
- ✅ Imagens locais ou ícones de fallback.
- ✅ Estado vazio quando não existem transações.

---

<a name="estado"></a>

## 🚧 Estado Atual e Limitações

O projeto combina funcionalidades implementadas, dados
demonstrativos e recursos disponíveis apenas na camada de dados.

| Recurso | Situação | Observação |
|---|---|---|
| Login por e-mail e senha | ✅ Implementado | Firebase Authentication |
| Login com Google | ✅ Implementado | Google Sign-In e Firebase |
| Login com Apple | 🟡 Pendente | Botão presente, provedor não configurado |
| Cadastro de usuários | ✅ Implementado | Firebase Authentication |
| Perfil e alteração de foto | ✅ Implementado | Persistência local |
| Edição do nome pelo perfil | 🟡 Pendente | Não possui formulário dedicado |
| Cadastro de cartões | ✅ Implementado | Persistência local |
| Preferências dos cartões | ✅ Implementado | Persistência local |
| Alteração de limite | ✅ Implementado | Validação individual |
| Criação de cartão virtual | 🧪 Demonstrativo | Geração fictícia e cadastro local |
| Solicitação de cartão físico | 🧪 Demonstrativo | Registro local |
| Pagamentos | 🧪 Dados mockados | Dados em memória |
| Transferências | 📦 Camada de dados | Repositório local |
| Status renda | ✅ Implementado parcialmente | Compras e limites |
| Saldo da conta | 📦 Camada de dados | Home destaca o limite do cartão |
| Face ID | 🟡 Não implementado | Configuração demonstrativa |
| Autenticação em duas etapas | 🟡 Não implementado | Configuração demonstrativa |
| Alteração de senha do cartão | 🟡 Pendente | Apresenta aviso de indisponibilidade |
| Exclusão dos dados da conta | 📦 Camada de dados | Sem fluxo dedicado na interface |
| Notificações push | 🟡 Não implementado | Avisos atuais são locais |
| Sincronização financeira em nuvem | 🟡 Não implementado | Persistência financeira local |
| Restauração automática da Home | 🟡 Não implementado | ContentView inicia pelo onboarding |

### Observações

- A tela Pagamentos não executa pagamentos bancários reais.
- O atalho Transferências da Home direciona atualmente
  para a tela de limites.
- A tela Status renda apresenta compras e limites,
  não uma análise completa de renda.
- A persistência da sessão local não significa que
  a Home seja restaurada automaticamente.
- O aplicativo inicia pelo onboarding e segue
  pelo fluxo de autenticação.

---

<a name="arquitetura"></a>

## 🏗️ Arquitetura

O projeto utiliza uma arquitetura baseada em **MVVM
(Model-View-ViewModel)**, complementada por protocolos
de repositório e uma camada de persistência com SwiftData.

Essa abordagem organiza as responsabilidades da aplicação,
separando a interface visual, os estados das telas, os modelos,
as regras de negócio e o acesso aos dados.

Os principais ViewModels utilizam:

- `@Observable` para observação de estado.
- `@MainActor` para coordenação das operações relacionadas
  à interface.
- `async/await` para operações assíncronas.
- Injeção de dependências em pontos que permitem substituir
  os repositórios.

A arquitetura não é rígida em todas as telas.
A `PaymentsView`, por exemplo, contém seus próprios
modelos e dados demonstrativos.

### 📐 Diagrama da Arquitetura

```mermaid
graph TB

    User(["👤 Usuário"])

    subgraph UI["🎨 Camada de Apresentação"]
        Views["SwiftUI Views"]
        Components["Components"]
        Payments["PaymentsView - Mocks em memória"]
    end

    subgraph Application["⚙️ Camada de Aplicação"]
        ViewModels["ViewModels"]
        Observation["Observation"]
    end

    subgraph Domain["📦 Camada de Domínio"]
        Models["Models"]
        Money["Money"]
        Rules["Regras de negócio"]
    end

    subgraph Data["💾 Camada de Persistência"]
        Repositories["Repositories"]
        AppDatabase["AppDatabase"]
        SwiftData["SwiftData"]
        SQLite[("SQLite")]
        SecretStore["CardSecretStore"]
        Keychain["iOS Keychain"]
        Memory["Fallback em memória"]
    end

    subgraph External["🌐 Integrações Externas"]
        Firebase["Firebase Authentication"]
        Google["Google Sign-In"]
        CardAPI["CardGenr API / URLSession"]
        LogoAPI["Hunter.io Logos / AsyncImage"]
    end

    User --> Views

    Views --> Components
    Views --> Payments
    Views --> ViewModels

    ViewModels --> Observation
    ViewModels --> Models
    ViewModels --> Money
    ViewModels --> Rules
    ViewModels --> Repositories

    Repositories --> AppDatabase
    AppDatabase --> SwiftData
    SwiftData --> SQLite

    Repositories --> SecretStore
    SecretStore --> Keychain

    AppDatabase -.-> Memory
    SecretStore -.-> Memory

    ViewModels --> Firebase
    ViewModels --> Google
    Google --> Firebase

    ViewModels --> CardAPI
    Components --> LogoAPI

    style User fill:#F0E5FF,stroke:#6E34B8,color:#210B42
    style Views fill:#6E34B8,stroke:#51218D,color:#FFFFFF
    style ViewModels fill:#8951CE,stroke:#6E34B8,color:#FFFFFF
    style Repositories fill:#E9D9FC,stroke:#6E34B8,color:#210B42
    style SQLite fill:#003B57,stroke:#003B57,color:#FFFFFF
    style Firebase fill:#FFCA28,stroke:#F57C00,color:#222222
    style Keychain fill:#DDF4E5,stroke:#218A52,color:#174D30
    style Memory fill:#FFF1D6,stroke:#D99528,color:#210B42
```

> Os diagramas apresentam uma visão lógica das responsabilidades
> e dos fluxos da aplicação, não todas as dependências físicas
> existentes entre os arquivos.

### 🧩 Responsabilidades das Camadas

| Camada | Responsabilidade |
|---|---|
| 🎨 Views | Apresentação visual e interação com o usuário |
| 🧱 Components | Elementos visuais reutilizáveis |
| ⚙️ ViewModels | Coordenação dos estados e ações |
| 📦 Domain e Models | Representação dos dados e regras |
| 💰 Money | Representação e conversão monetária |
| 🔄 Repositories | Consulta e alteração dos dados |
| 💾 AppDatabase | Centralização do schema |
| 💾 SwiftData | Persistência local |
| 🔐 CardSecretStore | Abstração do armazenamento de CVV fictício |
| 🌐 External Services | Autenticação e comunicação com APIs |

### ⚙️ ViewModels Principais

| ViewModel | Responsabilidade |
|---|---|
| `LoginViewModel` | Login, cadastro e autenticação Google |
| `WalletViewModel` | Cartões, seleção, preferências, transações e limites |
| `CardLimitViewModel` | Gráfico, período e edição de limites |
| `UserProfileViewModel` | Carregamento do perfil e processamento da foto |
| `CardGeneratorViewModel` | Geração de cartões por bandeira |

### 🔄 Fluxo de Comunicação

1. O usuário executa uma ação na interface.
2. A View encaminha a ação ao ViewModel.
3. O ViewModel processa a ação.
4. O repositório consulta ou altera os dados.
5. O SwiftData realiza a operação local.
6. O resultado retorna ao ViewModel.
7. O estado observado é atualizado.
8. A interface apresenta os dados ou uma mensagem de erro.

### 📡 Diagrama de Sequência

```mermaid
sequenceDiagram

    actor U as Usuário
    participant V as SwiftUI View
    participant VM as ViewModel
    participant R as Repository
    participant SD as SwiftData
    participant DB as SQLite

    U->>V: Executa uma ação
    V->>VM: Solicita processamento
    VM->>R: Consulta ou altera informações
    R->>SD: Executa operação local
    SD->>DB: Acessa dados persistidos

    DB-->>SD: Retorna registros
    SD-->>R: Retorna resultado
    R-->>VM: Entrega dados ou erro
    VM-->>V: Atualiza estado observado
    V-->>U: Apresenta resultado
```

### Benefícios da Arquitetura

- Separação de responsabilidades.
- Organização do código.
- Facilidade de manutenção.
- Reutilização de componentes.
- Gerenciamento de estados.
- Menor acoplamento entre interface e persistência.
- Possibilidade de substituição de dependências.
- Possibilidade de evolução para armazenamento externo.

---

<a name="componentes"></a>

## 🧩 Telas e Componentes

### 📱 Telas Principais

| Tela | Responsabilidade |
|---|---|
| `ContentView` | Onboarding e fluxo de entrada |
| `OnboardingView` | Apresentação da identidade do Nubo |
| `LoginView` | Autenticação e acesso ao cadastro |
| `RegisterView` | Cadastro de usuários |
| `HomeView` | Carteira, cartão selecionado e navegação |
| `CardSettingsView` | Meus cartões, preferências e criação |
| `CardLimitView` | Compras por período e ajuste do limite |
| `CardDetailsView` | Dados, CVV fictício, endereço e exclusão |
| `AddWalletCardSheet` | Formulário de cadastro manual |
| `YourCardView` | Confirmação e apresentação do cartão criado |
| `PurchasesView` | Histórico de transações do cartão |
| `PaymentsView` | Resumo e histórico de pagamentos mockados |
| `AccountSettingsView` | Perfil, foto, saída e configurações |
| `DatabaseDebugView` | Inspeção da persistência em builds DEBUG |

### 👋 OnboardingView

**Responsabilidade:** apresentação inicial do aplicativo.

- Identidade visual.
- Fundo animado.
- Introdução à proposta.
- Entrada no fluxo de autenticação.

### 🔐 LoginView

**Responsabilidade:** autenticação do usuário.

- Login por e-mail e senha.
- Google Sign-In.
- Integração com Firebase.
- Acesso ao cadastro.
- Apresentação dos estados de autenticação.

### 📝 RegisterView

**Responsabilidade:** criação de contas.

- Nome.
- E-mail.
- Senha.
- Cadastro no Firebase.
- Registro do perfil.

### 🏠 HomeView

**Responsabilidade:** apresentação da carteira digital.

- Informações do perfil.
- Seleção horizontal dos cartões.
- Categoria e bandeira.
- Numeração parcial.
- Limite total.
- Barra de utilização.
- Percentual utilizado.
- Transações recentes.
- Atalhos e navegação inferior.

### 💳 CardSettingsView

**Responsabilidade:** gerenciamento dos cartões.

- Cartões físicos e virtuais.
- Pilha interativa.
- Criação de cartão virtual.
- Solicitação demonstrativa de cartão físico.
- Configurações individuais.
- Bloqueio e desbloqueio.
- Acesso aos detalhes.

### 📊 CardLimitView

**Responsabilidade:** acompanhamento das compras
e gerenciamento dos limites.

- Gráfico mensal.
- Seleção de período.
- Grupos semanais.
- Cartão selecionado.
- Limite utilizado e disponível.
- Slider de ajuste.
- Salvar e cancelar.

### 📋 CardDetailsView

**Responsabilidade:** apresentação dos detalhes do cartão.

- Titular.
- Bandeira.
- Número mascarado.
- Validade.
- CVV fictício quando disponível.
- Dados de endereço.
- Interação de frente e verso.
- Exclusão mediante confirmação.

O limite e o valor utilizado são consultados principalmente
na Home e na CardLimitView.

### ➕ AddWalletCardSheet

**Responsabilidade:** cadastro manual de cartões.

O componente está declarado no arquivo `YourCardView.swift`,
mas possui uma responsabilidade diferente da tela de confirmação.

### ✅ YourCardView

**Responsabilidade:** apresentação da confirmação
e do cartão criado.

### 🛍️ PurchasesView

**Responsabilidade:** consulta de transações do cartão selecionado.

- Estabelecimento.
- Categoria.
- Data.
- Valor.
- Logotipo.
- Histórico de compras.
- Estado vazio.

### 💸 PaymentsView

**Responsabilidade:** apresentação de pagamentos demonstrativos.

- Resumo mensal.
- Comparação percentual.
- Próximo pagamento.
- Pagamentos realizados.
- Pagamentos agendados.
- Histórico e filtros.

### ⚙️ AccountSettingsView

**Responsabilidade:** configurações e informações do usuário.

- Consulta do perfil.
- Alteração da foto.
- Resumos de configurações.
- Confirmação de saída.

### 🧪 DatabaseDebugView

**Responsabilidade:** disponibilizar ferramentas de inspeção
e verificação da persistência em builds DEBUG.

Essa tela não integra o fluxo principal de navegação.

---

### 🧱 Componentes Reutilizáveis

| Componente | Finalidade |
|---|---|
| `InteractiveWalletCardStack` | Pilha de cartões utilizada em Meus cartões e Status renda |
| `WalletCardCarousel` | Seleção horizontal na Home |
| `WalletCardView` | Representação visual do cartão |
| `WalletCardBackground` | Artes de fundo derivadas do identificador |
| `WalletCardAppearance` | Aparência e categoria visual estáveis |
| `FlippableWalletCard` | Interação de frente e verso |
| `WalletCardFlip` | Animação reutilizável de rotação |
| `PurchaseWaveChart` | Gráfico interativo de compras |
| `CardRequestNoticeModifier` | Avisos temporários |
| `TransactionMerchantLogo` | Carregamento de logotipos e fallback |
| `ProfileAvatarView` | Foto do perfil ou representação padrão |
| `AnimatedBackground` | Fundo animado |
| `PrimaryButton` | Botão reutilizável |
| `LoginInputField` | Campo de autenticação |
| `SocialLoginButton` | Botão de autenticação social |

---

<a name="navegacao"></a>

## 🧭 Fluxo de Navegação

O aplicativo organiza suas funcionalidades a partir de um
fluxo inicial de apresentação e autenticação, seguido pela
área principal de gerenciamento financeiro.

### Diagrama Geral de Navegação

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
    Manual["➕ Cadastro manual"]
    Physical["Solicitação física simulada"]
    Virtual["Criação virtual fictícia"]
    Confirmation["✅ Confirmação do cartão"]

    Stats["📊 Status renda e limites"]
    Payments["💸 Pagamentos mockados"]
    Purchases["🛍️ Compras e transações"]

    Settings["⚙️ Configurações e perfil"]
    Logout["🚪 Confirmar saída"]

    Start --> Onboarding
    Onboarding --> Login

    Login --> Register
    Register --> Auth
    Login --> Auth

    Auth -->|Sim| Home
    Auth -->|Não| Login

    Home --> Cards
    Home --> Stats
    Home --> Payments
    Home --> Purchases
    Home --> Settings

    Cards --> Details
    Cards --> Manual
    Cards --> Physical
    Cards --> Virtual

    Manual --> Confirmation
    Physical --> Confirmation
    Virtual --> Confirmation

    Settings --> Logout
    Logout --> Onboarding

    style Start fill:#6E34B8,stroke:#51218D,color:#FFFFFF
    style Home fill:#6E34B8,stroke:#51218D,color:#FFFFFF
    style Onboarding fill:#6E34B8,color:#FFFFFF
    style Login fill:#E9D9FC,stroke:#6E34B8,color:#210B42
    style Cards fill:#B48CE7,stroke:#6E34B8,color:#210B42
    style Stats fill:#D5B9F5,stroke:#6E34B8,color:#210B42
    style Auth fill:#FFF1D6,stroke:#D99528,color:#210B42
    style Logout fill:#FCE5E8,stroke:#D33C4A,color:#852330
```

### 🧭 Tab Bar Personalizada

A barra de navegação inferior possui:

- Fundo roxo.
- Curva superior personalizada.
- Ícones próprios.
- Botão central elevado para cartões.
- Indicador de seleção com fundo branco.
- Ícone selecionado em roxo.
- Animação suave de seleção.
- Sincronização do destaque ao retornar das telas internas.

Parte dos itens abre telas pela navegação, enquanto
Início e Meus cartões alternam o conteúdo principal.

---

<a name="autenticacao"></a>

## 🔐 Autenticação e Perfil

O Nubo utiliza Firebase Authentication para gerenciamento
da autenticação e criação das contas.

### Métodos de Autenticação

| Método | Tecnologia | Estado |
|---|---|---|
| E-mail e senha | Firebase Authentication | ✅ Integrado |
| Cadastro | Firebase Authentication | ✅ Integrado |
| Google | Google Sign-In e Firebase | ✅ Integrado |
| Apple | Botão presente na interface | 🟡 Pendente |
| Sessão local | SwiftData | ✅ Implementado |

O cadastro também atualiza o nome do usuário no Firebase.

### 🔄 Fluxo de Autenticação com Google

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
    U-->>G: Seleciona e autoriza

    G-->>VM: Retorna tokens
    VM->>F: Autentica com a credencial Google

    alt Autenticação bem-sucedida

        F-->>VM: Retorna usuário autenticado
        VM->>DB: Atualiza perfil e sessão local
        VM-->>L: Informa sucesso
        L->>H: Apresenta a carteira

    else Falha na autenticação

        F-->>VM: Retorna erro
        VM-->>L: Atualiza estado de erro
        L-->>U: Apresenta mensagem

    end
```

### 👤 Perfil do Usuário

- O identificador do Firebase é utilizado como referência
  do usuário local.
- A sessão local registra o usuário ativo.
- A foto selecionada é redimensionada para até 1024 pixels
  no maior lado.
- A imagem é convertida para JPEG antes da persistência.
- A foto local é preservada em logins posteriores.
- A alteração da foto não representa envio para um serviço
  de armazenamento em nuvem.

### 🚪 Encerramento da Sessão

O fluxo de saída:

1. Solicita confirmação.
2. Limpa a sessão local.
3. Solicita encerramento da sessão Firebase.
4. Encerra a sessão Google.
5. Retorna ao fluxo inicial.

Sair da conta não apaga os dados locais associados ao usuário.

---

<a name="tecnologias"></a>

## 🛠️ Tecnologias

### 📱 Desenvolvimento Mobile

| Tecnologia | Descrição |
|---|---|
| ![Swift](https://img.shields.io/badge/Swift-F05138?logo=swift&logoColor=white) | Linguagem principal |
| ![SwiftUI](https://img.shields.io/badge/SwiftUI-6E34B8?logo=swift&logoColor=white) | Interfaces, navegação e animações |
| ![Xcode](https://img.shields.io/badge/Xcode-147EFB?logo=xcode&logoColor=white) | Ambiente de desenvolvimento |
| ![iOS](https://img.shields.io/badge/iOS-000000?logo=apple&logoColor=white) | Plataforma de execução |

### ⚙️ Frameworks Nativos

| Tecnologia | Finalidade |
|---|---|
| Observation | Gerenciamento de estado com `@Observable` |
| Swift Concurrency | Operações assíncronas com `async/await` |
| Foundation | Datas, moedas, modelos e rede |
| URLSession | Comunicação com CardGenr |
| PhotosUI | Seleção da imagem de perfil |
| UIKit | Processamento de imagens e apresentação do login Google |
| Security | Integração com Keychain |

### 💾 Persistência

| Tecnologia | Descrição |
|---|---|
| ![SwiftData](https://img.shields.io/badge/SwiftData-6E34B8?logo=swift&logoColor=white) | Modelagem e persistência local |
| ![SQLite](https://img.shields.io/badge/SQLite-003B57?logo=sqlite&logoColor=white) | Armazenamento local |
| ![Keychain](https://img.shields.io/badge/Keychain-333333?logo=apple&logoColor=white) | Armazenamento do CVV fictício |

### 🔐 Autenticação

| Tecnologia | Descrição |
|---|---|
| ![Firebase](https://img.shields.io/badge/FirebaseAuth-FFCA28?logo=firebase&logoColor=black) | Autenticação dos usuários |
| ![FirebaseCore](https://img.shields.io/badge/FirebaseCore-FFCA28?logo=firebase&logoColor=black) | Inicialização do Firebase |
| ![Google](https://img.shields.io/badge/GoogleSignIn-4285F4?logo=google&logoColor=white) | Autenticação Google |

### 🌐 Integrações

| Tecnologia | Finalidade |
|---|---|
| CardGenr API | Geração de cartões fictícios |
| Hunter.io Logos API | Consulta de logotipos |

### 🏗️ Arquitetura e Gerenciamento

- MVVM.
- Repository Pattern.
- Protocolos.
- Injeção de dependências.
- Gerenciamento de estados.
- Separação de responsabilidades.
- Componentização de interfaces.
- Swift Package Manager.

### 🔧 Versionamento

![Git](https://img.shields.io/badge/Git-F05032?style=flat-square&logo=git&logoColor=white)
![GitHub](https://img.shields.io/badge/GitHub-181717?style=flat-square&logo=github&logoColor=white)

- Git.
- GitHub.
- Desenvolvimento colaborativo.
- Integração de branches.
- Code review.

### 📋 Configuração Atual do Projeto

| Parâmetro | Configuração |
|---|---|
| SWIFT_VERSION | 5.0 |
| Modo de linguagem | Swift 5 |
| Isolamento padrão | MainActor |
| Approachable Concurrency | Habilitado |
| Plataformas | iOS e iOS Simulator |
| Famílias de dispositivos | iPhone e iPad |
| Deployment target | iOS 27.2 |
| Dependências | Swift Package Manager |

> [!NOTE]
> O modo de linguagem Swift 5 não significa que um compilador
> antigo seja suficiente.
>
> O projeto utiliza recursos recentes de Swift e SwiftUI
> e necessita de um Xcode compatível com sua configuração,
> formato e deployment target.
>
> A configuração para iPad não representa uma validação
> completa da interface nesse dispositivo.

---

<a name="integracoes"></a>

## 🌐 Integrações e APIs

O Nubo utiliza serviços externos para complementar
suas funcionalidades.

### 📡 Diagrama de Integrações

```mermaid
graph LR

    Nubo["📱 Nubo App"]

    Firebase["🔥 Firebase Authentication"]
    Google["Google Sign-In"]
    Cards["💳 CardGenr API"]
    Logos["🖼️ Hunter.io Logos API"]

    Data[("SwiftData / SQLite")]
    Keychain["🔐 Keychain"]

    Nubo <-->|Autenticação| Firebase
    Google -->|Credenciais| Firebase

    Nubo <-->|Cartões fictícios| Cards
    Nubo <-->|Logotipos| Logos

    Nubo <-->|Persistência local| Data
    Nubo <-->|CVV fictício| Keychain

    style Nubo fill:#6E34B8,stroke:#51218D,color:#FFFFFF
    style Firebase fill:#FFCA28,stroke:#F57C00,color:#222222
    style Google fill:#4285F4,stroke:#3367D6,color:#FFFFFF
    style Cards fill:#E9D9FC,stroke:#6E34B8,color:#210B42
    style Logos fill:#E9D9FC,stroke:#6E34B8,color:#210B42
    style Data fill:#003B57,color:#FFFFFF
    style Keychain fill:#DDF4E5,stroke:#218A52,color:#174D30
```

### 💳 CardGenr API

API responsável pela geração de dados fictícios de cartões.

**Endpoint:**

```text
https://cardgenr.com/api/v1/generate
```

#### Configuração da Requisição

| Propriedade | Configuração |
|---|---|
| Método HTTP | GET |
| Endpoint | `/api/v1/generate` |
| Parâmetro `type` | Bandeira selecionada |
| Parâmetro `count` | 1 |
| Parâmetro `country` | BR |
| Formato de resposta | JSON |
| Timeout | 20 segundos |
| Cliente HTTP | URLSession |
| Bandeiras iniciais | Visa e Mastercard |

#### Tratamento da Integração

- Validação do status HTTP.
- Decodificação da resposta JSON.
- Tratamento de respostas inválidas.
- Tratamento da ausência de cartões.
- Utilização de dados fictícios.

A integração participa da carga inicial de uma carteira
sem cartões e dos fluxos de solicitação física e criação virtual.

> [!IMPORTANT]
> Os cartões gerados são destinados exclusivamente
> à demonstração e ao desenvolvimento.
> A geração não representa emissão de cartões bancários reais.

### 🖼️ Hunter.io Logos API

Responsável por consultar logotipos de estabelecimentos
a partir de seus domínios.

**Endpoint:**

```text
https://logos.hunter.io/{dominio}
```

**Exemplo:**

```text
https://logos.hunter.io/netflix.com
```

#### Exemplos de Domínios

| Estabelecimento | Domínio |
|---|---|
| Netflix | `netflix.com` |
| Amazon | `amazon.com` |
| Spotify | `spotify.com` |
| Steam | `steampowered.com` |
| Adidas | `adidas.com` |
| PayPal | `paypal.com` |

#### Comportamento do Componente

O `TransactionMerchantLogo` utiliza `AsyncImage`.

- Apresenta indicador de carregamento.
- Consulta o logotipo pelo domínio.
- Utiliza imagem local em caso de falha, quando disponível.
- Apresenta ícone padrão quando não existe outra imagem.

### 🔥 Firebase e Google

As integrações são responsáveis pela autenticação
e gerenciamento de contas.

Os dados financeiros da carteira permanecem locais.

A utilização do Firebase Authentication não implica
sincronização financeira com Firestore ou outro banco remoto.

---

<a name="banco"></a>

## 🗄️ Banco de Dados

### 📌 Configuração Geral

A persistência utiliza **SwiftData com armazenamento SQLite**.

O schema é centralizado em `AppDatabase`.

Os registros são organizados por usuário, utilizando
identificadores como:

- `userID`
- `cardID`
- `accountID`

Essas associações representam relacionamentos lógicos,
não necessariamente chaves estrangeiras físicas
ou relacionamentos automáticos do SwiftData.

### 📦 Entidades Persistidas

| Entidade | Responsabilidade |
|---|---|
| `UserProfileEntity` | Nome, e-mail, provedor e foto |
| `SessionEntity` | Referência ao usuário ativo |
| `AccountEntity` | Conta e saldo local |
| `CardEntity` | Dados dos cartões |
| `CardPreferencesEntity` | Preferências individuais |
| `TransactionEntity` | Movimentações financeiras |
| `TransferEntity` | Transferências demonstrativas |
| `NotificationEntity` | Notificações persistidas |
| `CardRequestEntity` | Solicitações de cartão físico |

### Modelos de Domínio

Entre os modelos de domínio estão:

- `UserProfile`
- `WalletAccount`
- `WalletCard`
- `WalletTransaction`
- `WalletTransfer`
- `WalletNotification`
- `PhysicalCardRequest`

### 📐 Diagrama de Classes

O diagrama apresenta a modelagem lógica descrita
na documentação original, utilizando os nomes das
entidades persistidas identificadas no projeto.

Consulte os arquivos em `Persistence/Entities`
para conferir as declarações atuais.

```mermaid
classDiagram

    direction LR

    class UserProfileEntity {
        +String id
        +String name
        +String email
        +String providerRaw
        +Data? avatarData
        +Date createdAt
        +Date lastLoginAt
    }

    class SessionEntity {
        +String key
        +String? userID
        +Date? signedInAt
    }

    class AccountEntity {
        +String id
        +String userID
        +String bankName
        +String currencyCode
        +Int balanceCents
        +Date updatedAt
    }

    class CardEntity {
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

    class CardPreferencesEntity {
        +String cardID
        +String userID
        +Bool onlinePayments
        +Bool contactlessPayments
        +Bool atmWithdrawals
        +Bool isBlocked
        +Date updatedAt
    }

    class TransactionEntity {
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

    class TransferEntity {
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

    class NotificationEntity {
        +String id
        +String userID
        +String title
        +String message
        +Int? amountCents
        +String? directionRaw
        +Date date
        +Bool isRead
    }

    class CardRequestEntity {
        +String id
        +String userID
        +String? cardID
        +String statusRaw
        +Date createdAt
        +Date updatedAt
    }

    UserProfileEntity "1" --> "0..1" AccountEntity : possui
    UserProfileEntity "1" --> "0..*" CardEntity : possui
    UserProfileEntity "1" --> "0..*" TransactionEntity : possui
    UserProfileEntity "1" --> "0..*" TransferEntity : realiza
    UserProfileEntity "1" --> "0..*" NotificationEntity : recebe
    UserProfileEntity "1" --> "0..*" CardRequestEntity : solicita

    SessionEntity "0..1" --> "1" UserProfileEntity : identifica

    CardEntity "1" --> "1" CardPreferencesEntity : possui

    AccountEntity "1" --> "0..*" TransactionEntity : movimenta

    TransferEntity "1" --> "0..1" TransactionEntity : gera

    CardRequestEntity "0..*" --> "0..1" CardEntity : utiliza

    CardEntity "0..1" --> "0..*" TransactionEntity : registra
```

## 🔗 Diagrama Entidade-Relacionamento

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

### 👥 Organização dos Dados por Usuário

- As consultas dos repositórios consideram o usuário ativo.
- O identificador Firebase associa o perfil aos registros locais.
- Sem sessão local, a camada de dados utiliza
  o identificador de demonstração.
- Uma conta local é criada quando necessária.
- Os dados de diferentes usuários permanecem
  logicamente separados.
- Essa separação não substitui regras de autorização
  de um backend.

### 💰 Representação Monetária

Os valores financeiros persistidos utilizam números
inteiros em centavos.

O tipo `Money` realiza:

- Conversão entre centavos e Decimal.
- Arredondamento.
- Formatação em BRL.
- Utilização do locale `pt_BR`.

| Valor apresentado | Valor armazenado |
|---|---:|
| R$ 1,00 | `100` |
| R$ 29,90 | `2990` |
| R$ 500,00 | `50000` |
| R$ 5.896,00 | `589600` |
| R$ 50.000,00 | `5000000` |

Essa abordagem permite representar valores monetários
sem depender diretamente de números de ponto flutuante
para a persistência.

### ⚠️ Fallbacks de Persistência

| Falha | Alternativa | Consequência |
|---|---|---|
| Banco em disco indisponível | Banco em memória | Alterações não sobrevivem ao encerramento |
| Keychain indisponível | Armazenamento de segredos em memória | CVV fictício não permanece após encerrar |

Os motivos das falhas são registrados no console
para auxiliar o diagnóstico.

---

<a name="regras"></a>

## 📊 Regras Financeiras e Dados Demonstrativos

### 🎚️ Gerenciamento de Limites

| Regra | Valor ou comportamento |
|---|---|
| Limite mínimo | R$ 1,00 |
| Limite máximo | R$ 50.000,00 |
| Limite padrão de novos cartões | R$ 50.000,00 |
| Validação | Novo limite não pode ser inferior ao utilizado |
| Persistência | Individual por cartão |
| Rascunho de alteração | Separado por cartão |
| Cancelamento | Descarta os rascunhos de edição |

### Cálculo do Crédito Utilizado

```text
Crédito utilizado =
    soma das despesas associadas ao cartão
```

```text
Limite disponível =
    max(0, limite total - crédito utilizado)
```

```text
Percentual utilizado =
    (crédito utilizado / limite total) × 100
```

Na Home, a fração visual da barra é limitada
ao intervalo de 0% a 100%.

O cálculo atual não implementa:

- Fechamento de fatura.
- Compensação de pagamentos.
- Parcelamento.
- Recomposição de limite por instituição financeira.

### Fluxo de Alteração do Limite

```mermaid
flowchart TD

    Select["Selecionar cartão"]

    Used["Calcular despesas associadas"]
    Total["Consultar limite total"]

    Available["Calcular disponível e percentual"]

    Edit["Editar novo limite"]

    Validation{"Dentro da faixa permitida e não inferior ao utilizado?"}

    Success["✅ Salvar limite individual"]
    Error["❌ Informar valor inválido"]

    Select --> Used
    Select --> Total

    Used --> Available
    Total --> Available

    Available --> Edit

    Edit --> Validation

    Validation -->|Sim| Success
    Validation -->|Não| Error

    style Select fill:#6E34B8,color:#FFFFFF
    style Validation fill:#FFF1D6,color:#210B42
    style Success fill:#DDF4E5,stroke:#218A52,color:#174D30
    style Error fill:#FCE5E8,stroke:#D33C4A,color:#852330
```

### 💳 Categorias Visuais dos Cartões

O Nubo utiliza três categorias visuais principais.

![Platinum](https://img.shields.io/badge/Nubo-Platinum-6E34B8?style=for-the-badge)
![Black](https://img.shields.io/badge/Nubo-Black-181818?style=for-the-badge)
![Infinite](https://img.shields.io/badge/Nubo-Infinite-5754B5?style=for-the-badge)

| Categoria | Identificação |
|---|---|
| Nubo Platinum | Categoria visual de apresentação |
| Nubo Black | Categoria visual de apresentação |
| Nubo Infinite | Categoria visual de apresentação |

A aparência é derivada do identificador aleatório
persistido do cartão.

Dessa forma, a categoria visual permanece estável
entre telas e execuções sem exigir um campo adicional
no banco de dados.

Essas categorias não representam produtos
financeiros contratados.

### 🛍️ Geração de Transações Demonstrativas

O `SampleCardTransactionSeeder` cria compras fictícias
associadas aos cartões.

| Propriedade | Configuração |
|---|---|
| Quantidade | Entre 1 e 20 compras por geração |
| Valor mínimo | R$ 10,00 |
| Valor máximo | R$ 300,00 |
| Período | Últimos 90 dias |
| Estabelecimentos | Dados de exemplo |
| Categorias | Dados de exemplo |
| Domínios | Dados de exemplo |

Os registros podem ser gerados:

- Durante o cadastro de um cartão.
- Durante a carga de cartões sem transações.

### 📈 Gráfico de Compras

A tela Status renda:

- Agrupa compras por mês.
- Distribui os valores em cinco grupos semanais.
- Permite selecionar meses.

Quando não existem compras no período,
o gráfico pode gerar valores simulados estáveis,
identificados na interface.

Os valores simulados:

- Não são persistidos como transações.
- Não são contabilizados no crédito utilizado.

### 💸 Pagamentos Mockados

A `PaymentsView` utiliza dados próprios em memória,
separados dos repositórios financeiros.

| Período | Total pago | Comparação aproximada |
|---|---:|---:|
| Outubro de 2026 | R$ 400,00 | -11% |
| Novembro de 2026 | R$ 516,14 | +29% |
| Dezembro de 2026 | R$ 454,20 | -12% |

Setembro fornece a base de comparação para outubro.

### Cálculo da Variação Mensal

```text
Variação percentual =

    ((Total atual - Total anterior) / Total anterior) × 100
```

### Regras da Tela de Pagamentos

- Somente pagamentos realizados integram o total pago.
- Pagamentos agendados são contabilizados separadamente.
- Os filtros atuam sobre o histórico do mês selecionado.
- O resumo mensal permanece independente dos filtros.
- Sem total anterior positivo, a interface informa
  a ausência de uma base válida de comparação.
- Selecionar outro mês não executa pagamentos.
- Os dados mockados não alteram o banco de dados.

---

<a name="seguranca"></a>

## 🛡️ Segurança e Privacidade

O projeto utiliza mecanismos de autenticação
e armazenamento do ecossistema Apple,
com foco na organização das informações
no contexto demonstrativo.

### 🔐 Organização das Informações

| Informação | Armazenamento ou tratamento |
|---|---|
| Dados do perfil | SwiftData |
| Foto do usuário | SwiftData |
| Sessão local | SwiftData |
| Identificador do usuário | Firebase e persistência local |
| Dados da conta | SwiftData |
| Dados dos cartões | SwiftData |
| Preferências | SwiftData |
| Transações | SwiftData |
| Solicitações | SwiftData |
| Últimos quatro dígitos | Entidade do cartão |
| Número completo | Não persistido na entidade do cartão |
| CVV fictício | Keychain, com memória como fallback |
| Senha da conta | Encaminhada ao Firebase |

O schema local não possui um campo destinado
ao armazenamento da senha de login.

O número completo do cartão pode existir temporariamente
em memória durante o cadastro, a resposta da API
e a confirmação do cartão.

### 🔑 Armazenamento do CVV Fictício

O `CardSecretStore` abstrai o armazenamento
das informações demonstrativas de segurança.

A configuração do Keychain indicada pelo projeto é:

```swift
kSecAttrAccessibleWhenUnlockedThisDeviceOnly
```

A entidade persistida do cartão não possui um campo de CVV.

O modelo de apresentação pode receber o CVV fictício
recuperado do armazenamento de segredos para exibição
nos detalhes ou no verso do cartão.

### Diagrama de Armazenamento

```mermaid
flowchart TD

    App["📱 Nubo"]

    App --> Auth["🔐 Autenticação"]
    App --> Repositories["Repositories"]

    Auth --> Firebase["Firebase Authentication"]

    Repositories --> SwiftData["SwiftData"]
    SwiftData --> SQLite[("SQLite")]

    Repositories --> SecretStore["CardSecretStore"]
    SecretStore --> Keychain["iOS Keychain"]

    SQLite --> Profile["Perfis e contas"]
    SQLite --> Cards["Cartões e últimos quatro dígitos"]
    SQLite --> Transactions["Transações"]
    SQLite --> Preferences["Preferências"]

    SecretStore -.-> Memory["Fallback em memória"]
    SwiftData -.-> Memory

    style App fill:#6E34B8,color:#FFFFFF
    style Firebase fill:#FFCA28,color:#222222
    style SQLite fill:#003B57,color:#FFFFFF
    style Keychain fill:#DDF4E5,stroke:#218A52,color:#174D30
    style Memory fill:#FFF1D6,color:#210B42
```

### Cuidados Implementados

- ✅ Consultas pelo usuário ativo.
- ✅ Organização lógica dos dados.
- ✅ Numeração mascarada na carteira.
- ✅ Confirmação de exclusão do cartão.
- ✅ Confirmação de saída da conta.
- ✅ Retorno do cartão à frente quando a cena
  deixa de estar ativa.
- ✅ Separação do CVV fictício dos demais registros.
- ✅ Tratamento de fallback.

### Limitações da Implementação

- Não há autenticação biométrica implementada
  para revelar o CVV.
- Não há garantia documentada de criptografia adicional
  do banco SQLite pela aplicação.
- O armazenamento em memória pode ser utilizado
  como fallback do Keychain.
- Os avisos visuais não são notificações push.
- A persistência local não implica sincronização em nuvem.

> [!WARNING]
> Devem ser utilizados exclusivamente cartões e CVVs fictícios.
>
> Esta implementação demonstrativa não deve ser utilizada
> como solução para custódia de informações reais
> de cartões ou para operações financeiras de produção.

---

<a name="design"></a>

## 🎨 UI/UX e Identidade Visual

A identidade visual do Nubo foi desenvolvida
com foco em simplicidade, modernidade,
organização das informações e navegação fluida.

O design combina uma identidade própria de fintech
com componentes nativos do iOS.

### 🎨 Paleta de Cores

| Cor | Hexadecimal | Aplicação |
|---|---|---|
| ![Primary](https://img.shields.io/badge/Primary-6E34B8?color=6E34B8) | `#6E34B8` | Botões, Tab Bar e destaques |
| ![Text](https://img.shields.io/badge/Text-210B42?color=210B42) | `#210B42` | Texto principal |
| ![Fields](https://img.shields.io/badge/Fields-F0F0F5?color=F0F0F5) | `#F0F0F5` | Fundo dos campos |
| ![White](https://img.shields.io/badge/White-FFFFFF?color=FFFFFF) | `#FFFFFF` | Fundos e contraste |

### ✨ Direção de Design

- Interface minimalista.
- Identidade roxa personalizada.
- Cartões com artes e gradientes.
- Hierarquia das informações financeiras.
- Ícones de fácil identificação.
- Componentes arredondados.
- Navegação inferior personalizada.
- Animações e microinterações.
- Continuidade visual entre as interfaces.

### 🎬 Sistema de Movimento

| Animação ou interação | Aplicação |
|---|---|
| Animated Background | Tela de abertura |
| Horizontal Card Carousel | Home |
| Interactive Card Stack | Meus cartões |
| Interactive Card Stack | Status renda |
| Spring Animation | Seleção dos cartões |
| Rotação sutil | Durante o arraste |
| Indicadores de seleção | Seleção dos cartões |
| Feedback tátil | Troca de cartão |
| Zoom Transition | Abertura dos detalhes |
| Card Flip | Frente e verso do cartão |
| Animated Progress Bar | Utilização do limite |
| Animated Tab Selection | Navegação inferior |
| Animated Notices | Confirmação das operações |

### 💳 Interactive Card Stack

A pilha interativa de cartões utiliza:

- Cartão selecionado em primeiro plano.
- Cartões secundários com profundidade visual.
- Redução de escala.
- Reorganização da pilha.
- Seleção por toque.
- Seleção por arraste.
- Seleção pelos indicadores.
- Rotação sutil durante o gesto.
- Animação de mola.
- Resposta da mola de 0,48 segundo.
- Feedback tátil.

O componente é reutilizado nas telas
Meus cartões e Status renda.

### 🏠 Home Card Carousel

A Home utiliza um carrossel horizontal
para apresentação das informações financeiras.

A seleção altera o cartão apresentado
e as informações associadas a ele.

Entre os elementos apresentados estão:

- Categoria visual.
- Bandeira.
- Numeração parcial.
- Limite total.
- Percentual utilizado.
- Barra de utilização.
- Transações recentes.

### 👋 Saudação Dinâmica

A Home utiliza o fuso:

```text
America/Sao_Paulo
```

| Horário | Saudação |
|---|---|
| 05:00 às 11:59 | Bom dia |
| 12:00 às 17:59 | Boa tarde |
| Demais horários | Boa noite |

### 🔔 Avisos e Feedback Visual

O `CardRequestNoticeModifier` apresenta
avisos de confirmação para:

- Cadastro de cartão.
- Criação de cartão virtual.
- Solicitação de cartão físico.
- Bloqueio.
- Desbloqueio.
- Exclusão.
- Atualização de limite.

Os avisos podem ser fechados manualmente
e desaparecem automaticamente após
aproximadamente seis segundos.

### ♿ Acessibilidade

O código inclui:

- Labels de acessibilidade.
- Valores de acessibilidade.
- Identificação do item selecionado.
- Ações ajustáveis para troca de cartões.
- Agrupamento de informações relacionadas.
- Tratamento de Reduzir Movimento.
- Áreas de toque ampliadas em diversos controles.

Esses recursos não representam uma certificação
completa de acessibilidade.

Ainda é necessária uma avaliação abrangente de:

- VoiceOver.
- Contraste.
- Dynamic Type.
- Interação por tecnologias assistivas.

---

<a name="executar"></a>

## 🚀 Como Executar

### 📋 Pré-requisitos

Certifique-se de possuir:

- ✅ Computador com macOS.
- ✅ Git instalado.
- ✅ Xcode compatível com o projeto.
- ✅ SDK compatível com o deployment target.
- ✅ Simulador compatível ou dispositivo físico.
- ✅ Conexão com a internet.
- ✅ Configuração válida do Firebase.
- ✅ Configuração de assinatura para dispositivo físico.

O deployment target informado na configuração
atual do projeto é iOS 27.2.

### 📥 Passo 1 — Clonar o Repositório

Abra o Terminal e execute:

```bash
git clone https://github.com/taniacsrocha/nubo.git

cd nubo
```

### 🔄 Passo 2 — Selecionar a Branch

```bash
git fetch origin

git switch develop

git pull --ff-only origin develop
```

Para consultar as branches:

```bash
git branch -a
```

### 📂 Passo 3 — Abrir o Projeto

Na raiz do repositório:

```bash
open nubo/nubo.xcodeproj
```

Também é possível abrir o workspace:

```bash
open nubo/nubo.xcodeproj/project.xcworkspace
```

### 📦 Passo 4 — Resolver as Dependências

Aguarde o Xcode realizar a resolução das dependências
pelo Swift Package Manager.

Os produtos utilizados diretamente incluem:

- FirebaseAuth.
- FirebaseCore.
- GoogleSignIn.

Outros pacotes presentes no grafo de dependências
podem ser dependências transitivas desses SDKs.

### 🔥 Passo 5 — Configurar Firebase e Google

Os arquivos de configuração incluem:

```text
nubo/nubo/GoogleService-Info.plist

nubo/nubo/Info.plist
```

Verifique:

- Bundle Identifier correspondente ao aplicativo Firebase.
- Provedor de autenticação por e-mail e senha.
- Provedor de autenticação Google.
- Client ID válido.
- URL Scheme correspondente ao `REVERSED_CLIENT_ID`.
- Inclusão do arquivo de configuração no target.

O aplicativo encaminha URLs de retorno
ao Google Sign-In.

> [!IMPORTANT]
> Alterações no Bundle Identifier podem exigir
> o cadastro de um novo aplicativo no Firebase Console
> e a obtenção de um novo GoogleService-Info.plist.

### 📱 Passo 6 — Selecionar o Simulador

Na barra superior do Xcode:

1. Selecione o scheme `nubo`.
2. Escolha um simulador compatível.
3. Aguarde sua inicialização.

Também é possível executar em um dispositivo físico
com a assinatura devidamente configurada.

### ▶️ Passo 7 — Compilar e Executar

Para compilar:

```text
Command + B
```

Para executar:

```text
Command + R
```

### ⌨️ Atalhos Úteis do Xcode

| Atalho | Funcionalidade |
|---|---|
| `Cmd + R` | Executar aplicativo |
| `Cmd + B` | Compilar projeto |
| `Cmd + .` | Interromper execução |
| `Cmd + Shift + K` | Limpar compilação |
| `Cmd + 0` | Mostrar ou ocultar navegador |
| `Cmd + Shift + Y` | Área de depuração |

### ✅ Verificação da Instalação

| Componente | Resultado esperado |
|---|---|
| Inicialização | Apresentação do onboarding |
| Autenticação | Login ou cadastro |
| Home | Perfil, limite e cartões |
| Carteira | Separação física e virtual |
| SwiftData | Persistência quando não há fallback |
| CardGenr | Geração de cartões fictícios |
| Hunter.io | Logotipos ou fallback |
| Pagamentos | Seleção de meses e filtros |

### 🔧 Diagnóstico

| Problema | O que verificar |
|---|---|
| Firebase não configurado | Arquivo de configuração e target |
| Google não abre | Client ID, URL Scheme e Firebase |
| Erro na geração de cartão | Conexão e resposta CardGenr |
| CVV fictício desaparece | Mensagens de fallback do Keychain |
| Dados não persistem | Fallback para banco em memória |
| Projeto não compila | Xcode, SDK e deployment target |
| Alteração de senha indisponível | Recurso ainda não integrado |

---

<a name="verificacao"></a>

## 🧪 Verificação da Persistência

O repositório contém arquivos destinados
à verificação da camada de dados.

```text
docs/verificacao/rodar.sh

docs/verificacao/main.swift
```

### Escopo das Verificações

O script foi concebido para compilar a camada de dados
em uma pasta temporária e verificar:

- Conversões monetárias.
- Perfis.
- Sessões.
- Repositórios.
- Preferências.
- Bloqueio.
- Transações.
- Transferências locais.
- Solicitações de cartões.
- Persistência após reabertura.
- Armazenamento de segredos demonstrativos.
- Ausência de numeração completa nos arquivos analisados.

### ⚠️ Limitação Atual do Script

O script ainda referencia o caminho antigo:

```text
walletapp/walletapp
```

A estrutura atual utiliza:

```text
nubo/nubo
```

A lista de arquivos compilados e as expectativas
de `main.swift` também precisam ser revisadas
para acompanhar a evolução dos modelos
e das dependências.

> [!IMPORTANT]
> A presença do script no repositório não significa
> que as verificações estejam passando na versão atual.
>
> O script precisa ser atualizado e validado antes
> de apresentar resultados como aprovados.

Após a atualização e validação, a execução prevista é:

```bash
bash docs/verificacao/rodar.sh
```

Caso necessário, conceda permissão de execução:

```bash
chmod +x docs/verificacao/rodar.sh

./docs/verificacao/rodar.sh
```

O script não foi executado nesta revisão documental.

### 🔬 Checklist de Verificações Manuais

- [ ] Entrar com dois usuários diferentes.
- [ ] Conferir a separação dos dados.
- [ ] Cadastrar cartão e reabrir o aplicativo.
- [ ] Criar cartão virtual pela aba Virtual.
- [ ] Solicitar cartão físico pela aba Físico.
- [ ] Alterar preferências e verificar a persistência.
- [ ] Ajustar o limite do cartão.
- [ ] Cancelar alteração de limite.
- [ ] Tentar salvar limite inferior ao utilizado.
- [ ] Excluir cartão e verificar a seleção.
- [ ] Trocar cartões por gesto e indicadores.
- [ ] Testar Reduzir Movimento.
- [ ] Testar VoiceOver.
- [ ] Conferir filtros de pagamentos.
- [ ] Conferir os meses demonstrativos.
- [ ] Voltar das telas internas e verificar a Tab Bar.
- [ ] Alterar a foto do usuário.
- [ ] Autenticar novamente e conferir a foto persistida.

A tela `DatabaseDebugView` oferece ferramentas adicionais
em builds DEBUG, mas não integra o fluxo principal
de navegação.

---

<a name="estrutura"></a>

## 📁 Estrutura do Projeto

A estrutura abaixo representa a organização identificada
no levantamento técnico do projeto.

```text
nubo/
│
├── 📄 README.md
│
├── 📂 docs/
│   ├── APRESENTACAO.md
│   ├── BANCO_DE_DADOS.md
│   ├── GUIA_DA_EQUIPE_BANCO.md
│   ├── IMPLEMENTACAO_TECNICA.md
│   ├── PLANEJAMENTO_DESENVOLVIMENTO.md
│   │
│   └── 📂 verificacao/
│       ├── main.swift
│       └── rodar.sh
│
└── 📂 nubo/
    │
    ├── 📂 nubo.xcodeproj/
    │
    └── 📂 nubo/
        │
        ├── MyApp.swift
        ├── ContentView.swift
        ├── Info.plist
        ├── GoogleService-Info.plist
        │
        ├── 📂 Assets/
        │
        ├── 📂 Assets.xcassets/
        │
        ├── 📂 Models/
        │   ├── GeneratedTestCard.swift
        │   ├── LoginCredentials.swift
        │   ├── WalletCard.swift
        │   └── WalletCardAppearance.swift
        │
        ├── 📂 Theme/
        │   └── AppColors.swift
        │
        ├── 📂 ViewModels/
        │   ├── LoginViewModel.swift
        │   ├── WalletViewModel.swift
        │   ├── CardLimitViewModel.swift
        │   ├── CardGeneratorViewModel.swift
        │   └── UserProfileViewModel.swift
        │
        ├── 📂 Views/
        │   ├── OnboardingView.swift
        │   ├── LoginView.swift
        │   ├── RegisterView.swift
        │   ├── HomeView.swift
        │   ├── CardSettingsView.swift
        │   ├── CardDetailsView.swift
        │   ├── CardLimitView.swift
        │   ├── YourCardView.swift
        │   ├── PurchasesView.swift
        │   ├── PaymentsView.swift
        │   ├── AccountSettingsView.swift
        │   │
        │   └── 📂 Components/
        │
        └── 📂 Persistence/
            ├── AppDatabase.swift
            │
            ├── 📂 Domain/
            ├── 📂 Entities/
            ├── 📂 Repositories/
            ├── 📂 Security/
            ├── 📂 Seed/
            └── 📂 Debug/
```

### Responsabilidades dos Diretórios

| Diretório | Responsabilidade |
|---|---|
| `Models` | Modelos utilizados pela aplicação |
| `ViewModels` | Estados e ações das interfaces |
| `Views` | Telas da aplicação |
| `Views/Components` | Componentes visuais reutilizáveis |
| `Theme` | Identidade visual e cores |
| `Assets` | Recursos visuais |
| `Assets.xcassets` | Catálogo de assets |
| `Persistence` | Camada de dados |
| `Persistence/Domain` | Modelos e regras de domínio |
| `Persistence/Entities` | Entidades persistidas |
| `Persistence/Repositories` | Repositórios |
| `Persistence/Security` | Armazenamento de segredos demonstrativos |
| `Persistence/Seed` | Geração de dados fictícios |
| `Persistence/Debug` | Ferramentas de diagnóstico |
| `docs` | Documentação complementar |

A estrutura não expande todos os arquivos internos
de recursos, componentes e persistência.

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
| Lucas Maximo Queiroz de Andrade | Animações, code review e segurança |
| Tania Cristina dos Santos Rocha | Autenticação, integrações e interfaces |

### 🗄️ Antonio Luiz Magalhães Junior

**Responsabilidades:**

- Modelagem do banco de dados.
- Implementação da persistência com SwiftData.

### 🎨 Italo Cristovão Regis da Rocha

**Responsabilidades:**

- Design UX do aplicativo.
- Desenvolvimento de animações.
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

<a name="documentacao"></a>

## 📚 Documentação Adicional

O projeto possui documentos complementares para apoio
ao desenvolvimento, implementação e manutenção.

| Documento | Descrição |
|---|---|
| [🗄️ Banco de Dados](docs/BANCO_DE_DADOS.md) | Modelagem e persistência |
| [👥 Guia da Equipe de Banco](docs/GUIA_DA_EQUIPE_BANCO.md) | Orientações sobre a camada de dados |
| [⚙️ Implementação Técnica](docs/IMPLEMENTACAO_TECNICA.md) | Detalhes técnicos da implementação |
| [📋 Planejamento do Desenvolvimento](docs/PLANEJAMENTO_DESENVOLVIMENTO.md) | Organização e planejamento |
| [🎤 Apresentação](docs/APRESENTACAO.md) | Material de apoio |
| [🧪 Script de Verificação](docs/verificacao/rodar.sh) | Verificador que necessita atualização |
| [🔬 Cenários de Verificação](docs/verificacao/main.swift) | Cenários da camada de dados |

> [!NOTE]
> Os documentos auxiliares podem conter referências
> históricas ao projeto walletapp e devem ser confrontados
> com o código e a estrutura atuais.

### 🔗 Referências Técnicas

#### Desenvolvimento iOS

- [Swift](https://www.swift.org/)
- [SwiftUI](https://developer.apple.com/swiftui/)
- [Apple Developer](https://developer.apple.com/)
- [Observation](https://developer.apple.com/documentation/observation)
- [PhotosUI](https://developer.apple.com/documentation/photosui)
- [Human Interface Guidelines](https://developer.apple.com/design/human-interface-guidelines/)

#### Persistência e Segurança

- [SwiftData](https://developer.apple.com/documentation/swiftdata)
- [SQLite](https://www.sqlite.org/)
- [Keychain Services](https://developer.apple.com/documentation/security/keychain-services)

#### Autenticação

- [Firebase Authentication](https://firebase.google.com/docs/auth)
- [Google Sign-In for iOS](https://developers.google.com/identity/sign-in/ios)

#### Integrações

- [CardGenr](https://cardgenr.com/)
- [Hunter.io](https://hunter.io/)

#### Documentação

- [Mermaid](https://mermaid.js.org/)

---

<a name="aprendizados"></a>

## 🎓 Aprendizados e Competências

O desenvolvimento do Nubo envolve a aplicação de conhecimentos
relacionados ao desenvolvimento mobile, experiência do usuário
e engenharia de software.

### 📱 Desenvolvimento Mobile

- Desenvolvimento nativo para iOS.
- Linguagem Swift.
- Interfaces declarativas com SwiftUI.
- Navegação entre telas.
- Gerenciamento de estados.
- Observation.
- Swift Concurrency.
- Operações assíncronas.

### 🏗️ Arquitetura de Software

- Arquitetura MVVM.
- Protocolos de repositório.
- Separação de responsabilidades.
- Injeção de dependências.
- Componentes reutilizáveis.
- Modelagem de domínio.

### 💾 Banco de Dados

- SwiftData.
- SQLite.
- Persistência local.
- Modelagem de entidades.
- Organização lógica por usuário.
- Representação monetária em centavos.

### 🔐 Autenticação e Integrações

- Firebase Authentication.
- Google Sign-In.
- APIs HTTP.
- Comunicação com serviços externos.
- Carregamento de imagens.
- Tratamento de fallback.
- Processamento e persistência de imagens.
- Armazenamento de segredos demonstrativos.

### 🎨 Design e Experiência do Usuário

- Design UI/UX.
- Identidade visual.
- Hierarquia das informações.
- Componentização de interfaces.
- Animações.
- Microinterações.
- Gestos.
- Feedback tátil.
- Recursos de acessibilidade.

### 🤝 Desenvolvimento Colaborativo

- Git e GitHub.
- Versionamento.
- Integração de branches.
- Revisão de código.
- Documentação técnica.
- Comunicação entre integrantes.
- Organização das responsabilidades.

O projeto também permite compreender a distinção
entre protótipos demonstrativos, simulações
e funcionalidades destinadas à produção.

---

<div align="center">

## 💜 Nubo — Smart Wallet

**Seus cartões, gastos e limites. Tudo em um só lugar.**

![Swift](https://img.shields.io/badge/Made%20with-Swift-F05138?style=flat-square&logo=swift&logoColor=white)
![SwiftUI](https://img.shields.io/badge/Designed%20with-SwiftUI-6E34B8?style=flat-square&logo=swift&logoColor=white)
![Apple](https://img.shields.io/badge/Developed%20for-iOS-000000?style=flat-square&logo=apple&logoColor=white)

Desenvolvido colaborativamente com foco em tecnologia,
design e experiência do usuário.

[Repositório Nubo](https://github.com/taniacsrocha/nubo)

</div>
