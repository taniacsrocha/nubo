//
//  WalletDatabaseError.swift
//  walletapp
//

import Foundation

nonisolated enum WalletDatabaseError: LocalizedError, Equatable {
    case notFound(String)
    case invalidAmount
    case insufficientFunds
    case duplicateOpenCardRequest
    case invalidInput(String)
    case storageFailure(String)
    case secretStoreFailure(Int32)

    var errorDescription: String? {
        switch self {
        case .notFound(let item):
            return "Não encontramos \(item)."
        case .invalidAmount:
            return "Informe um valor maior que zero."
        case .insufficientFunds:
            return "Saldo insuficiente para esta operação."
        case .duplicateOpenCardRequest:
            return "Você já tem uma solicitação de cartão físico em andamento."
        case .invalidInput(let message):
            return message
        case .storageFailure(let message):
            return "Não foi possível salvar os dados: \(message)"
        case .secretStoreFailure(let code):
            return "Não foi possível acessar o cofre de segurança do aparelho (código \(code))."
        }
    }
}
