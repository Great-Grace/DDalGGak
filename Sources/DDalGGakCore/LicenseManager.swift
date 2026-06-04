import CryptoKit
import Foundation

// MARK: - License Tier

public enum LicenseTier: String, Codable, Sendable, Equatable {
    case free
    case pro
}

// MARK: - License Manager

public final class LicenseManager: ObservableObject {
    @Published public private(set) var tier: LicenseTier = .free
    @Published public private(set) var isActivated: Bool = false

    private static let salt = "ddalggak_license_salt_2026"
    private static let keychainService = "dev.local.ddalggak.license"
    private static let keychainAccount = "license_key"

    public init() {
        loadSavedLicense()
    }

    // MARK: - Public API

    /// Activate license key. Validates format and stores securely.
    @discardableResult
    public func activate(key: String) -> Bool {
        let trimmed = key.trimmingCharacters(in: .whitespacesAndNewlines)
        guard isValidKeyFormat(trimmed) else {
            return false
        }

        let signature = Self.generateSignature(for: trimmed)
        saveToKeychain(key: trimmed, signature: signature)

        DispatchQueue.main.async {
            self.tier = .pro
            self.isActivated = true
        }
        return true
    }

    /// Deactivate current license.
    public func deactivate() {
        removeFromKeychain()
        DispatchQueue.main.async {
            self.tier = .free
            self.isActivated = false
        }
    }

    /// Verify stored license is still valid (tamper check).
    public func verify() -> Bool {
        guard let stored = loadFromKeychain() else {
            return false
        }
        let expected = Self.generateSignature(for: stored.key)
        guard stored.signature == expected else {
            // Tampered — remove
            removeFromKeychain()
            DispatchQueue.main.async {
                self.tier = .free
                self.isActivated = false
            }
            return false
        }
        return true
    }

    // MARK: - Signature

    public static func generateSignature(for key: String) -> String {
        let input = key + salt
        let data = Data(input.utf8)
        let hash = SHA256.hash(data: data)
        return hash.map { String(format: "%02x", $0) }.joined()
    }

    // MARK: - Key Format

    /// Accept Gumroad-style keys: XXXX-XXXX-XXXX-XXXX or any 16+ alphanumeric string
    private func isValidKeyFormat(_ key: String) -> Bool {
        // Gumroad delivers keys like "XXXX-XXXX-XXXX-XXXX"
        let pattern = "^[A-Za-z0-9]{4}(-[A-Za-z0-9]{4}){3}$"
        if let regex = try? NSRegularExpression(pattern: pattern),
           regex.firstMatch(in: key, range: NSRange(key.startIndex..., in: key)) != nil {
            return true
        }
        // Also accept raw alphanumeric keys 16+ chars
        let alphanum = CharacterSet.alphanumerics
        return key.count >= 16 && key.unicodeScalars.allSatisfy { alphanum.contains($0) }
    }

    // MARK: - Keychain

    private func saveToKeychain(key: String, signature: String) {
        let data: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: Self.keychainService,
            kSecAttrAccount as String: Self.keychainAccount,
            kSecValueData as String: Data("\(key):\(signature)".utf8)
        ]
        SecItemDelete(data as CFDictionary)
        SecItemAdd(data as CFDictionary, nil)
    }

    private func loadFromKeychain() -> (key: String, signature: String)? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: Self.keychainService,
            kSecAttrAccount as String: Self.keychainAccount,
            kSecReturnData as String: true
        ]
        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        guard status == errSecSuccess, let data = result as? Data else {
            return nil
        }
        let str = String(decoding: data, as: UTF8.self)
        let parts = str.split(separator: ":", maxSplits: 1)
        guard parts.count == 2 else { return nil }
        return (String(parts[0]), String(parts[1]))
    }

    private func removeFromKeychain() {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: Self.keychainService,
            kSecAttrAccount as String: Self.keychainAccount
        ]
        SecItemDelete(query as CFDictionary)
    }

    private func loadSavedLicense() {
        guard verify() else { return }
        tier = .pro
        isActivated = true
    }
}
