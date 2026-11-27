# Planejamento de desenvolvimento

## Divisão das telas para 5 programadores

As referências visuais estão na raiz do repositório. A divisão abaixo agrupa telas com fluxos próximos e deixa explícitas as dependências entre as equipes.

| Programador | Grupo de telas | Arquivos de referência |
|---|---|---|
| 1 | Autenticação e criação de conta | [login.png](./login.png), [cadastro.png](./cadastro.png) |
| 2 | Painel da carteira | [home.png](./home.png) |
| 3 | Cartões existentes, detalhes e controles | [config_card.png](./config_card.png), [dados_card.png](./dados_card.png) |
| 4 | Entrada para adicionar cartão e solicitação de cartão físico | [add_card.png](./add_card.png), [my_cards.png](./my_cards.png) |
| 5 | Configurações, perfil e notificações | [configs.png](./configs.png), [perfil.png](./perfil.png), [notificacao.png](./notificacao.png) |

### Programador 1 — Login e cadastro

- Implementar as telas de login e cadastro em SwiftUI: login com nome e senha; cadastro com nome, e-mail e senha. Incluir alternância de visibilidade da senha, validação e estados de carregamento/erro.
- Integrar login e criação de conta por e-mail/senha ao Firebase Authentication. Conectar também Google e Apple; o projeto atualmente só tem o fluxo Google parcialmente implementado, portanto Apple e autenticação por e-mail precisam ser concluídos.
- Validar campos e apresentar erros de autenticação sem apagar os dados já digitados. Só encaminhar para a área autenticada após confirmação do provedor.
- O cadastro mostrado não inclui confirmação de senha; não adicionar novos campos sem alinhar o escopo.

**Entrega/contrato:** disponibilizar o estado de sessão autenticada e o perfil mínimo do usuário para a navegação inicial. Nenhuma outra equipe deve implementar um fluxo próprio de login.

### Programador 2 — Home / painel da carteira

- Implementar o resumo do saldo, saudação e perfil, variação percentual, atalhos para transferências, pagamentos, compras e novo cartão, lista resumida de transações, ação “Ver tudo” e barra inferior de navegação.
- Obter saldo, usuário e transações de repositórios/serviços injetáveis; não deixar os valores de exemplo da imagem fixos na interface. Cobrir carregamento, erro e carteira sem transações.
- Cada atalho deve navegar para um fluxo existente ou para um destino acordado; as telas de transferência, pagamento e compra não estão entre as imagens entregues.
- Confirmar moeda e localização com produto: a referência mistura o símbolo ₦ no saldo e valores em `$` na lista, além de textos em inglês e português. Não inferir conversão nem moeda padrão.

**Dependências:** usa a sessão/perfil do Programador 1. Para a lista de atividade, acordar com o Programador 5 o formato compartilhado de transação/notificação. O atalho “Novo Cartão” deve abrir o fluxo do Programador 4.

### Programador 3 — Cartões existentes, detalhes e controles

- Em [config_card.png](./config_card.png), implementar a lista/seleção de cartões físicos e virtuais, quantidade, cartão selecionado, navegação para detalhes e seção de configurações.
- Implementar os controles de pagamentos online, pagamentos por aproximação e saques em ATM; manter o estado por cartão e persistir alterações pelo serviço de cartões.
- Implementar “Change Pin” e “Block Card” com validação, confirmação e retorno explícito de sucesso/erro. Não alterar o estado local como se a operação tivesse sido concluída antes da confirmação do serviço.
- Em [dados_card.png](./dados_card.png), mostrar titular, banco, conta mascarada, status e validade; implementar a ação de excluir cartão com confirmação e atualização da lista.
- Tratar cartões vazios, indisponibilidade do serviço e cartão bloqueado/excluído. Exibir apenas dados mascarados; não registrar PAN, PIN ou CVV em logs nem persistir CVV.

**Dependências:** fornecer ao Programador 4 a interface do repositório/modelo de cartão antes de integrar a inclusão de novos cartões. A imagem não define telas de confirmação de PIN/bloqueio/exclusão; usar diálogos do sistema ou alinhar telas adicionais antes de criá-las.

### Programador 4 — Adicionar cartão e solicitar cartão físico

- Em [add_card.png](./add_card.png), construir a apresentação do cartão e a mensagem para adicionar cartão à carteira, mantendo o botão de retorno e a identidade visual.
- Integrar a entrada do fluxo pelo botão “+” da lista de cartões. A imagem de referência não mostra formulário nem CTA explícito nessa tela: confirmar com produto se tocar no cartão inicia o cadastro ou se falta uma ação visual antes de implementar o avanço.
- Em [my_cards.png](./my_cards.png), implementar a tela de solicitação de cartão físico e o botão “Solicitar cartão físico”, com estado de processamento, resultado e prevenção de solicitações duplicadas.
- Consumir o repositório/modelo definido pelo Programador 3 para criar ou atualizar o cartão. A emissão real depende de um backend/provedor de cartões; não usar dados da API CardGenr, que são fictícios para teste.
- A referência não especifica endereço de entrega, tarifa, prazo ou confirmação da solicitação. Não inventar regras nem telas para esses itens; registrar como dependências de produto/backend.

### Programador 5 — Configurações, perfil e notificações

- Em [configs.png](./configs.png), implementar as opções de perfil, notificações, carteira, configurações de login, central de atendimento e logout. Direcionar cada opção para uma tela/ação disponível; outras telas desses destinos não foram fornecidas.
- Em [perfil.png](./perfil.png), implementar avatar editável, nome, conta conectada, privacidade e segurança, configurações de login, central de atendimento e exclusão de conta.
- Exigir confirmação antes de logout e exclusão. Para excluir conta Firebase, reautenticar quando exigido pelo provedor e apresentar erros; não simular sucesso se a remoção remota falhar.
- Em [notificacao.png](./notificacao.png), implementar listas “New” e “Recent” com data/hora, descrição, valor, indicação de entrada/saída e estado não lido. Ordenar por data e obter o conteúdo do repositório de atividade/notificações, não de textos fixos.
- Preservar acessibilidade dos botões/ícones e estados vazios, carregando e erro. Confirmar localização e moeda junto com o Programador 2.

