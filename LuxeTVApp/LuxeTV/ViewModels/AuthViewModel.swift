//
//  AuthViewModel.swift
//  LuxeTV
//
//  Gestione autenticazione Xtream Codes e Keychain
//

import Foundation
import Security
import Combine

class AuthViewModel: ObservableObject {
    @Published var isAuthenticated = false
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var userInfo: XtreamUserInfo?
    @Published var serverInfo: XtreamServerInfo?
    
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Keychain Management
    private let serviceName = "com.luxetv.app"
    private let accountKey = "iptv_credentials"
    
    func saveToKeychain(credentials: UserCredentials) throws {
        let jsonData = try JSONEncoder().encode(credentials)
        
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: serviceName,
            kSecAttrAccount as String: accountKey,
            kSecValueData as String: jsonData
        ]
        
        // Delete existing item first
        SecItemDelete(query as CFDictionary)
        
        let status = SecItemAdd(query as CFDictionary, nil)
        guard status == errSecSuccess else {
            throw KeychainError.saveFailed(status)
        }
    }
    
    func loadFromKeychain() -> UserCredentials? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: serviceName,
            kSecAttrAccount as String: accountKey,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        
        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        
        guard status == errSecSuccess,
              let data = result as? Data,
              let credentials = try? JSONDecoder().decode(UserCredentials.self, from: data) else {
            return nil
        }
        
        return credentials
    }
    
    func deleteFromKeychain() {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: serviceName,
            kSecAttrAccount as String: accountKey
        ]
        
        SecItemDelete(query as CFDictionary)
    }
    
    // MARK: - Authentication
    func authenticate(url: String, username: String, password: String, rememberMe: Bool) async -> Bool {
        isLoading = true
        errorMessage = nil
        
        // Normalize URL (remove http/https prefix if present, we'll add it back)
        var baseURL = url.trimmingCharacters(in: .whitespaces)
        if baseURL.hasPrefix("http://") {
            baseURL = String(baseURL.dropFirst(7))
        } else if baseURL.hasPrefix("https://") {
            baseURL = String(baseURL.dropFirst(8))
        }
        
        // Try HTTP first, then HTTPS
        let protocols = ["http", "https"]
        
        for protocolType in protocols {
            let fullURL = "\(protocolType)://\(baseURL)/player_api.php?username=\(username)&password=\(password)"
            
            guard let apiURL = URL(string: fullURL) else {
                continue
            }
            
            do {
                let (data, response) = try await URLSession.shared.data(from: apiURL)
                
                guard let httpResponse = response as? HTTPURLResponse,
                      (200...299).contains(httpResponse.statusCode) else {
                    continue
                }
                
                let decoder = JSONDecoder()
                let authResponse = try decoder.decode(XtreamAuthResponse.self, from: data)
                
                if let userInfo = authResponse.user_info, userInfo.auth == 1 {
                    DispatchQueue.main.async {
                        self.userInfo = userInfo
                        self.serverInfo = authResponse.server_info
                        self.isAuthenticated = true
                        self.isLoading = false
                        
                        if rememberMe {
                            let creds = UserCredentials(
                                serverURL: baseURL,
                                username: username,
                                password: password,
                                rememberMe: true
                            )
                            try? self.saveToKeychain(credentials: creds)
                        }
                    }
                    return true
                }
            } catch {
                continue
            }
        }
        
        DispatchQueue.main.async {
            self.isLoading = false
            self.errorMessage = "Autenticazione fallita. Verifica URL, username e password."
        }
        
        return false
    }
    
    func logout() {
        deleteFromKeychain()
        isAuthenticated = false
        userInfo = nil
        serverInfo = nil
        errorMessage = nil
    }
    
    func getStreamURL(streamId: Int, streamType: String, extensionType: String = "m3u8") -> String {
        guard let info = userInfo,
              let server = serverInfo,
              let url = server.url,
              let port = server.port else {
            return ""
        }
        
        let protocolType = server.server_protocol ?? "http"
        let username = info.username ?? ""
        let password = info.password ?? ""
        
        return "\(protocolType)://\(url):\(port)/\(streamType)/\(username)/\(password)/\(streamId).\(extensionType)"
    }
}

// MARK: - Keychain Errors
enum KeychainError: Error {
    case saveFailed(OSStatus)
    case loadFailed(OSStatus)
    case deleteFailed(OSStatus)
}
