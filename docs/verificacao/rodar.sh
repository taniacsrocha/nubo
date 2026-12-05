#!/usr/bin/env bash
# Verifica o banco do Nubo fora do Xcode: compila a camada de persistência junto com os modelos
# existentes e roda ~100 checagens (SwiftData em memória e em disco, Keychain real e prova de que
# número completo e CVV não chegam ao arquivo do banco). Uso: ./docs/verificacao/rodar.sh
# Nada é gravado no repositório; tudo acontece em uma pasta temporária.

set -euo pipefail

AQUI="$(cd "$(dirname "$0")" && pwd)"
APP="$(cd "$AQUI/../.." && pwd)/walletapp/walletapp"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

export DEVELOPER_DIR="${DEVELOPER_DIR:-/Applications/Xcode.app/Contents/Developer}"

cp "$APP/Models/WalletCard.swift" "$APP/Models/GeneratedTestCard.swift" "$APP/ViewModels/WalletViewModel.swift" "$TMP/"
find "$APP/Persistence" -name '*.swift' -exec cp {} "$TMP/" \;
cp "$AQUI/main.swift" "$TMP/main.swift"

cd "$TMP"
echo "Compilando..."
xcrun swiftc -swift-version 5 -default-isolation MainActor -o verificar *.swift

export NUBO_STORE="$TMP/disco.store"
./verificar

echo
echo "Colunas das tabelas gravadas em disco (não pode existir CVV nem número completo):"
for tabela in $(sqlite3 "$NUBO_STORE" ".tables" | tr -s ' ' '\n' | grep -E '^Z[A-Z]+ENTITY$'); do
  colunas="$(sqlite3 "$NUBO_STORE" "PRAGMA table_info($tabela);" | cut -d'|' -f2 | tr '\n' ' ')"
  echo "  $tabela: $colunas"
done
