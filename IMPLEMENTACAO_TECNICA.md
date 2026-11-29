# Implementação técnica

## Autenticação com Google

1. `MyApp.swift` carrega `GoogleService-Info.plist` e configura o Firebase com `FirebaseApp.configure()`.
2. O botão Google chama `LoginViewModel.loginWith(provider:)`.
3. O app inicia o fluxo com `GoogleSignIn`, recebe o ID token e o access token e cria uma credencial com `GoogleAuthProvider`.
4. `FirebaseAuth` valida a credencial com `Auth.auth().signIn(with:)`.
5. O retorno do OAuth é encaminhado pelo modificador `.onOpenURL` em `MyApp.swift`. Em caso de sucesso, a tela navega para `HomeView`.

Para configurar o login, o projeto precisa de um `GoogleService-Info.plist` correspondente ao Bundle ID do app, do provedor Google habilitado no Firebase e do `REVERSED_CLIENT_ID` registrado em `Info.plist`. Login com usuário e senha, Facebook e cadastro ainda não estão configurados.

## Carteira e cartões

Após o login, o app abre `HomeView`, com acesso ao resumo, à tela de configurações dos cartões e aos detalhes de cada cartão. `WalletCard` é o modelo usado pela interface; seus campos de bandeira, número, validade, CVV e titular acompanham o formato dos dados da CardGenr.

As telas consomem `WalletCardRepository`, não dados fixos dentro das views. `MockWalletCardRepository` fornece cartões fictícios e mantém preferências e exclusões durante a sessão. Para conectar um banco de dados ou serviço remoto, basta implementar o protocolo e injetar essa implementação em `HomeView`; `WalletViewModel` já centraliza carregamento, atualização das preferências e exclusão, exibindo erros para a interface.

## API de cartões CardGenr

A `WelcomeView` existente busca cartões de teste automaticamente ao abrir e permite gerar novos pelo botão. O `CardGeneratorViewModel` faz uma requisição GET por bandeira, sem chave de API:

```text
https://cardgenr.com/api/v1/generate?type=visa&count=2&country=US
```

As bandeiras padrão são `mastercard`, `visa` e `amex`. A resposta JSON é decodificada em `CardGeneratorResponse` e `GeneratedTestCard`; a interface lista número, bandeira, validade, CVV, titular e endereço, conforme os dados retornados. Falhas são apresentadas separadamente por bandeira.

Os cartões exibidos pela carteira e os gerados pela API são dados fictícios para desenvolvimento e testes; não devem ser usados em transações reais.
