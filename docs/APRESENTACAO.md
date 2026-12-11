# Apresentação do Nubo — roteiro de 10 minutos

Material para apresentação do projeto. Os tópicos em **Conteúdo do slide** podem ser copiados para os slides; **Fala sugerida** é um apoio para a apresentação, não precisa ser lida palavra por palavra.

## Distribuição do tempo

| Tempo | Slide | Assunto |
|---|---|---|
| 0:00–1:00 | 1 | Problema e proposta |
| 1:00–2:00 | 2 | Equipe e tecnologias |
| 2:00–6:00 | 3–5 | Demonstração do fluxo principal |
| 6:00–8:00 | 6 | Arquitetura, API e persistência |
| 8:00–9:00 | 7 | Diferenciais e decisões de escopo |
| 9:00–10:00 | 8 | GitHub, aprendizados e encerramento |

## Slide 1 — Nubo: uma carteira mais organizada

**Conteúdo do slide**

- Cartões e informações financeiras espalhados por diferentes lugares
- Dificuldade para acompanhar limites, gastos e configurações
- Nubo: uma interface para consultar e organizar cartões

**Fala sugerida — 1 minuto**

“Olá, vamos apresentar o Nubo Smart Wallet, um aplicativo iOS pensado para facilitar a organização de cartões. Quem usa mais de um cartão pode precisar abrir diferentes aplicativos para conferir informações, acompanhar gastos ou ajustar configurações. Essa fragmentação torna o acompanhamento do dia a dia menos prático. Nossa proposta foi reunir em uma interface os cartões, os limites, as transações e algumas preferências de uso. O Nubo é um protótipo funcional para demonstrar esse fluxo de carteira digital; ele não substitui um banco nem realiza pagamentos reais. A seguir, vamos mostrar como a equipe dividiu o trabalho e percorrer as principais telas.”

## Slide 2 — Equipe e tecnologias

**Conteúdo do slide**

- **Antonio:** modelagem e persistência com SwiftData
- **Italo:** UX, autenticação e telas de entrada
- **Luara:** apresentação e fluxo de cadastro de cartão
- **Lucas:** animações, revisão de código e documentação
- **Tania:** Firebase, APIs, Home, cartões e transações
- Swift · SwiftUI · SwiftData/SQLite · Firebase Authentication · Keychain

**Fala sugerida — 1 minuto**

“O projeto foi desenvolvido por cinco integrantes. Antonio ficou responsável pela modelagem e implementação do banco local. Italo trabalhou em UX, animações e telas de entrada e perfil. Luara contribuiu com os materiais de apresentação e o fluxo de cadastro de cartão. Lucas atuou em animações, revisão de código, proteção do CVV e documentação. Tania integrou o Firebase e as APIs e desenvolveu a Home, os cartões e as transações. Na implementação usamos Swift e SwiftUI para o app, SwiftData — que armazena os dados em SQLite — para persistência local, Firebase Authentication para autenticação e Keychain do iOS para o CVV. Agora vamos acompanhar o caminho de uma pessoa usuária dentro do aplicativo.”

## Slide 3 — Demonstração: entrada e carteira

**Conteúdo do slide**

- Onboarding e acesso à conta
- Home com cartão selecionado e limite
- Resumo e transações recentes
- Acesso à lista de cartões

**Demonstração / fala — aproximadamente 1 minuto e 15 segundos**

**Ação:** abra o app já preparado para a demonstração, passe pela tela inicial e entre com uma conta de teste. Na Home, destaque o cartão e as transações.

“Começamos pela entrada do aplicativo. O fluxo de autenticação oferece e-mail e senha e também login com Google, quando configurado para o ambiente. Depois do acesso, chegamos à carteira. A Home destaca o cartão selecionado e seu limite, além de apresentar as transações associadas e um atalho para consultar a lista completa. A tela trabalha com dados da carteira selecionada, então a experiência principal é navegar entre cartões e entender rapidamente as informações disponíveis. Os dados usados nesta demonstração são de teste: o projeto não está conectado a uma instituição financeira e não processa compras.”

## Slide 4 — Demonstração: gastos e limite

**Conteúdo do slide**

- Histórico de transações por cartão
- Visão de gastos ao longo dos meses
- Edição de limite com validação
- Valores simulados identificados na interface

**Demonstração / fala — aproximadamente 1 minuto e 20 segundos**

**Ação:** abra “Ver tudo” para mostrar as transações; depois, entre em “Status renda” e destaque o gráfico, o limite atual e o controle de edição.

“Na lista de transações, podemos consultar os lançamentos do cartão, com estabelecimento, categoria, data e valor. Na área de status de renda, o gráfico organiza as compras por período e permite selecionar o mês. Quando não há compras registradas para um mês, a tela apresenta valores de simulação e os identifica como fictícios — eles não são inseridos no histórico nem contabilizados como limite utilizado. Também é possível propor um novo limite. O app impede salvar um valor inferior ao que já foi utilizado e apresenta o resultado do salvamento na própria interface. Assim, a demonstração mostra tanto a visualização dos dados quanto uma regra de validação do domínio.”

## Slide 5 — Demonstração: cartões e preferências

**Conteúdo do slide**

- Separação entre cartões físicos e virtuais
- Detalhes e exclusão com confirmação
- Preferências por cartão: online, aproximação e saque
- Cadastro e solicitação demonstrativos

**Demonstração / fala — aproximadamente 1 minuto e 25 segundos**

**Ação:** abra “Meus cartões”, alterne entre físico e virtual, mostre preferências e detalhes. Se houver tempo, abra o formulário de cadastro sem inserir dados reais.

“Na área de cartões, a pessoa pode alternar entre cartões físicos e virtuais, selecionar um cartão e consultar os detalhes. As preferências de pagamentos online, aproximação, saques e bloqueio são guardadas por cartão. A exclusão pede confirmação antes de remover o cartão. Também existe um formulário para adicionar cartão e uma solicitação de cartão físico demonstrativa. Essa solicitação usa dados de teste gerados pela CardGenr e registra o pedido localmente; não emite um cartão bancário real. Para esta apresentação, vamos evitar inserir dados reais e não vamos expor números ou códigos de segurança.”

## Slide 6 — Como o app funciona por dentro

**Conteúdo do slide**

```text
SwiftUI View → ViewModel → Repositório → SwiftData / SQLite
                                      ↘ Keychain (CVV)
Autenticação: Firebase Authentication
Dados de cartão de demonstração: CardGenr API
```

- Contratos de repositório separam interface e armazenamento
- Dados locais associados ao usuário
- Número completo não é persistido; ficam apenas os 4 últimos dígitos
- CVV separado do banco, no Keychain (ou em memória se indisponível)

**Fala sugerida — 2 minutos**

“A arquitetura separa as telas, a lógica de apresentação e o acesso aos dados. As Views em SwiftUI exibem o estado; os ViewModels coordenam ações como carregar cartões, salvar preferências e atualizar o limite; e os repositórios isolam a forma de armazenamento. No aplicativo, a persistência local é feita com SwiftData, que usa SQLite. Isso permite manter os dados no aparelho entre execuções sem fazer as telas dependerem diretamente das entidades do banco. Os registros são separados por identificador de usuário.

O Firebase Authentication é usado para autenticar a conta. A integração de login com Google depende da configuração Firebase e OAuth do ambiente. A CardGenr fornece cartões fictícios para desenvolvimento e demonstração; os cartões gerados não podem ser usados em transações. O gráfico pode exibir uma simulação claramente identificada quando não há dados para o mês.

Também tomamos uma decisão importante de proteção: o banco local guarda apenas os quatro últimos dígitos do cartão, não o número completo. O CVV fica separado no Keychain do iOS. Se o Keychain não estiver disponível no ambiente, o app mantém o segredo somente em memória naquela execução. Isso reduz a exposição de dados sensíveis no armazenamento persistente. Como o armazenamento é local, os dados não são sincronizados entre aparelhos.”

## Slide 7 — Diferenciais e decisões de escopo

**Conteúdo do slide**

- Carteira e controles por cartão em uma experiência única
- Camadas testáveis e repositórios substituíveis
- Proteção de dados sensíveis e validações financeiras
- Protótipo: sem integração bancária ou pagamentos reais

**Fala sugerida — 1 minuto**

“O principal diferencial do projeto é combinar a consulta da carteira com controles específicos de cada cartão, mantendo uma navegação simples. Do ponto de vista técnico, o uso de ViewModels e repositórios ajuda a separar interface e persistência, e permite testar regras sem depender de uma tela ou de um serviço bancário. Também priorizamos não persistir o número completo nem o CVV junto com os demais dados. Delimitamos o escopo como protótipo: não integramos emissão bancária real, autorização de pagamentos ou sincronização em nuvem. Por isso, cartões gerados e alguns dados da demonstração são explicitamente fictícios. Essa distinção evita apresentar a interface como um serviço financeiro já operacional.”

## Slide 8 — Repositório, aprendizados e encerramento

**Conteúdo do slide**

- Código e instruções: GitHub / README
- Verificação da persistência: `./docs/verificacao/rodar.sh`
- Aprendizados: SwiftUI, integração, persistência, segurança e colaboração
- Próximos passos: testes no dispositivo e integração com serviços reais
- **Nubo Smart Wallet — obrigado!**

**Fala sugerida — 1 minuto**

“O código, os pré-requisitos e as instruções para executar o projeto estão no GitHub e no README. Também incluímos um script de verificação da camada de persistência, que compila e executa checagens do banco fora do Xcode. Durante o desenvolvimento, aprendemos a integrar telas SwiftUI com ViewModels e repositórios, a persistir informações localmente e a coordenar o trabalho de uma equipe em funcionalidades conectadas. Como próximos passos, seriam necessários testes adicionais em dispositivos, revisão do fluxo completo de autenticação e integração com serviços reais antes de qualquer uso financeiro. O Nubo demonstra como reunir cartões e informações de gastos em uma experiência clara, com limites de escopo e proteção de dados explicitados. Obrigado pela atenção — podemos responder às perguntas.”

## Preparação rápida da demonstração

- Abra o app no simulador antes de começar e confirme que a tela inicial está pronta.
- Use somente conta e dados de teste; nunca mostre número completo ou CVV reais.
- Confirme a conectividade se for demonstrar login Google ou geração de cartão pela API.
- Se a API falhar, apresente a carteira já carregada; explique que os cartões são fictícios.
- Controle o tempo: se atrasar, priorize Home, transações, status do limite e preferências do cartão.
