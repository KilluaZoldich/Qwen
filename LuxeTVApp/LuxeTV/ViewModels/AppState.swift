//
//  AppState.swift
//  LuxeTV
//
//  Stato globale dell'applicazione
//

import SwiftUI
import Combine

class AppState: ObservableObject {
    @Published var isAuthenticated = false
    @Published var credentials: UserCredentials?
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var currentView: AppView = .login
    
    // Content Data
    @Published var liveCategories: [LiveCategory] = []
    @Published var vodCategories: [VodCategory] = []
    @Published var seriesCategories: [SeriesCategory] = []
    
    @Published var liveStreams: [Int: [LiveStream]] = [:] // Grouped by category
    @Published var vodStreams: [Int: [VodStream]] = [:]
    @Published var seriesStreams: [Int: [SeriesStream]] = [:]
    
    @Published var enhancedContent: [EnhancedContent] = []
    
    // Search & Filters
    @Published var searchQuery: String = ""
    @Published var selectedFilterType: SearchFilterType = .all
    @Published var selectedGenre: GenreFilter = .all
    @Published var selectedCategory: String?
    
    // UI State
    @Published var sidebarWidth: CGFloat = 280
    @Published var isSidebarCollapsed = false
    
    enum AppView {
        case login
        case main
        case player
    }
    
    init() {
        loadSavedCredentials()
    }
    
    // MARK: - Credential Management
    func loadSavedCredentials() {
        if let savedData = UserDefaults.standard.data(forKey: "savedCredentials"),
           let decoded = try? JSONDecoder().decode(UserCredentials.self, from: savedData) {
            self.credentials = decoded
            if decoded.rememberMe && !decoded.serverURL.isEmpty {
                // Auto-login could be implemented here
                self.isAuthenticated = false // Require manual login for security
            }
        }
    }
    
    func saveCredentials(_ creds: UserCredentials) {
        self.credentials = creds
        if creds.rememberMe {
            if let encoded = try? JSONEncoder().encode(creds) {
                UserDefaults.standard.set(encoded, forKey: "savedCredentials")
            }
        } else {
            UserDefaults.standard.removeObject(forKey: "savedCredentials")
        }
    }
    
    func clearCredentials() {
        self.credentials = nil
        self.isAuthenticated = false
        UserDefaults.standard.removeObject(forKey: "savedCredentials")
    }
}
