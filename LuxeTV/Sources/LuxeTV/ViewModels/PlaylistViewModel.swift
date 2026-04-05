//
//  PlaylistViewModel.swift
//  LuxeTV
//
//  ViewModel per gestione playlist, canali, login e ricerca
//

import Foundation
import SwiftUI

@MainActor
class PlaylistViewModel: ObservableObject {
    
    // MARK: - Published Properties
    
    @Published var currentPlaylist: Playlist?
    @Published var selectedCategory: Category?
    @Published var selectedChannel: Channel?
    @Published var isPlaying = false
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    @Published var searchQuery = ""
    @Published var filteredChannels: [Channel] = []
    
    @Published var isAuthenticated = false
    @Published var isLoggedInViewVisible = true
    
    // MARK: - Computed Properties
    
    var categories: [Category] {
        currentPlaylist?.categories ?? []
    }
    
    var allChannels: [Channel] {
        currentPlaylist?.allChannels ?? []
    }
    
    // Filtra canali in base alla ricerca
    var displayedChannels: [Channel] {
        guard !searchQuery.isEmpty else {
            return selectedCategory?.channels ?? allChannels
        }
        
        let channelsToFilter = selectedCategory?.channels ?? allChannels
        return channelsToFilter.filter { channel in
            channel.name.localizedCaseInsensitiveContains(searchQuery) ||
            (channel.metadata?.title.localizedCaseInsensitiveContains(searchQuery) ?? false)
        }
    }
    
    // Canali divisi per tipo
    var liveChannels: [Channel] {
        allChannels.filter { $0.streamType == .live }
    }
    
    var movies: [Channel] {
        allChannels.filter { $0.streamType == .movie }
    }
    
    var series: [Channel] {
        allChannels.filter { $0.streamType == .series }
    }
    
    // Categorie organizzate per genere
    var categoriesByGenre: [ContentGenre: [Category]] {
        Dictionary(grouping: categories) { category in
            category.genre ?? .other
        }
    }
    
    // MARK: - Public Methods
    
    // Carica playlist da URL
    func loadPlaylistFromURL(_ url: URL, name: String = "Imported Playlist") async {
        isLoading = true
        errorMessage = nil
        
        do {
            let (channels, categories) = try await M3UParser.parseFromURL(url)
            
            if channels.isEmpty {
                errorMessage = "Nessun canale trovato nella playlist"
                isLoading = false
                return
            }
            
            self.currentPlaylist = Playlist(
                name: name,
                sourceURL: url,
                categories: categories,
                allChannels: channels
            )
            
            // Seleziona la prima categoria se disponibile
            if let firstCategory = categories.first {
                selectedCategory = firstCategory
            }
            
            isLoading = false
        } catch {
            errorMessage = "Errore nel caricamento: \(error.localizedDescription)"
            isLoading = false
        }
    }
    
    // Carica playlist da file locale
    func loadPlaylistFromFile(url: URL, name: String) async {
        isLoading = true
        errorMessage = nil
        
        do {
            let (channels, categories) = try M3UParser.parseFromFile(url: url)
            
            if channels.isEmpty {
                errorMessage = "Nessun canale trovato nella playlist"
                isLoading = false
                return
            }
            
            self.currentPlaylist = Playlist(
                name: name,
                sourceURL: url,
                categories: categories,
                allChannels: channels
            )
            
            if let firstCategory = categories.first {
                selectedCategory = firstCategory
            }
            
            isLoading = false
        } catch {
            errorMessage = "Errore nel caricamento: \(error.localizedDescription)"
            isLoading = false
        }
    }
    
    // Carica playlist dopo login Xtream Codes
    func loadPlaylistAfterLogin(credentials: XCAredentials, authResponse: XCAuthResponse) async {
        isLoading = true
        
        // Qui si implementerebbe il fetch delle liste da Xtream Codes
        // Per ora creiamo una playlist demo
        await Task.detached(priority: .background) {
            // Simula caricamento
            try? await Task.sleep(nanoseconds: 1_000_000_000)
            
            await MainActor.run {
                self.loadDemoData()
                self.isAuthenticated = true
                self.isLoggedInViewVisible = false
                self.isLoading = false
            }
        }.value
    }
    
    // Logout
    func logout() async {
        let authService = AuthService.shared
        await authService.logout()
        
        withAnimation(.elegant) {
            isAuthenticated = false
            isLoggedInViewVisible = true
            currentPlaylist = nil
            selectedCategory = nil
            selectedChannel = nil
            searchQuery = ""
        }
    }
    
    // Seleziona una categoria
    func selectCategory(_ category: Category) {
        withAnimation(.smooth) {
            selectedCategory = category
            searchQuery = ""
        }
    }
    
    // Seleziona un canale
    func selectChannel(_ channel: Channel) {
        withAnimation(.smooth) {
            selectedChannel = channel
            isPlaying = true
        }
    }
    
    // Ferma riproduzione
    func stopPlayback() {
        withAnimation(.smooth) {
            isPlaying = false
            selectedChannel = nil
        }
    }
    
    // Arricchisci canali con metadata
    func enrichChannelsWithMetadata() async {
        guard let playlist = currentPlaylist else { return }
        
        isLoading = true
        
        let metadataService = MetadataService.shared
        let enrichedChannels = await metadataService.enrichChannels(playlist.allChannels)
        
        self.currentPlaylist = Playlist(
            id: playlist.id,
            name: playlist.name,
            sourceURL: playlist.sourceURL,
            categories: reorganizeCategories(with: enrichedChannels),
            allChannels: enrichedChannels,
            credentials: playlist.credentials
        )
        
        isLoading = false
    }
    
    // Cerca contenuti
    func search(query: String, filter: SearchFilter = .all, genre: ContentGenre? = nil) -> SearchResult {
        let channels = allChannels.filter { channel in
            let matchesQuery = query.isEmpty || 
                channel.name.localizedCaseInsensitiveContains(query) ||
                (channel.metadata?.title.localizedCaseInsensitiveContains(query) ?? false)
            
            let matchesFilter = filter.matches(channel)
            let matchesGenre = genre == nil || channel.metadata?.genres.contains(genre!) == true
            
            return matchesQuery && matchesFilter && matchesGenre
        }
        
        return SearchResult(
            channels: channels.filter { $0.streamType == .live },
            movies: channels.filter { $0.streamType == .movie },
            series: channels.filter { $0.streamType == .series },
            categories: categories.filter { $0.name.localizedCaseInsensitiveContains(query) }
        )
    }
    
    // MARK: - Private Methods
    
    private func reorganizeCategories(with channels: [Channel]) -> [Category] {
        // Raggruppa canali per categoria e aggiorna le categorie esistenti
        let channelsByGroup = Dictionary(grouping: channels) { $0.displayGroup }
        
        return channelsByGroup.map { groupName, groupChannels in
            Category(
                name: groupName,
                channels: groupChannels,
                genre: inferGenre(from: groupName)
            )
        }
        .sorted { $0.name < $1.name }
    }
    
    private func inferGenre(from groupName: String) -> ContentGenre {
        let lower = groupName.lowercased()
        
        if lower.contains("sport") { return .sport }
        if lower.contains("news") { return .news }
        if lower.contains("movie") || lower.contains("film") || lower.contains("cinema") { return .other }
        if lower.contains("kids") || lower.contains("bambini") { return .family }
        if lower.contains("music") { return .music }
        if lower.contains("doc") { return .documentary }
        
        return .other
    }
    
    // Carica dati demo per testing
    func loadDemoData() {
        let demoChannels = [
            Channel(name: "Rai 1 HD", logoURL: URL(string: "https://example.com/rai1.png"), streamURL: URL(string: "http://example.com/stream1.m3u8")!, groupTitle: "Italiani", streamType: .live),
            Channel(name: "Rai 2 HD", logoURL: URL(string: "https://example.com/rai2.png"), streamURL: URL(string: "http://example.com/stream2.m3u8")!, groupTitle: "Italiani", streamType: .live),
            Channel(name: "Mediaset Extra", logoURL: URL(string: "https://example.com/mediaset.png"), streamURL: URL(string: "http://example.com/stream3.m3u8")!, groupTitle: "Italiani", streamType: .live),
            Channel(name: "LA7", logoURL: URL(string: "https://example.com/la7.png"), streamURL: URL(string: "http://example.com/stream4.m3u8")!, groupTitle: "Italiani", streamType: .live),
            Channel(name: "Sky Sport", logoURL: URL(string: "https://example.com/skysport.png"), streamURL: URL(string: "http://example.com/stream5.m3u8")!, groupTitle: "Sport", streamType: .live),
            Channel(name: "Eurosport", logoURL: URL(string: "https://example.com/eurosport.png"), streamURL: URL(string: "http://example.com/stream6.m3u8")!, groupTitle: "Sport", streamType: .live),
            Channel(name: "Discovery", logoURL: URL(string: "https://example.com/discovery.png"), streamURL: URL(string: "http://example.com/stream7.m3u8")!, groupTitle: "Documentari", streamType: .live),
            Channel(name: "National Geographic", logoURL: URL(string: "https://example.com/natgeo.png"), streamURL: URL(string: "http://example.com/stream8.m3u8")!, groupTitle: "Documentari", streamType: .live),
            
            // Film demo con metadata
            Channel(
                name: "The Matrix (1999)",
                streamURL: URL(string: "http://example.com/matrix.m3u8")!,
                groupTitle: "Film Action",
                streamType: .movie,
                metadata: ContentMetadata(
                    id: "matrix",
                    title: "The Matrix",
                    originalTitle: "The Matrix",
                    overview: "Un hacker scopre la verità sulla realtà.",
                    releaseYear: 1999,
                    rating: 8.7,
                    voteCount: 15000,
                    runtime: 136,
                    genres: [.action, .sciFi],
                    directors: ["Lana Wachowski", "Lilly Wachowski"],
                    cast: ["Keanu Reeves", "Laurence Fishburne", "Carrie-Anne Moss"],
                    posterURL: URL(string: "https://image.tmdb.org/t/p/w500/matrix.jpg"),
                    backdropURL: nil,
                    trailerURL: nil,
                    imdbID: "tt0133093",
                    tmdbID: 603,
                    language: "en",
                    country: "US",
                    seasons: nil,
                    episodes: nil
                )
            ),
            Channel(
                name: "Inception (2010)",
                streamURL: URL(string: "http://example.com/inception.m3u8")!,
                groupTitle: "Film Thriller",
                streamType: .movie,
                metadata: ContentMetadata(
                    id: "inception",
                    title: "Inception",
                    originalTitle: "Inception",
                    overview: "Un ladro che ruba segreti attraverso i sogni.",
                    releaseYear: 2010,
                    rating: 8.8,
                    voteCount: 18000,
                    runtime: 148,
                    genres: [.action, .thriller, .sciFi],
                    directors: ["Christopher Nolan"],
                    cast: ["Leonardo DiCaprio", "Joseph Gordon-Levitt", "Ellen Page"],
                    posterURL: URL(string: "https://image.tmdb.org/t/p/w500/inception.jpg"),
                    backdropURL: nil,
                    trailerURL: nil,
                    imdbID: "tt1375666",
                    tmdbID: 27205,
                    language: "en",
                    country: "US",
                    seasons: nil,
                    episodes: nil
                )
            )
        ]
        
        let italianCategory = Category(name: "Italiani", channels: demoChannels.filter { $0.groupTitle == "Italiani" })
        let sportCategory = Category(name: "Sport", channels: demoChannels.filter { $0.groupTitle == "Sport" })
        let docsCategory = Category(name: "Documentari", channels: demoChannels.filter { $0.groupTitle == "Documentari" })
        let moviesCategory = Category(name: "Film", channels: demoChannels.filter { $0.streamType == .movie })
        
        self.currentPlaylist = Playlist(
            name: "Demo Playlist",
            categories: [italianCategory, sportCategory, docsCategory, moviesCategory],
            allChannels: demoChannels
        )
        
        selectedCategory = italianCategory
        isLoggedInViewVisible = false
    }
}
