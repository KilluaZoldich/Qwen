//
//  ContentView.swift
//  LuxeTV
//
//  Main UI - High Fashion Netflix-style interface
//

import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = PlaylistViewModel()
    @State private var showingImportSheet = false
    
    var body: some View {
        ZStack {
            // Background gradient elegante
            LinearGradient(
                colors: [.backgroundPrimary, .backgroundSecondary],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            if viewModel.currentPlaylist == nil {
                // Welcome Screen
                WelcomeView(viewModel: viewModel)
                    .transition(.opacity.combined(with: .move(edge: .bottom)))
            } else {
                // Main Interface
                MainInterfaceView(viewModel: viewModel)
                    .transition(.opacity)
            }
        }
        .animation(.elegant, value: viewModel.currentPlaylist)
        .sheet(isPresented: $showingImportSheet) {
            ImportPlaylistView(viewModel: viewModel)
        }
        .toolbar {
            ToolbarItemGroup(placement: .automatic) {
                if viewModel.currentPlaylist != nil {
                    Button(action: { showingImportSheet.toggle() }) {
                        Label("Importa Playlist", systemImage: "plus.circle")
                    }
                    .keyboardShortcut("n", modifiers: .command)
                }
            }
        }
    }
}

// MARK: - Welcome Screen
struct WelcomeView: View {
    @ObservedObject var viewModel: PlaylistViewModel
    @State private var isAnimating = false
    
    var body: some View {
        VStack(spacing: 0) {
            Spacer()
            
            // Logo / Title
            Text("LuxeTV")
                .font(.system(size: 80, weight: .light, design: .default))
                .foregroundColor(.textPrimary)
                .tracking(8)
                .scaleEffect(isAnimating ? 1.0 : 0.95)
                .opacity(isAnimating ? 1.0 : 0.0)
            
            Text("IPTV Reimagined")
                .font(LuxeTypography.title3)
                .foregroundColor(.textTertiary)
                .tracking(2)
                .padding(.top, LuxeSpacing.sm)
                .opacity(isAnimating ? 1.0 : 0.0)
            
            Spacer()
            
            // Action Buttons
            VStack(spacing: LuxeSpacing.md) {
                Button(action: {
                    withAnimation {
                        viewModel.loadDemoData()
                    }
                }) {
                    HStack {
                        Image(systemName: "play.circle.fill")
                            .font(.title2)
                        Text("Prova Demo")
                            .font(LuxeTypography.headline)
                    }
                    .frame(width: 280, height: 56)
                    .background(Color.luxeGold)
                    .foregroundColor(.luxeBlack)
                    .cornerRadius(LuxeRadius.lg)
                }
                .buttonStyle(.plain)
                
                Button(action: {}) {
                    HStack {
                        Image(systemName: "link")
                            .font(.title3)
                        Text("Importa Playlist M3U")
                            .font(LuxeTypography.body)
                    }
                    .frame(width: 280, height: 56)
                    .background(Color.backgroundTertiary)
                    .foregroundColor(.textPrimary)
                    .cornerRadius(LuxeRadius.lg)
                    .overlay(
                        RoundedRectangle(cornerRadius: LuxeRadius.lg)
                            .stroke(Color.textSecondary.opacity(0.3), lineWidth: 1)
                    )
                }
                .buttonStyle(.plain)
            }
            .padding(.bottom, LuxeSpacing.xxl * 2)
            .opacity(isAnimating ? 1.0 : 0.0)
        }
        .onAppear {
            withAnimation(.slow) {
                isAnimating = true
            }
        }
    }
}

// MARK: - Main Interface
struct MainInterfaceView: View {
    @ObservedObject var viewModel: PlaylistViewModel
    @State private var sidebarWidth: CGFloat = 280
    
    var body: some View {
        HStack(spacing: 0) {
            // Sidebar - Categories
            SidebarView(viewModel: viewModel)
                .frame(width: sidebarWidth)
                .background(Color.backgroundSecondary)
            
            Divider()
                .background(Color.textSecondary.opacity(0.1))
            
            // Main Content - Channels
            ChannelGridView(viewModel: viewModel)
                .frame(maxWidth: .infinity)
        }
        .overlay(
            Group {
                if viewModel.isPlaying, let channel = viewModel.selectedChannel {
                    PlayerOverlayView(viewModel: viewModel, channel: channel)
                }
            }
        )
    }
}

// MARK: - Sidebar View
struct SidebarView: View {
    @ObservedObject var viewModel: PlaylistViewModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Header
            HStack {
                Text("LuxeTV")
                    .font(LuxeTypography.title3)
                    .fontWeight(.medium)
                    .foregroundColor(.textPrimary)
                    .tracking(4)
                
                Spacer()
            }
            .padding(.horizontal, LuxeSpacing.lg)
            .padding(.vertical, LuxeSpacing.lg)
            
            Divider()
                .background(Color.textSecondary.opacity(0.1))
            
            // Search
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.textTertiary)
                    .font(.caption)
                
                TextField("Cerca canali...", text: $viewModel.searchQuery)
                    .textFieldStyle(.plain)
                    .font(LuxeTypography.body)
                    .foregroundColor(.textPrimary)
            }
            .padding(LuxeSpacing.md)
            .background(Color.backgroundTertiary)
            .cornerRadius(LuxeRadius.md)
            .padding(.horizontal, LuxeSpacing.lg)
            .padding(.vertical, LuxeSpacing.md)
            
            // Categories List
            ScrollView {
                LazyVStack(alignment: .leading, spacing: LuxeSpacing.xs) {
                    ForEach(viewModel.categories) { category in
                        CategoryRowView(
                            category: category,
                            isSelected: viewModel.selectedCategory?.id == category.id
                        )
                        .onTapGesture {
                            viewModel.selectCategory(category)
                        }
                    }
                }
                .padding(.horizontal, LuxeSpacing.lg)
                .padding(.top, LuxeSpacing.md)
            }
            
            Spacer()
            
            // Playlist Info
            if let playlist = viewModel.currentPlaylist {
                VStack(alignment: .leading, spacing: LuxeSpacing.xs) {
                    Divider()
                        .background(Color.textSecondary.opacity(0.1))
                    
                    Text(playlist.name)
                        .font(LuxeTypography.caption)
                        .foregroundColor(.textTertiary)
                        .lineLimit(1)
                    
                    Text("\(playlist.allChannels.count) canali")
                        .font(LuxeTypography.caption2)
                        .foregroundColor(.textTertiary.opacity(0.6))
                }
                .padding(.horizontal, LuxeSpacing.lg)
                .padding(.bottom, LuxeSpacing.lg)
            }
        }
    }
}

struct CategoryRowView: View {
    let category: Category
    let isSelected: Bool
    
    var body: some View {
        HStack {
            Image(systemName: "tv.fill")
                .font(.caption)
                .foregroundColor(isSelected ? .luxeGold : .textTertiary)
            
            Text(category.name)
                .font(LuxeTypography.subheadline)
                .foregroundColor(isSelected ? .textPrimary : .textSecondary)
                .fontWeight(isSelected ? .medium : .regular)
            
            Spacer()
            
            Text("\(category.channels.count)")
                .font(LuxeTypography.caption2)
                .foregroundColor(.textTertiary)
                .padding(.horizontal, LuxeSpacing.sm)
                .padding(.vertical, 2)
                .background(Color.backgroundTertiary)
                .cornerRadius(LuxeRadius.sm)
        }
        .padding(.horizontal, LuxeSpacing.md)
        .padding(.vertical, LuxeSpacing.sm)
        .background(
            RoundedRectangle(cornerRadius: LuxeRadius.md)
                .fill(isSelected ? Color.backgroundTertiary : Color.clear)
        )
        .contentShape(Rectangle())
    }
}

// MARK: - Channel Grid View
struct ChannelGridView: View {
    @ObservedObject var viewModel: PlaylistViewModel
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: LuxeSpacing.lg) {
                // Category Header
                if let category = viewModel.selectedCategory {
                    Text(category.name)
                        .font(LuxeTypography.title)
                        .fontWeight(.light)
                        .foregroundColor(.textPrimary)
                        .padding(.horizontal, LuxeSpacing.xxl)
                        .padding(.top, LuxeSpacing.xl)
                }
                
                // Channels Grid
                LazyVGrid(
                    columns: [
                        GridItem(.adaptive(minimum: 200, maximum: 240), spacing: LuxeSpacing.lg)
                    ],
                    spacing: LuxeSpacing.lg
                ) {
                    ForEach(viewModel.displayedChannels) { channel in
                        ChannelCardView(channel: channel)
                            .onTapGesture {
                                viewModel.selectChannel(channel)
                            }
                    }
                }
                .padding(.horizontal, LuxeSpacing.xxl)
                .padding(.bottom, LuxeSpacing.xxl)
                
                if viewModel.displayedChannels.isEmpty {
                    VStack(spacing: LuxeSpacing.md) {
                        Image(systemName: "tv.slash")
                            .font(.system(size: 48))
                            .foregroundColor(.textTertiary)
                        
                        Text("Nessun canale trovato")
                            .font(LuxeTypography.title3)
                            .foregroundColor(.textTertiary)
                    }
                    .frame(maxWidth: .infinity, maxHeight: 400)
                }
            }
        }
    }
}

struct ChannelCardView: View {
    let channel: Channel
    @State private var isHovering = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: LuxeSpacing.sm) {
            // Thumbnail/Logo Area
            ZStack {
                Rectangle()
                    .fill(
                        LinearGradient(
                            colors: [.backgroundTertiary, .backgroundSecondary],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .aspectRatio(16/9, contentMode: .fit)
                    .cornerRadius(LuxeRadius.lg)
                
                if let logoURL = channel.logoURL {
                    AsyncImage(url: logoURL) { phase in
                        switch phase {
                        case .empty:
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: .luxeGold))
                        case .success(let image):
                            image
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                                .frame(maxWidth: 120, maxHeight: 60)
                        case .failure:
                            Image(systemName: "tv.fill")
                                .font(.largeTitle)
                                .foregroundColor(.textTertiary)
                        @unknown default:
                            EmptyView()
                        }
                    }
                } else {
                    Image(systemName: "tv.fill")
                        .font(.largeTitle)
                        .foregroundColor(.textTertiary)
                }
            }
            .overlay(
                RoundedRectangle(cornerRadius: LuxeRadius.lg)
                    .stroke(
                        isHovering ? Color.luxeGold : Color.clear,
                        lineWidth: 2
                    )
            )
            .shadow(color: isHovering ? .black.opacity(0.4) : .clear, radius: 12, y: 8)
            .scaleEffect(isHovering ? 1.02 : 1.0)
            
            // Channel Name
            Text(channel.name)
                .font(LuxeTypography.subheadline)
                .foregroundColor(.textPrimary)
                .lineLimit(2)
                .multilineTextAlignment(.leading)
        }
        .animation(.smooth, value: isHovering)
        .onHover { hovering in
            withAnimation(.swift) {
                isHovering = hovering
            }
        }
    }
}

// MARK: - Player Overlay
struct PlayerOverlayView: View {
    @ObservedObject var viewModel: PlaylistViewModel
    let channel: Channel
    @State private var showControls = true
    
    var body: some View {
        ZStack {
            // Video placeholder (da sostituire con AVPlayer)
            Color.black
                .ignoresSafeArea()
            
            VStack {
                Spacer()
                
                // Controls overlay
                if showControls {
                    VStack(spacing: LuxeSpacing.md) {
                        Text(channel.name)
                            .font(LuxeTypography.title2)
                            .foregroundColor(.textPrimary)
                        
                        Text("Riproduzione in corso...")
                            .font(LuxeTypography.body)
                            .foregroundColor(.textSecondary)
                        
                        Button(action: {
                            viewModel.stopPlayback()
                        }) {
                            HStack {
                                Image(systemName: "stop.fill")
                                Text("Ferma")
                            }
                            .font(LuxeTypography.headline)
                            .padding(.horizontal, LuxeSpacing.lg)
                            .padding(.vertical, LuxeSpacing.sm)
                            .background(Color.backgroundTertiary.opacity(0.9))
                            .foregroundColor(.textPrimary)
                            .cornerRadius(LuxeRadius.md)
                        }
                    }
                    .padding(.bottom, LuxeSpacing.xxl)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
        }
        .onTapGesture {
            withAnimation(.swift) {
                showControls.toggle()
            }
        }
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                withAnimation(.swift) {
                    showControls = false
                }
            }
        }
    }
}

// MARK: - Import Playlist View
struct ImportPlaylistView: View {
    @ObservedObject var viewModel: PlaylistViewModel
    @Environment(\.dismiss) var dismiss
    @State private var importURL = ""
    @State private var importName = ""
    
    var body: some View {
        VStack(spacing: LuxeSpacing.lg) {
            Text("Importa Playlist")
                .font(LuxeTypography.title2)
                .foregroundColor(.textPrimary)
            
            TextField("Nome Playlist", text: $importName)
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .padding(.horizontal)
            
            TextField("URL M3U/M3U8", text: $importURL)
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .padding(.horizontal)
            
            HStack(spacing: LuxeSpacing.md) {
                Button("Annulla") {
                    dismiss()
                }
                .buttonStyle(.bordered)
                
                Button("Importa") {
                    if let url = URL(string: importURL) {
                        Task {
                            await viewModel.loadPlaylistFromURL(url, name: importName.isEmpty ? "Imported" : importName)
                            dismiss()
                        }
                    }
                }
                .buttonStyle(.borderedProminent)
                .disabled(importURL.isEmpty)
            }
            .padding(.top)
        }
        .padding()
        .frame(width: 400)
    }
}

#Preview {
    ContentView()
        .frame(width: 1400, height: 900)
}
