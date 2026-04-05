//
//  MainView.swift
//  LuxeTV
//
//  Interfaccia principale stile Netflix "high fashion"
//

import SwiftUI

struct MainView: View {
    @EnvironmentObject var appState: AppState
    @ObservedObject var authViewModel: AuthViewModel
    @ObservedObject var contentViewModel: ContentViewModel
    
    @State private var selectedTab: MainTab = .home
    @State private var searchQuery: String = ""
    @State private var selectedFilter: SearchFilterType = .all
    @State private var selectedGenre: GenreFilter = .all
    
    enum MainTab: String, CaseIterable {
        case home = "Home"
        case live = "Live TV"
        case movies = "Film"
        case series = "Serie TV"
        case search = "Cerca"
    }
    
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            
            HStack(spacing: 0) {
                // Sidebar
                SidebarView(
                    selectedTab: $selectedTab,
                    authViewModel: authViewModel,
                    contentViewModel: contentViewModel
                )
                .frame(width: appState.isSidebarCollapsed ? 80 : 260)
                .background(Color.black.opacity(0.95))
                .overlay(
                    Rectangle()
                        .fill(Color.gray.opacity(0.1))
                        .frame(width: 1)
                        .alignment(.trailing)
                )
                
                // Main Content
                VStack(spacing: 0) {
                    // Top Search Bar
                    TopBarView(
                        searchQuery: $searchQuery,
                        isSidebarCollapsed: appState.isSidebarCollapsed
                    )
                    
                    // Content Area
                    TabContentView(
                        selectedTab: selectedTab,
                        searchQuery: searchQuery,
                        selectedFilter: $selectedFilter,
                        selectedGenre: $selectedGenre,
                        authViewModel: authViewModel,
                        contentViewModel: contentViewModel
                    )
                }
                .frame(maxWidth: .infinity)
            }
        }
        .onAppear {
            Task {
                await contentViewModel.fetchLiveCategories()
                await contentViewModel.fetchVodCategories()
                await contentViewModel.fetchSeriesCategories()
            }
        }
    }
}

// MARK: - Sidebar View
struct SidebarView: View {
    @Binding var selectedTab: MainView.MainTab
    @ObservedObject var authViewModel: AuthViewModel
    @ObservedObject var contentViewModel: ContentViewModel
    @EnvironmentObject var appState: AppState
    
    var body: some View {
        VStack(spacing: 0) {
            // Logo
            VStack(spacing: 4) {
                Text("LUXE")
                    .font(.system(size: appState.isSidebarCollapsed ? 20 : 28, weight: .thin, design: .serif))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color(red: 0.9, green: 0.75, blue: 0.5), 
                                    Color(red: 0.8, green: 0.6, blue: 0.2)],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .tracking(appState.isSidebarCollapsed ? 3 : 6)
                
                if !appState.isSidebarCollapsed {
                    Text("TV")
                        .font(.system(size: 11, weight: .light))
                        .foregroundColor(.gray)
                        .tracking(4)
                }
            }
            .padding(.vertical, 30)
            .frame(maxWidth: .infinity)
            
            Divider()
                .background(Color.gray.opacity(0.1))
            
            // Navigation
            VStack(spacing: 4) {
                ForEach(MainView.MainTab.allCases, id: \.self) { tab in
                    SidebarButton(
                        tab: tab,
                        isSelected: selectedTab == tab,
                        isCollapsed: appState.isSidebarCollapsed,
                        action: {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                selectedTab = tab
                            }
                        }
                    )
                }
            }
            .padding(.vertical, 20)
            
            Spacer()
            
            // User Info & Logout
            if let userInfo = authViewModel.userInfo {
                VStack(spacing: 12) {
                    if !appState.isSidebarCollapsed {
                        HStack {
                            Circle()
                                .fill(LinearGradient(
                                    colors: [Color(red: 0.8, green: 0.6, blue: 0.2), 
                                            Color(red: 0.9, green: 0.7, blue: 0.3)],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                ))
                                .frame(width: 8, height: 8)
                            
                            Text(userInfo.username ?? "Utente")
                                .font(.system(size: 12, weight: .light))
                                .foregroundColor(.white)
                                .lineLimit(1)
                            
                            Spacer()
                        }
                        .padding(.horizontal, 16)
                    }
                    
                    Button(action: {
                        authViewModel.logout()
                        appState.currentView = .login
                    }) {
                        HStack(spacing: 12) {
                            Image(systemName: "rectangle.portrait.and.arrow.right")
                                .font(.system(size: 16))
                            
                            if !appState.isSidebarCollapsed {
                                Text("Logout")
                                    .font(.system(size: 13, weight: .light))
                            }
                        }
                        .foregroundColor(.gray)
                        .frame(maxWidth: appState.isSidebarCollapsed ? .none : .infinity, alignment: .center)
                        .padding(.vertical, 12)
                        .padding(.horizontal, 16)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
                .padding(.bottom, 20)
            }
        }
    }
}

struct SidebarButton: View {
    let tab: MainView.MainTab
    let isSelected: Bool
    let isCollapsed: Bool
    let action: () -> Void
    
    var icon: String {
        switch tab {
        case .home: return "house"
        case .live: return "tv"
        case .movies: return "film"
        case .series: return "tv.fill"
        case .search: return "magnifyingglass"
        }
    }
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                Image(systemName: icon)
                    .font(.system(size: 18))
                    .foregroundColor(isSelected ? Color(red: 0.8, green: 0.6, blue: 0.2) : .gray)
                    .frame(width: 24)
                
                if !isCollapsed {
                    Text(tab.rawValue)
                        .font(.system(size: 14, weight: isSelected ? .medium : .light))
                        .foregroundColor(isSelected ? .white : .gray)
                        .tracking(0.5)
                    
                    Spacer()
                }
            }
            .frame(maxWidth: isCollapsed ? .none : .infinity, alignment: .leading)
            .padding(.vertical, 14)
            .padding(.horizontal, isCollapsed ? 28 : 24)
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .fill(isSelected ? Color(red: 0.8, green: 0.6, blue: 0.2).opacity(0.15) : Color.clear)
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Top Bar View
struct TopBarView: View {
    @Binding var searchQuery: String
    let isSidebarCollapsed: Bool
    
    var body: some View {
        HStack(spacing: 20) {
            // Search Bar
            HStack(spacing: 12) {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.gray)
                    .font(.system(size: 14))
                
                TextField("Cerca contenuti...", text: $searchQuery)
                    .foregroundColor(.white)
                    .font(.system(size: 14, weight: .light))
                
                if !searchQuery.isEmpty {
                    Button(action: { searchQuery = "" }) {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.gray)
                            .font(.system(size: 14))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.vertical, 12)
            .padding(.horizontal, 16)
            .frame(width: 400)
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color.white.opacity(0.05))
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(Color.gray.opacity(0.2), lineWidth: 1)
                    )
            )
            
            Spacer()
            
            // Profile Icon
            Circle()
                .fill(
                    LinearGradient(
                        colors: [Color(red: 0.8, green: 0.6, blue: 0.2), 
                                Color(red: 0.9, green: 0.7, blue: 0.3)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .frame(width: 36, height: 36)
                .overlay(
                    Image(systemName: "person.fill")
                        .foregroundColor(.black)
                        .font(.system(size: 16))
                )
        }
        .padding(.horizontal, 30)
        .padding(.vertical, 20)
        .background(Color.black.opacity(0.8))
    }
}

// MARK: - Tab Content View
struct TabContentView: View {
    let selectedTab: MainView.MainTab
    let searchQuery: String
    @Binding var selectedFilter: SearchFilterType
    @Binding var selectedGenre: GenreFilter
    @ObservedObject var authViewModel: AuthViewModel
    @ObservedObject var contentViewModel: ContentViewModel
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 30) {
                switch selectedTab {
                case .home:
                    HomeContentView(contentViewModel: contentViewModel)
                case .live:
                    LiveContentView(
                        categories: contentViewModel.liveCategories,
                        streams: contentViewModel.liveStreams
                    )
                case .movies:
                    MoviesContentView(
                        categories: contentViewModel.vodCategories,
                        streams: contentViewModel.vodStreams
                    )
                case .series:
                    SeriesContentView(
                        categories: contentViewModel.seriesCategories,
                        streams: contentViewModel.seriesStreams
                    )
                case .search:
                    SearchContentView(
                        searchQuery: searchQuery,
                        selectedFilter: $selectedFilter,
                        selectedGenre: $selectedGenre,
                        contentViewModel: contentViewModel
                    )
                }
            }
            .padding(30)
        }
        .background(Color.black)
    }
}

// Placeholder Views - To be implemented
struct HomeContentView: View {
    @ObservedObject var contentViewModel: ContentViewModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("Continua a guardare")
                .font(.system(size: 24, weight: .light))
                .foregroundColor(.white)
                .tracking(1)
            
            // Featured content placeholder
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 200, maximum: 250))], spacing: 20) {
                ForEach(0..<6, id: \.self) { index in
                    ContentCardPlaceholder(index: index)
                }
            }
        }
    }
}

struct LiveContentView: View {
    let categories: [LiveCategory]
    let streams: [String: [LiveStream]]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("Live TV")
                .font(.system(size: 24, weight: .light))
                .foregroundColor(.white)
                .tracking(1)
            
            ForEach(categories) { category in
                CategorySection(
                    title: category.category_name,
                    streamCount: streams[category.category_id]?.count ?? 0
                )
            }
        }
    }
}

struct MoviesContentView: View {
    let categories: [VodCategory]
    let streams: [String: [VodStream]]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("Film")
                .font(.system(size: 24, weight: .light))
                .foregroundColor(.white)
                .tracking(1)
            
            ForEach(categories) { category in
                CategorySection(
                    title: category.category_name,
                    streamCount: streams[category.category_id]?.count ?? 0
                )
            }
        }
    }
}

struct SeriesContentView: View {
    let categories: [SeriesCategory]
    let streams: [String: [SeriesStream]]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("Serie TV")
                .font(.system(size: 24, weight: .light))
                .foregroundColor(.white)
                .tracking(1)
            
            ForEach(categories) { category in
                CategorySection(
                    title: category.category_name,
                    streamCount: streams[category.category_id]?.count ?? 0
                )
            }
        }
    }
}

struct SearchContentView: View {
    let searchQuery: String
    @Binding var selectedFilter: SearchFilterType
    @Binding var selectedGenre: GenreFilter
    @ObservedObject var contentViewModel: ContentViewModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            // Filters
            HStack(spacing: 12) {
                Picker("Tipo", selection: $selectedFilter) {
                    ForEach(SearchFilterType.allCases, id: \.self) { filter in
                        Text(filter.rawValue).tag(filter)
                    }
                }
                .pickerStyle(.segmented)
                .frame(width: 200)
                
                Picker("Genere", selection: $selectedGenre) {
                    ForEach(GenreFilter.allCases, id: \.self) { genre in
                        Text(genre.rawValue).tag(genre)
                    }
                }
                .pickerStyle(.menu)
                .frame(width: 150)
            }
            
            // Results
            if searchQuery.isEmpty {
                VStack(spacing: 20) {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 48))
                        .foregroundColor(.gray)
                    
                    Text("Cerca film, serie TV o canali live")
                        .font(.system(size: 16, weight: .light))
                        .foregroundColor(.gray)
                }
                .frame(maxWidth: .infinity, maxHeight: 400)
            } else {
                Text("Risultati per \"\(searchQuery)\"")
                    .font(.system(size: 18, weight: .light))
                    .foregroundColor(.white)
                
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 200, maximum: 250))], spacing: 20) {
                    ForEach(0..<8, id: \.self) { index in
                        ContentCardPlaceholder(index: index)
                    }
                }
            }
        }
    }
}

struct CategorySection: View {
    let title: String
    let streamCount: Int
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(title)
                    .font(.system(size: 18, weight: .light))
                    .foregroundColor(.white)
                
                Text("\(streamCount)")
                    .font(.system(size: 12, weight: .light))
                    .foregroundColor(.gray)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.gray.opacity(0.2))
                    .cornerRadius(8)
                
                Spacer()
            }
            
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 200, maximum: 250))], spacing: 16) {
                ForEach(0..<min(streamCount, 6), id: \.self) { index in
                    ContentCardPlaceholder(index: index)
                }
            }
        }
    }
}

struct ContentCardPlaceholder: View {
    let index: Int
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            RoundedRectangle(cornerRadius: 8)
                .fill(
                    LinearGradient(
                        colors: [Color.gray.opacity(0.3), Color.gray.opacity(0.1)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .aspectRatio(2/3, contentMode: .fit)
                .overlay(
                    Image(systemName: "film")
                        .font(.system(size: 32))
                        .foregroundColor(.gray.opacity(0.5))
                )
            
            Text("Contenuto \(index + 1)")
                .font(.system(size: 13, weight: .light))
                .foregroundColor(.gray)
        }
    }
}

#Preview {
    MainView(authViewModel: AuthViewModel(), contentViewModel: ContentViewModel(authViewModel: AuthViewModel()))
        .environmentObject(AppState())
}
