//
//  SearchView.swift
//  LuxeTV
//
//  Barra di ricerca super ottimizzata con filtri avanzati
//

import SwiftUI

struct SearchView: View {
    @ObservedObject var viewModel: PlaylistViewModel
    @State private var searchText = ""
    @State private var isSearchFocused = false
    @State private var selectedFilter: SearchFilter = .all
    @State private var selectedGenre: ContentGenre?
    @State private var showFilters = false
    @State private var searchResults: SearchResult?
    @State private var isSearching = false
    
    private var filters: [SearchFilter] = [.all, .live, .movies, .series]
    
    var body: some View {
        VStack(spacing: 0) {
            // Search Header
            searchHeader
            
            // Filters Bar
            if !searchText.isEmpty || showFilters {
                filtersBar
                    .transition(.move(edge: .top).combined(with: .opacity))
            }
            
            // Results
            resultsContent
        }
        .onChange(of: searchText) { _, newValue in
            performSearch(newValue)
        }
    }
    
    // MARK: - Search Header
    
    private var searchHeader: some View {
        HStack(spacing: LuxeSpacing.md) {
            // Search Icon
            Image(systemName: "magnifyingglass")
                .foregroundColor(isSearchFocused ? .luxeGold : .textTertiary)
                .font(.title3)
                .frame(width: 24)
            
            // Search Field
            TextField("Cerca canali, film, serie...", text: $searchText)
                .font(LuxeTypography.title3)
                .foregroundColor(.textPrimary)
                .textFieldStyle(.plain)
                .focused($isSearchFocused)
                .onSubmit {
                    performSearch(searchText)
                }
            
            // Clear Button
            if !searchText.isEmpty {
                Button(action: {
                    withAnimation(.swift) {
                        searchText = ""
                        searchResults = nil
                        isSearchFocused = false
                    }
                }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.textTertiary)
                        .font(.title3)
                }
                .buttonStyle(.plain)
                .transition(.scale.combined(with: .opacity))
            }
            
            // Filter Toggle
            Button(action: {
                withAnimation(.smooth) {
                    showFilters.toggle()
                }
            }) {
                Image(systemName: showFilters ? "line.3.horizontal.decrease.circle.fill" : "line.3.horizontal.decrease.circle")
                    .foregroundColor(showFilters ? .luxeGold : .textSecondary)
                    .font(.title2)
            }
            .buttonStyle(.plain)
        }
        .padding(LuxeSpacing.lg)
        .background(Color.backgroundTertiary)
        .cornerRadius(LuxeRadius.lg)
        .padding(.horizontal, LuxeSpacing.xxl)
        .padding(.vertical, LuxeSpacing.lg)
    }
    
    // MARK: - Filters Bar
    
    private var filtersBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: LuxeSpacing.sm) {
                // Type Filters
                ForEach(filters) { filter in
                    FilterChip(
                        title: filter.title,
                        icon: filter.icon,
                        isSelected: selectedFilter == filter
                    ) {
                        withAnimation(.smooth) {
                            selectedFilter = filter
                            performSearch(searchText)
                        }
                    }
                }
                
                Divider()
                    .frame(height: 24)
                    .background(Color.textSecondary.opacity(0.2))
                
                // Genre Filters
                ForEach(ContentGenre.allCases.prefix(8)) { genre in
                    FilterChip(
                        title: genre.rawValue,
                        icon: genre.icon,
                        isSelected: selectedGenre == genre
                    ) {
                        withAnimation(.smooth) {
                            selectedGenre = selectedGenre == genre ? nil : genre
                            performSearch(searchText)
                        }
                    }
                }
            }
            .padding(.horizontal, LuxeSpacing.xxl)
            .padding(.vertical, LuxeSpacing.md)
        }
    }
    
    // MARK: - Results Content
    
    @ViewBuilder
    private var resultsContent: some View {
        Group {
            if isSearching {
                loadingView
            } else if let results = searchResults, !results.isEmpty {
                resultsView(results)
            } else if !searchText.isEmpty {
                emptyStateView
            } else {
                browseView
            }
        }
    }
    
    private var loadingView: some View {
        VStack(spacing: LuxeSpacing.md) {
            ProgressView()
                .progressViewStyle(CircularProgressViewStyle(tint: .luxeGold))
                .scaleEffect(1.5)
            
            Text("Ricerca in corso...")
                .font(LuxeTypography.body)
                .foregroundColor(.textTertiary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    private func resultsView(_ results: SearchResult) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: LuxeSpacing.xxl) {
                // Canali Live
                if !results.channels.isEmpty && (selectedFilter == .all || selectedFilter == .live) {
                    resultSection(title: "Canali", icon: "tv.fill", items: results.channels)
                }
                
                // Film
                if !results.movies.isEmpty && (selectedFilter == .all || selectedFilter == .movies) {
                    resultSection(title: "Film", icon: "film.fill", items: results.movies)
                }
                
                // Serie TV
                if !results.series.isEmpty && (selectedFilter == .all || selectedFilter == .series) {
                    resultSection(title: "Serie TV", icon: "tv.and.mediabox.fill", items: results.series)
                }
            }
            .padding(.horizontal, LuxeSpacing.xxl)
            .padding(.bottom, LuxeSpacing.xxl)
        }
    }
    
    private func resultSection(title: String, icon: String, items: [Channel]) -> some View {
        VStack(alignment: .leading, spacing: LuxeSpacing.md) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(.luxeGold)
                Text(title)
                    .font(LuxeTypography.title2)
                    .fontWeight(.medium)
                    .foregroundColor(.textPrimary)
                Spacer()
                Text("\(items.count)")
                    .font(LuxeTypography.caption)
                    .foregroundColor(.textTertiary)
                    .padding(.horizontal, LuxeSpacing.sm)
                    .padding(.vertical, 4)
                    .background(Color.backgroundTertiary)
                    .cornerRadius(LuxeRadius.sm)
            }
            
            LazyVGrid(
                columns: [GridItem(.adaptive(minimum: 180, maximum: 220), spacing: LuxeSpacing.lg)],
                spacing: LuxeSpacing.lg
            ) {
                ForEach(items) { channel in
                    SearchResultCard(channel: channel)
                        .onTapGesture {
                            viewModel.selectChannel(channel)
                        }
                }
            }
        }
    }
    
    private var emptyStateView: some View {
        VStack(spacing: LuxeSpacing.md) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 64))
                .foregroundColor(.textTertiary.opacity(0.5))
            
            Text("Nessun risultato")
                .font(LuxeTypography.title2)
                .foregroundColor(.textTertiary)
            
            Text("Prova a modificare i filtri o i termini di ricerca")
                .font(LuxeTypography.body)
                .foregroundColor(.textTertiary.opacity(0.7))
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(.top, LuxeSpacing.xxl * 3)
    }
    
    private var browseView: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: LuxeSpacing.xxl) {
                // Categorie in evidenza
                sectionWithSeeAll(title: "Categorie", icon: "square.grid.2x2.fill") {
                    categoriesGrid
                }
                
                // Generi popolari
                sectionWithSeeAll(title: "Generi", icon: "star.fill") {
                    genresGrid
                }
                
                // Canali recenti
                if !viewModel.allChannels.isEmpty {
                    sectionWithSeeAll(title: "Aggiunti di recente", icon: "clock.fill") {
                        recentChannels
                    }
                }
            }
            .padding(.horizontal, LuxeSpacing.xxl)
            .padding(.bottom, LuxeSpacing.xxl)
        }
    }
    
    private var categoriesGrid: some View {
        LazyVGrid(
            columns: [GridItem(.adaptive(minimum: 140, maximum: 160), spacing: LuxeSpacing.md)],
            spacing: LuxeSpacing.md
        ) {
            ForEach(viewModel.categories.prefix(8)) { category in
                CategoryCard(category: category)
                    .onTapGesture {
                        viewModel.selectCategory(category)
                    }
            }
        }
    }
    
    private var genresGrid: some View {
        LazyVGrid(
            columns: [GridItem(.adaptive(minimum: 120, maximum: 140), spacing: LuxeSpacing.sm)],
            spacing: LuxeSpacing.sm
        ) {
            ForEach(ContentGenre.allCases) { genre in
                GenreCard(genre: genre)
                    .onTapGesture {
                        withAnimation(.smooth) {
                            selectedGenre = genre
                            showFilters = true
                        }
                    }
            }
        }
    }
    
    private var recentChannels: some View {
        LazyVGrid(
            columns: [GridItem(.adaptive(minimum: 180, maximum: 220), spacing: LuxeSpacing.lg)],
            spacing: LuxeSpacing.lg
        ) {
            ForEach(viewModel.allChannels.prefix(12)) { channel in
                SearchResultCard(channel: channel)
                    .onTapGesture {
                        viewModel.selectChannel(channel)
                    }
            }
        }
    }
    
    private func sectionWithSeeAll<Content: View>(
        title: String,
        icon: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: LuxeSpacing.md) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(.luxeGold)
                Text(title)
                    .font(LuxeTypography.title2)
                    .fontWeight(.medium)
                    .foregroundColor(.textPrimary)
                Spacer()
            }
            
            content()
        }
    }
    
    // MARK: - Search Logic
    
    private func performSearch(_ query: String) {
        guard !query.isEmpty else {
            searchResults = nil
            return
        }
        
        isSearching = true
        
        // Simula delay per UX (in produzione usa debounce)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            let channels = viewModel.allChannels.filter { channel in
                let matchesQuery = channel.name.localizedCaseInsensitiveContains(query)
                let matchesFilter = selectedFilter.matches(channel)
                let matchesGenre = selectedGenre == nil || channel.metadata?.genres.contains(selectedGenre!) == true
                
                return matchesQuery && matchesFilter && matchesGenre
            }
            
            let movies = channels.filter { $0.streamType == .movie }
            let series = channels.filter { $0.streamType == .series }
            let live = channels.filter { $0.streamType == .live }
            
            withAnimation(.smooth) {
                searchResults = SearchResult(
                    channels: live,
                    movies: movies,
                    series: series,
                    categories: []
                )
                isSearching = false
            }
        }
    }
}

// MARK: - Supporting Types

enum SearchFilter: Identifiable {
    case all, live, movies, series
    
    var id: Int {
        switch self {
        case .all: return 0
        case .live: return 1
        case .movies: return 2
        case .series: return 3
        }
    }
    
    var title: String {
        switch self {
        case .all: return "Tutti"
        case .live: return "Live TV"
        case .movies: return "Film"
        case .series: return "Serie"
        }
    }
    
    var icon: String {
        switch self {
        case .all: return "apps"
        case .live: return "broadcast"
        case .movies: return "film"
        case .series: return "tv.and.mediabox"
        }
    }
    
    func matches(_ channel: Channel) -> Bool {
        switch self {
        case .all: return true
        case .live: return channel.streamType == .live
        case .movies: return channel.streamType == .movie
        case .series: return channel.streamType == .series
        }
    }
}

// MARK: - Filter Chip

struct FilterChip: View {
    let title: String
    let icon: String
    let isSelected: Bool
    let action: () -> Void
    
    @State private var isHovering = false
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: LuxeSpacing.xs) {
                Image(systemName: icon)
                    .font(.caption)
                Text(title)
                    .font(LuxeTypography.caption)
            }
            .padding(.horizontal, LuxeSpacing.md)
            .padding(.vertical, LuxeSpacing.sm)
            .background(isSelected ? Color.luxeGold : Color.backgroundTertiary)
            .foregroundColor(isSelected ? .luxeBlack : .textSecondary)
            .cornerRadius(LuxeRadius.lg)
        }
        .buttonStyle(.plain)
        .onHover { hovering in
            withAnimation(.swift) {
                isHovering = hovering
            }
        }
        .scaleEffect(isHovering ? 1.05 : 1.0)
    }
}

// MARK: - Result Card

struct SearchResultCard: View {
    let channel: Channel
    
    @State private var isHovering = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: LuxeSpacing.sm) {
            // Thumbnail
            ZStack {
                Rectangle()
                    .fill(
                        LinearGradient(
                            colors: [.backgroundTertiary, .backgroundSecondary],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .aspectRatio(2/3, contentMode: .fit)
                    .cornerRadius(LuxeRadius.md)
                
                if let posterURL = channel.metadata?.posterURL ?? channel.logoURL ?? channel.streamIcon {
                    AsyncImage(url: posterURL) { phase in
                        switch phase {
                        case .empty:
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: .luxeGold))
                        case .success(let image):
                            image
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                                .frame(maxWidth: .infinity, maxHeight: .infinity)
                        case .failure:
                            fallbackIcon
                        @unknown default:
                            EmptyView()
                        }
                    }
                } else {
                    fallbackIcon
                }
                
                // Rating Badge
                if let rating = channel.metadata?.rating {
                    VStack {
                        HStack(spacing: 2) {
                            Image(systemName: "star.fill")
                                .font(.caption2)
                            Text(String(format: "%.1f", rating))
                                .font(LuxeTypography.caption2)
                        }
                        .foregroundColor(.luxeBlack)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 3)
                        .background(Color.luxeGold)
                        .cornerRadius(LuxeRadius.sm)
                    }
                    .padding(LuxeSpacing.sm)
                    .frame(maxWidth: .infinity, alignment: .topTrailing)
                }
            }
            .overlay(
                RoundedRectangle(cornerRadius: LuxeRadius.md)
                    .stroke(isHovering ? Color.luxeGold : Color.clear, lineWidth: 2)
            )
            .shadow(color: isHovering ? .black.opacity(0.3) : .clear, radius: 8, y: 4)
            
            // Title
            Text(channel.metadata?.title ?? channel.name)
                .font(LuxeTypography.subheadline)
                .foregroundColor(.textPrimary)
                .lineLimit(2)
            
            // Metadata
            HStack(spacing: LuxeSpacing.sm) {
                if let year = channel.metadata?.releaseYear {
                    Text("\(year)")
                        .font(LuxeTypography.caption2)
                        .foregroundColor(.textTertiary)
                }
                
                if let runtime = channel.metadata?.runtimeDisplay, !runtime.isEmpty {
                    Text("•")
                        .font(LuxeTypography.caption2)
                        .foregroundColor(.textTertiary)
                    Text(runtime)
                        .font(LuxeTypography.caption2)
                        .foregroundColor(.textTertiary)
                }
                
                if let genres = channel.metadata?.genres.first {
                    Text("•")
                        .font(LuxeTypography.caption2)
                        .foregroundColor(.textTertiary)
                    Text(genres.rawValue)
                        .font(LuxeTypography.caption2)
                        .foregroundColor(.luxeGold)
                }
            }
        }
        .onHover { hovering in
            withAnimation(.smooth) {
                isHovering = hovering
            }
        }
    }
    
    private var fallbackIcon: some View {
        Image(systemName: channel.streamType == .movie ? "film.fill" : "tv.fill")
            .font(.largeTitle)
            .foregroundColor(.textTertiary.opacity(0.5))
    }
}

// MARK: - Category Card

struct CategoryCard: View {
    let category: Category
    
    @State private var isHovering = false
    
    var body: some View {
        VStack(spacing: LuxeSpacing.sm) {
            ZStack {
                Rectangle()
                    .fill(Color.backgroundTertiary)
                    .aspectRatio(1, contentMode: .fit)
                    .cornerRadius(LuxeRadius.md)
                
                Image(systemName: category.icon)
                    .font(.system(size: 32))
                    .foregroundColor(.luxeGold)
            }
            .overlay(
                RoundedRectangle(cornerRadius: LuxeRadius.md)
                    .stroke(isHovering ? Color.luxeGold : Color.clear, lineWidth: 2)
            )
            
            Text(category.name)
                .font(LuxeTypography.caption)
                .foregroundColor(.textPrimary)
                .lineLimit(1)
            
            Text("\(category.channelCount) canali")
                .font(LuxeTypography.caption2)
                .foregroundColor(.textTertiary)
        }
        .onHover { hovering in
            withAnimation(.smooth) {
                isHovering = hovering
            }
        }
    }
}

// MARK: - Genre Card

struct GenreCard: View {
    let genre: ContentGenre
    
    @State private var isHovering = false
    
    var body: some View {
        VStack(spacing: LuxeSpacing.xs) {
            Image(systemName: genre.icon)
                .font(.title2)
                .foregroundColor(.luxeGold)
            
            Text(genre.rawValue)
                .font(LuxeTypography.caption2)
                .foregroundColor(.textSecondary)
                .multilineTextAlignment(.center)
        }
        .padding(.vertical, LuxeSpacing.md)
        .padding(.horizontal, LuxeSpacing.sm)
        .background(isHovering ? Color.backgroundTertiary : Color.clear)
        .cornerRadius(LuxeRadius.md)
        .onHover { hovering in
            withAnimation(.smooth) {
                isHovering = hovering
            }
        }
    }
}

#Preview {
    SearchView(viewModel: PlaylistViewModel())
}
