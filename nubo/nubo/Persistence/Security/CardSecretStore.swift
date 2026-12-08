//
//  CardSecretStore.swift
//  walletapp
//
//  O CVV nunca vai para o SwiftData: fica no Keychain do iOS, separado do banco.
//

import Foundation
import Security

nonisolated protocol CardSecretStore: Sendable {
    func saveCVV(_ cvv: String, forCardID cardID: String) throws
    func cvv(forCardID cardID: String) throws -> String?
    func deleteCVV(forCardID cardID: String) throws
}

nonisolated struct CardSecretStoreError: Error, Equatable {
    let status: Int32
}

nonisolated final class KeychainCardSecretStore: CardSecretStore, @unchecked Sendable {
    private let service: String

    init(service: String = "app.nubo.walletapp.card-cvv") {
        self.service = service
    }

    private func baseQuery(_ cardID: String) -> [String: Any] {
        [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: cardID
        ]
    }

    func saveCVV(_ cvv: String, forCardID cardID: String) throws {
        let data = Data(cvv.utf8)
        let status = SecItemUpdate(baseQuery(cardID) as CFDictionary, [kSecValueData as String: data] as CFDictionary)

        if status == errSecItemNotFound {
            var item = baseQuery(cardID)
            item[kSecValueData as String] = data
            item[kSecAttrAccessible as String] = kSecAttrAccessibleWhenUnlockedThisDeviceOnly
            let addStatus = SecItemAdd(item as CFDictionary, nil)
            guard addStatus == errSecSuccess else { throw CardSecretStoreError(status: addStatus) }
        } else if status != errSecSuccess {
            throw CardSecretStoreError(status: status)
        }
    }

    func cvv(forCardID cardID: String) throws -> String? {
        var query = baseQuery(cardID)
        query[kSecReturnData as String] = true
        query[kSecMatchLimit as String] = kSecMatchLimitOne

        var result: CFTypeRef?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        if status == errSecItemNotFound { return nil }
        guard status == errSecSuccess, let data = result as? Data else {
            throw CardSecretStoreError(status: status)
        }
        return String(data: data, encoding: .utf8)
    }

    func deleteCVV(forCardID cardID: String) throws {
        let status = SecItemDelete(baseQuery(cardID) as CFDictionary)
        guard status == errSecSuccess || status == errSecItemNotFound else {
            throw CardSecretStoreError(status: status)
        }
    }
}

// Para testes e previews: some quando o app fecha
nonisolated final class InMemoryCardSecretStore: CardSecretStore, @unchecked Sendable {
    private let lock = NSLock()
    private var values: [String: String] = [:]

    func saveCVV(_ cvv: String, forCardID cardID: String) throws {
        lock.lock(); defer { lock.unlock() }
        values[cardID] = cvv
    }

    func cvv(forCardID cardID: String) throws -> String? {
        lock.lock(); defer { lock.unlock() }
        return values[cardID]
    }

    func deleteCVV(forCardID cardID: String) throws {
        lock.lock(); defer { lock.unlock() }
        values[cardID] = nil
    }
}
