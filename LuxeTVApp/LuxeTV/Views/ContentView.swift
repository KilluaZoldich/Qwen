//
//  ContentView.swift
//  LuxeTV
//
//  Vista principale con gestione login/main
//

import SwiftUI

struct ContentView: View {
    @EnvironmentObject var appState: AppState
    @StateObject private var authViewModel = AuthViewModel()
    @StateObject private var contentViewModel = ContentViewModel(authViewModel: AuthViewModel())
    
    var body: some View {
        Group {
            if appState.currentView == .login || !authViewModel.isAuthenticated {
                LoginView(authViewModel: authViewModel)
                    .environmentObject(appState)
            } else {
                MainView(authViewModel: authViewModel, contentViewModel: contentViewModel)
                    .environmentObject(appState)
            }
        }
        .frame(minWidth: 1200, minHeight: 800)
        .background(Color.black)
    }
}

#Preview {
    ContentView()
        .environmentObject(AppState())
}
