//
//  LoginView.swift
//  LuxeTV
//
//  Schermata di login con supporto Xtream Codes e "Ricorda credenziali"
//

import SwiftUI

struct LoginView: View {
    @StateObject private var viewModel = LoginViewModel()
    @Binding var isAuthenticated: Bool
    
    var body: some View {
        ZStack {
            // Background elegante
            LinearGradient(
                colors: [.backgroundPrimary, .backgroundSecondary],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 0) {
                Spacer()
                
                // Logo
                Text("LuxeTV")
                    .font(.system(size: 64, weight: .light, design: .default))
                    .foregroundColor(.textPrimary)
                    .tracking(6)
                    .padding(.bottom, LuxeSpacing.xl)
                
                Text("IPTV Premium Experience")
                    .font(LuxeTypography.title3)
                    .foregroundColor(.textTertiary)
                    .tracking(2)
                    .padding(.bottom, LuxeSpacing.xxl * 2)
                
                // Login Form Card
                VStack(spacing: LuxeSpacing.lg) {
                    // Server URL Field
                    LabeledContent("Server URL", value: "") {
                        HStack {
                            Image(systemName: "server.rack")
                                .foregroundColor(.textTertiary)
                            
                            TextField("http://example.com", text: $viewModel.serverURL)
                                .textFieldStyle(.plain)
                                .font(LuxeTypography.body)
                                .foregroundColor(.textPrimary)
                                .autocapitalization(.none)
                                .keyboardType(.URL)
                                .disableAutocorrection(true)
                        }
                        .padding(LuxeSpacing.md)
                        .background(Color.backgroundTertiary)
                        .cornerRadius(LuxeRadius.md)
                        .overlay(
                            RoundedRectangle(cornerRadius: LuxeRadius.md)
                                .stroke(viewModel.serverURLError ? Color.luxeRed : Color.clear, lineWidth: 2)
                        )
                    }
                    
                    // Username Field
                    LabeledContent("Username", value: "") {
                        HStack {
                            Image(systemName: "person.fill")
                                .foregroundColor(.textTertiary)
                            
                            TextField("Username", text: $viewModel.username)
                                .textFieldStyle(.plain)
                                .font(LuxeTypography.body)
                                .foregroundColor(.textPrimary)
                                .autocapitalization(.none)
                                .disableAutocorrection(true)
                        }
                        .padding(LuxeSpacing.md)
                        .background(Color.backgroundTertiary)
                        .cornerRadius(LuxeRadius.md)
                    }
                    
                    // Password Field
                    LabeledContent("Password", value: "") {
                        HStack {
                            Image(systemName: "lock.fill")
                                .foregroundColor(.textTertiary)
                            
                            if viewModel.isPasswordVisible {
                                TextField("Password", text: $viewModel.password)
                                    .textFieldStyle(.plain)
                                    .font(LuxeTypography.body)
                                    .foregroundColor(.textPrimary)
                            } else {
                                SecureField("Password", text: $viewModel.password)
                                    .textFieldStyle(.plain)
                                    .font(LuxeTypography.body)
                                    .foregroundColor(.textPrimary)
                            }
                            
                            Button(action: {
                                withAnimation(.swift) {
                                    viewModel.isPasswordVisible.toggle()
                                }
                            }) {
                                Image(systemName: viewModel.isPasswordVisible ? "eye.slash" : "eye")
                                    .foregroundColor(.textTertiary)
                            }
                            .buttonStyle(.plain)
                        }
                        .padding(LuxeSpacing.md)
                        .background(Color.backgroundTertiary)
                        .cornerRadius(LuxeRadius.md)
                    }
                    
                    // Remember Me & Forgot Password
                    HStack {
                        Toggle("Ricorda credenziali", isOn: $viewModel.rememberMe)
                            .toggleStyle(.checkbox)
                            .font(LuxeTypography.caption)
                            .foregroundColor(.textSecondary)
                        
                        Spacer()
                        
                        Button("Aiuto") {
                            // TODO: Mostra help
                        }
                        .font(LuxeTypography.caption)
                        .foregroundColor(.luxeGold)
                        .buttonStyle(.plain)
                    }
                    .padding(.horizontal, LuxeSpacing.sm)
                    
                    // Error Message
                    if let error = viewModel.errorMessage {
                        HStack {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .foregroundColor(.luxeRed)
                            Text(error)
                                .font(LuxeTypography.caption)
                                .foregroundColor(.luxeRed)
                        }
                        .padding(.vertical, LuxeSpacing.sm)
                        .transition(.opacity.combined(with: .move(edge: .top)))
                    }
                    
                    // Login Button
                    Button(action: {
                        Task {
                            await viewModel.login()
                            if viewModel.isAuthenticated {
                                withAnimation(.elegant) {
                                    isAuthenticated = true
                                }
                            }
                        }
                    }) {
                        HStack {
                            if viewModel.isLoading {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: .luxeBlack))
                                    .scaleEffect(0.8)
                            } else {
                                Image(systemName: "arrow.right.circle.fill")
                                    .font(.title3)
                            }
                            
                            Text(viewModel.isLoading ? "Accesso in corso..." : "Accedi")
                                .font(LuxeTypography.headline)
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(viewModel.isValid ? Color.luxeGold : Color.textTertiary.opacity(0.3))
                        .foregroundColor(.luxeBlack)
                        .cornerRadius(LuxeRadius.lg)
                    }
                    .buttonStyle(.plain)
                    .disabled(!viewModel.isValid || viewModel.isLoading)
                    .padding(.top, LuxeSpacing.md)
                    
                    // Divider
                    HStack {
                        Rectangle()
                            .fill(Color.textSecondary.opacity(0.2))
                            .frame(height: 1)
                        
                        Text("oppure")
                            .font(LuxeTypography.caption)
                            .foregroundColor(.textTertiary)
                            .padding(.horizontal, LuxeSpacing.md)
                        
                        Rectangle()
                            .fill(Color.textSecondary.opacity(0.2))
                            .frame(height: 1)
                    }
                    .padding(.vertical, LuxeSpacing.lg)
                    
                    // Import M3U Button
                    Button(action: {
                        // TODO: Apri sheet per import M3U
                    }) {
                        HStack {
                            Image(systemName: "doc.badge.plus")
                            Text("Importa Playlist M3U")
                        }
                        .font(LuxeTypography.body)
                        .foregroundColor(.textSecondary)
                        .padding(.vertical, LuxeSpacing.md)
                        .padding(.horizontal, LuxeSpacing.lg)
                        .background(Color.backgroundTertiary)
                        .cornerRadius(LuxeRadius.md)
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, LuxeSpacing.xxl)
                .padding(.bottom, LuxeSpacing.xxl * 2)
                
                Spacer()
            }
        }
        .onAppear {
            Task {
                await viewModel.checkSavedCredentials()
                if viewModel.isAuthenticated {
                    withAnimation(.elegant) {
                        isAuthenticated = true
                    }
                }
            }
        }
    }
}

// MARK: - LabeledContent Helper
struct LabeledContent<Content: View>: View {
    let label: String
    @ViewBuilder let content: Content
    
    init(_ label: String, value: Void = (), @ViewBuilder content: () -> Content) {
        self.label = label
        self.content = content()
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: LuxeSpacing.xs) {
            Text(label)
                .font(LuxeTypography.caption)
                .foregroundColor(.textTertiary)
                .textCase(.uppercase)
                .tracking(1)
            
            content
        }
    }
}

// MARK: - Preview
#Preview {
    LoginView(isAuthenticated: .constant(false))
}
