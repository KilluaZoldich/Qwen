//
//  AuthService.swift
//  LuxeTV
//
//  Servizio per autenticazione Xtream Codes e gestione credenziali
//

import Foundation
import Security

/// Servizio per autenticazione con provider IPTV Xtream Codes
actor AuthService {
    
    static let shared = AuthService()
    
    private let keychainService = KeychainService.shared
    private let sessionManager = URLSession(configuration: .ephemeral)
    
    private var cachedCredentials: XCAredentials?
    private var isAuthenticated = false
    
    // MARK: - Public Methods
    
    /// Autentica con Xtream Codes API
    func authenticate(credentials: XCAredentials) async throws -> XCAuthResponse {
        guard credentials.isValid else {
            throw AuthError.invalidCredentials
        }
        
        let baseURL = credentials.formattedURL
        let urlString = "\(baseURL)/player_api.php?username=\(credentials.username)&password=\(credentials.password)"
        
        guard let url = URL(string: urlString) else {
            throw AuthError.invalidURL
        }
        
        do {
            let (data, response) = try await sessionManager.data(from: url)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                throw AuthError.networkError
            }
            
            guard (200..<300).contains(httpResponse.statusCode) else {
                throw AuthError.authenticationFailed
            }
            
            let decoder = JSONDecoder()
            let authResponse = try decoder.decode(XCAuthResponse.self, from: data)
            
            if authResponse.isAuthenticated {
                self.isAuthenticated = true
                
                // Salva credenziali se "Ricordami" è attivo
                if credentials.rememberMe {
                    try await saveCredentials(credentials)
                } else {
                    self.cachedCredentials = credentials
                }
                
                return authResponse
            } else {
                throw AuthError.authenticationFailed
            }
        } catch let error as AuthError {
            throw error
        } catch {
            throw AuthError.networkError
        }
    }
    
    /// Carica credenziali salvate nel Keychain
    func loadSavedCredentials() async -> XCAredentials? {
        // Prima controlla cache in memoria
        if let cached = cachedCredentials {
            return cached
        }
        
        // Poi controlla Keychain
        do {
            if let saved = try await keychainService.loadCredentials() {
                cachedCredentials = saved
                return saved
            }
        } catch {
            print("Errore nel caricamento credenziali: \(error)")
        }
        
        return nil
    }
    
    /// Rimuove credenziali salvate
    func logout() async {
        cachedCredentials = nil
        isAuthenticated = false
        
        do {
            try await keychainService.deleteCredentials()
        } catch {
            print("Errore nella cancellazione credenziali: \(error)")
        }
    }
    
    /// Verifica se ci sono credenziali salvate
    func hasSavedCredentials() async -> Bool {
        if cachedCredentials != nil {
            return true
        }
        
        do {
            return try await keychainService.loadCredentials() != nil
        } catch {
            return false
        }
    }
    
    /// Auto-login con credenziali salvate
    func autoLogin() async throws -> XCAuthResponse? {
        guard let credentials = try await loadSavedCredentials() else {
            return nil
        }
        
        return try await authenticate(credentials: credentials)
    }
    
    // MARK: - Private Methods
    
    private func saveCredentials(_ credentials: XCAredentials) async throws {
        try await keychainService.saveCredentials(credentials)
        cachedCredentials = credentials
    }
}

// MARK: - Keychain Service

/// Servizio sicuro per memorizzare credenziali nel Keychain
actor KeychainService {
    
    static let shared = KeychainService()
    
    private let serviceName = "com.luxetv.app"
    private let accountName = "iptv_credentials"
    
    enum KeychainError: Error {
        case encodingFailed
        case savingFailed(OSStatus)
        case loadingFailed(OSStatus)
        case deletionFailed(OSStatus)
        case notFound
    }
    
    /// Salva credenziali nel Keychain
    func saveCredentials(_ credentials: XCAredentials) throws {
        // Codifica credenziali in JSON
        guard let data = try? JSONEncoder().encode(credentials) else {
            throw KeychainError.encodingFailed
        }
        
        // Crea query per Keychain
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: serviceName,
            kSecAttrAccount as String: accountName,
            kSecValueData as String: data,
            kSecAttrAccessible as String: kSecAttrAccessibleWhenUnlockedThisDeviceOnly
        ]
        
        // Elimina eventuali credenziali esistenti
        SecItemDelete(query as CFDictionary)
        
        // Salva nuove credenziali
        let status = SecItemAdd(query as CFDictionary, nil)
        
        guard status == errSecSuccess else {
            throw KeychainError.savingFailed(status)
        }
    }
    
    /// Carica credenziali dal Keychain
    func loadCredentials() throws -> XCAredentials? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: serviceName,
            kSecAttrAccount as String: accountName,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        
        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        
        guard status == errSecSuccess else {
            if status == errSecItemNotFound {
                return nil
            }
            throw KeychainError.loadingFailed(status)
        }
        
        guard let data = result as? Data else {
            return nil
        }
        
        return try JSONDecoder().decode(XCAredentials.self, from: data)
    }
    
    /// Elimina credenziali dal Keychain
    func deleteCredentials() throws {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: serviceName,
            kSecAttrAccount as String: accountName
        ]
        
        let status = SecItemDelete(query as CFDictionary)
        
        guard status == errSecSuccess || status == errSecItemNotFound else {
            throw KeychainError.deletionFailed(status)
        }
    }
}

// MARK: - Authentication Errors

enum AuthError: LocalizedError {
    case invalidCredentials
    case invalidURL
    case networkError
    case authenticationFailed
    case keychainError(Error)
    
    var errorDescription: String? {
        switch self {
        case .invalidCredentials:
            return "Credenziali non valide. Controlla URL, username e password."
        case .invalidURL:
            return "URL del server non valido."
        case .networkError:
            return "Errore di connessione. Controlla la tua connessione internet."
        case .authenticationFailed:
            return "Autenticazione fallita. Username o password errati."
        case .keychainError(let error):
            return "Errore sicurezza: \(error.localizedDescription)"
        }
    }
}
