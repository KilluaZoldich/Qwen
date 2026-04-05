//
//  LoginView.swift
//  LuxeTV
//
//  Interfaccia di login elegante stile "high fashion"
//

import SwiftUI

struct LoginView: View {
    @EnvironmentObject var appState: AppState
    @ObservedObject var authViewModel: AuthViewModel
    
    @State private var serverURL: String = ""
    @State private var username: String = ""
    @State private var password: String = ""
    @State private var rememberMe: Bool = false
    @State private var showPassword: Bool = false
    
    var body: some View {
        ZStack {
            // Background gradient elegante
            LinearGradient(
                gradient: Gradient(colors: [Color.black, Color.black.opacity(0.9)]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            
            // Elemento decorativo
            RoundedRectangle(cornerRadius: 300)
                .fill(
                    LinearGradient(
                        colors: [Color(red: 0.8, green: 0.6, blue: 0.2).opacity(0.15), 
                                Color(red: 0.9, green: 0.7, blue: 0.3).opacity(0.05)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 600, height: 600)
                .blur(radius: 80)
                .offset(x: -200, y: -200)
            
            VStack(spacing: 0) {
                Spacer()
                
                // Logo e titolo
                VStack(spacing: 16) {
                    Text("LUXE TV")
                        .font(.system(size: 56, weight: .thin, design: .serif))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [Color(red: 0.9, green: 0.75, blue: 0.5), 
                                        Color(red: 0.7, green: 0.5, blue: 0.2)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .tracking(8)
                    
                    Text("Premium IPTV Experience")
                        .font(.system(size: 14, weight: .light))
                        .foregroundColor(.gray)
                        .tracking(3)
                }
                .padding(.bottom, 40)
                
                // Form di login
                VStack(spacing: 20) {
                    // Server URL Field
                    CustomTextField(
                        placeholder: "Server URL (es: example.com)",
                        text: $serverURL,
                        icon: "globe"
                    )
                    .autocapitalization(.none)
                    .disableAutocorrection(true)
                    
                    // Username Field
                    CustomTextField(
                        placeholder: "Username",
                        text: $username,
                        icon: "person"
                    )
                    .autocapitalization(.none)
                    .disableAutocorrection(true)
                    
                    // Password Field
                    HStack(spacing: 0) {
                        CustomTextField(
                            placeholder: "Password",
                            text: $password,
                            icon: "lock",
                            isSecure: !showPassword
                        )
                        
                        Button(action: {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                showPassword.toggle()
                            }
                        }) {
                            Image(systemName: showPassword ? "eye.slash" : "eye")
                                .foregroundColor(.gray)
                                .font(.system(size: 14))
                                .frame(width: 40, height: 40)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                    }
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.gray.opacity(0.2), lineWidth: 1)
                            .background(Color.white.opacity(0.02))
                    )
                    
                    // Remember Me Toggle
                    HStack {
                        Button(action: {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                rememberMe.toggle()
                            }
                        }) {
                            ZStack {
                                RoundedRectangle(cornerRadius: 6)
                                    .fill(rememberMe ? Color(red: 0.8, green: 0.6, blue: 0.2) : Color.clear)
                                    .frame(width: 20, height: 20)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 6)
                                            .stroke(Color.gray.opacity(0.4), lineWidth: 1)
                                    )
                                
                                if rememberMe {
                                    Image(systemName: "checkmark")
                                        .font(.system(size: 12, weight: .bold))
                                        .foregroundColor(.black)
                                }
                            }
                        }
                        .buttonStyle(.plain)
                        
                        Text("Ricorda credenziali")
                            .font(.system(size: 13, weight: .light))
                            .foregroundColor(.gray)
                        
                        Spacer()
                    }
                    .padding(.horizontal, 4)
                    
                    // Error Message
                    if let error = authViewModel.errorMessage {
                        Text(error)
                            .font(.system(size: 12))
                            .foregroundColor(.red)
                            .frame(maxWidth: .infinity, alignment: .center)
                            .padding(.top, 8)
                    }
                    
                    // Login Button
                    Button(action: {
                        Task {
                            await authViewModel.authenticate(
                                url: serverURL,
                                username: username,
                                password: password,
                                rememberMe: rememberMe
                            )
                            
                            if authViewModel.isAuthenticated {
                                withAnimation(.easeInOut(duration: 0.3)) {
                                    appState.currentView = .main
                                }
                            }
                        }
                    }) {
                        HStack {
                            if authViewModel.isLoading {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: Color.black))
                                    .scaleEffect(0.8)
                            } else {
                                Text("ACCEDI")
                                    .font(.system(size: 14, weight: .semibold))
                                    .tracking(3)
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(
                            LinearGradient(
                                colors: [Color(red: 0.9, green: 0.75, blue: 0.5), 
                                        Color(red: 0.8, green: 0.6, blue: 0.2)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .foregroundColor(.black)
                        .cornerRadius(12)
                        .shadow(color: Color(red: 0.8, green: 0.6, blue: 0.2).opacity(0.3), radius: 10, x: 0, y: 5)
                    }
                    .disabled(authViewModel.isLoading || serverURL.isEmpty || username.isEmpty || password.isEmpty)
                    .opacity(authViewModel.isLoading || serverURL.isEmpty || username.isEmpty || password.isEmpty ? 0.5 : 1.0)
                    .animation(.easeInOut(duration: 0.2), value: authViewModel.isLoading)
                }
                .padding(.horizontal, 40)
                
                Spacer()
                
                // Footer
                Text("Designed for Premium Viewing")
                    .font(.system(size: 11, weight: .ultraLight))
                    .foregroundColor(.gray.opacity(0.5))
                    .tracking(2)
                    .padding(.bottom, 20)
            }
            .frame(maxWidth: 500)
        }
    }
}

// MARK: - Custom TextField Component
struct CustomTextField: View {
    let placeholder: String
    @Binding var text: String
    let icon: String
    var isSecure: Bool = false
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundColor(.gray.opacity(0.5))
                .font(.system(size: 14))
                .frame(width: 20)
            
            if isSecure {
                SecureField(placeholder, text: $text)
                    .foregroundColor(.white)
            } else {
                TextField(placeholder, text: $text)
                    .foregroundColor(.white)
            }
        }
        .font(.system(size: 14, weight: .light))
        .padding(.vertical, 14)
        .padding(.horizontal, 16)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.gray.opacity(0.2), lineWidth: 1)
                .background(Color.white.opacity(0.02))
        )
    }
}

#Preview {
    LoginView(authViewModel: AuthViewModel())
        .environmentObject(AppState())
        .frame(minWidth: 1200, minHeight: 800)
        .background(Color.black)
}
