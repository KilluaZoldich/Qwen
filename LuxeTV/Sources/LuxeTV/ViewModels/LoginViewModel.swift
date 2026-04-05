//
//  LoginViewModel.swift
//  LuxeTV
//
//  ViewModel per gestione login e autenticazione
//

import Foundation
import SwiftUI

@MainActor
class LoginViewModel: ObservableObject {
    
    // MARK: - Published Properties
    
    @Published var serverURL: String = ""
    @Published var username: String = ""
    @Published var password: String = ""
    @Published var rememberMe: Bool = true
    
    @Published var isLoading: Bool = false
    @Published var isAuthenticated: Bool = false
    @Published var errorMessage: String?
    @Published var isPasswordVisible: Bool = false
    @Published var serverURLError: Bool = false
    
    // MARK: - Computed Properties
    
    var isValid: Bool {
        !serverURL.isEmpty && !username.isEmpty && !password.isEmpty
    }
    
    private var credentials: XCAredentials {
        XCAredentials(
            serverURL: serverURL,
            username: username,
            password: password,
            rememberMe: rememberMe
        )
    }
    
    // MARK: - Public Methods
    
    /// Esegue il login con le credenziali inserite
    func login() async {
        guard isValid else {
            errorMessage = "Inserisci tutti i campi richiesti"
            return
        }
        
        isLoading = true
        errorMessage = nil
        serverURLError = false
        
        do {
            let authService = AuthService.shared
            let response = try await authService.authenticate(credentials: credentials)
            
            if response.isAuthenticated {
                isAuthenticated = true
                errorMessage = nil
                
                // Carica contenuti dopo login riuscito
                await loadContentAfterLogin()
            } else {
                throw AuthError.authenticationFailed
            }
        } catch let error as AuthError {
            errorMessage = error.errorDescription
            if case .invalidURL = error {
                serverURLError = true
            }
        } catch {
            errorMessage = "Errore imprevisto: \(error.localizedDescription)"
        }
        
        isLoading = false
    }
    
    /// Controlla se ci sono credenziali salvate per auto-login
    func checkSavedCredentials() async {
        isLoading = true
        
        let authService = AuthService.shared
        if let savedCredentials = await authService.loadSavedCredentials() {
            // Popola i campi con le credenziali salvate
            serverURL = savedCredentials.serverURL
            username = savedCredentials.username
            password = savedCredentials.password
            rememberMe = savedCredentials.rememberMe
            
            // Tenta auto-login
            do {
                let response = try await authService.authenticate(credentials: savedCredentials)
                if response.isAuthenticated {
                    isAuthenticated = true
                }
            } catch {
                // Auto-login fallito, mostra form
                isAuthenticated = false
            }
        }
        
        isLoading = false
    }
    
    /// Logout
    func logout() async {
        let authService = AuthService.shared
        await authService.logout()
        
        withAnimation(.swift) {
            isAuthenticated = false
            serverURL = ""
            username = ""
            password = ""
            rememberMe = true
            errorMessage = nil
        }
    }
    
    // MARK: - Private Methods
    
    private func loadContentAfterLogin() async {
        // Qui si potrebbe caricare la lista canali, categorie, ecc.
        // dopo un login riuscito con Xtream Codes
        print("Login riuscito, caricamento contenuti...")
    }
}
