//
//  Models.swift
//  LuxeTV
//
//  Core data models for IPTV content
//

import Foundation

// MARK: - Authentication Models

/// Credenziali per login Xtream Codes
struct XCAredentials: Codable, Equatable {
    var serverURL: String
    var username: String
    var password: String
    var rememberMe: Bool
    
    init(serverURL: String = "", username: String = "", password: String = "", rememberMe: Bool = false) {
        self.serverURL = serverURL
        self.username = username
        self.password = password
        self.rememberMe = rememberMe
    }
    
    var isValid: Bool {
        !serverURL.isEmpty && !username.isEmpty && !password.isEmpty
    }
    
    var formattedURL: String {
        var url = serverURL
        if !url.hasPrefix("http://") && !url.hasPrefix("https://") {
            url = "http://" + url
        }
        if url.hasSuffix("/") {
            url.removeLast()
        }
        return url
    }
}

/// Risposta di autenticazione Xtream Codes
struct XCAuthResponse: Codable {
    let user_info: XCUserInfo?
    let server_info: XCServerInfo?
    
    struct XCUserInfo: Codable {
        let username: String
        let password: String
        let message: String?
        let auth: Int
        let status: String?
        let exp_date: String?
        let is_trial: String?
        let active_cons: String?
        let created_at: String?
        let max_connections: String?
    }
    
    struct XCServerInfo: Codable {
        let url: String
        let port: String
        let https_port: String
        let server_protocol: String
        let rtmp_port: String
        let timezone: String
        let timestamp_now: Int
        let time_now: String
    }
    
    var isAuthenticated: Bool {
        user_info?.auth == 1 || user_info?.status == "Active"
    }
}

// MARK: - Content Models

/// Genere cinematografico per classificazione contenuti
enum ContentGenre: String, CaseIterable, Identifiable {
    case action = "Action"
    case comedy = "Comedy"
    case drama = "Drama"
    case horror = "Horror"
    case thriller = "Thriller"
    case romance = "Romance"
    case sciFi = "Sci-Fi"
    case documentary = "Documentary"
    case animation = "Animation"
    case crime = "Crime"
    case family = "Family"
    case fantasy = "Fantasy"
    case mystery = "Mystery"
    case adventure = "Adventure"
    case sport = "Sport"
    case news = "News"
    case music = "Music"
    case other = "Other"
    
    var id: String { rawValue }
    
    var icon: String {
        switch self {
        case .action: return "bolt.fill"
        case .comedy: return "face.smiling"
        case .drama: return "theatermasks"
        case .horror: return "moon.stars.fill"
        case .thriller: return "eye.fill"
        case .romance: return "heart.fill"
        case .sciFi: return "rocket.fill"
        case .documentary: return "film.stack"
        case .animation: return "sparkles"
        case .crime: return "hand.raised.fill"
        case .family: return "person.3.fill"
        case .fantasy: return "wand.and.stars"
        case .mystery: return "questionmark.circle.fill"
        case .adventure: return "map.fill"
        case .sport: return "soccerball"
        case .news: return "newspaper.fill"
        case .music: return "music.note"
        case .other: return "tv.fill"
        }
    }
}

/// Metadata dettagliati da fonti esterne (IMDb, TMDB, ecc.)
struct ContentMetadata: Identifiable, Codable, Hashable {
    let id: String
    let title: String
    let originalTitle: String?
    let overview: String?
    let releaseYear: Int?
    let rating: Double?
    let voteCount: Int?
    let runtime: Int? // in minuti
    let genres: [ContentGenre]
    let directors: [String]
    let cast: [String]
    let posterURL: URL?
    let backdropURL: URL?
    let trailerURL: URL?
    let imdbID: String?
    let tmdbID: Int?
    let language: String?
    let country: String?
    let seasons: Int? // per serie TV
    let episodes: Int? // per serie TV
    
    var ratingDisplay: String {
        guard let rating = rating else { return "N/A" }
        return String(format: "%.1f", rating)
    }
    
    var yearDisplay: String {
        guard let year = releaseYear else { return "" }
        return "\(year)"
    }
    
    var runtimeDisplay: String {
        guard let runtime = runtime else { return "" }
        let hours = runtime / 60
        let minutes = runtime % 60
        if hours > 0 {
            return "\(hours)h \(minutes)m"
        }
        return "\(minutes)m"
    }
    
    var genreList: String {
        genres.map { $0.rawValue }.joined(separator: ", ")
    }
}

/// Represents a single channel/stream
struct Channel: Identifiable, Hashable {
    let id: String
    let name: String
    let logoURL: URL?
    let streamURL: URL
    let groupTitle: String?
    let epgChannelId: String?
    let category: String?
    let streamType: StreamType
    let streamIcon: URL?
    let rating: String?
    let added: String?
    let isAdult: Bool
    let containerExtension: String?
    let directSource: Bool
    let metadata: ContentMetadata?
    
    init(id: String = UUID().uuidString, 
         name: String, 
         logoURL: URL? = nil, 
         streamURL: URL, 
         groupTitle: String? = nil,
         epgChannelId: String? = nil,
         category: String? = nil,
         streamType: StreamType = .live,
         streamIcon: URL? = nil,
         rating: String? = nil,
         added: String? = nil,
         isAdult: Bool = false,
         containerExtension: String? = nil,
         directSource: Bool = false,
         metadata: ContentMetadata? = nil) {
        self.id = id
        self.name = name
        self.logoURL = logoURL
        self.streamURL = streamURL
        self.groupTitle = groupTitle
        self.epgChannelId = epgChannelId
        self.category = category ?? groupTitle
        self.streamType = streamType
        self.streamIcon = streamIcon
        self.rating = rating
        self.added = added
        self.isAdult = isAdult
        self.containerExtension = containerExtension
        self.directSource = directSource
        self.metadata = metadata
    }
    
    var displayGroup: String {
        category ?? groupTitle ?? "Generale"
    }
}

/// Tipo di stream
enum StreamType: String, Codable {
    case live = "live"
    case movie = "movie"
    case series = "series"
}

/// Categoria avanzata con sottogeneri
struct Category: Identifiable, Hashable {
    let id: String
    let name: String
    let channels: [Channel]
    let subCategories: [SubCategory]
    let genre: ContentGenre?
    let icon: String
    
    init(id: String = UUID().uuidString, 
         name: String, 
         channels: [Channel] = [],
         subCategories: [SubCategory] = [],
         genre: ContentGenre? = nil,
         icon: String = "tv.fill") {
        self.id = id
        self.name = name
        self.channels = channels
        self.subCategories = subCategories
        self.genre = genre
        self.icon = icon
    }
    
    var channelCount: Int {
        channels.count
    }
    
    var hasSubCategories: Bool {
        !subCategories.isEmpty
    }
}

/// Sottocategoria per organizzazione avanzata
struct SubCategory: Identifiable, Hashable {
    let id: String
    let name: String
    let channels: [Channel]
    
    init(id: String = UUID().uuidString, name: String, channels: [Channel] = []) {
        self.id = id
        self.name = name
        self.channels = channels
    }
}

/// Represents an IPTV playlist (M3U/M3U8)
struct Playlist: Identifiable {
    let id: String
    let name: String
    let sourceURL: URL?
    let categories: [Category]
    let allChannels: [Channel]
    let createdAt: Date
    let credentials: XCAredentials?
    let totalMovies: Int
    let totalSeries: Int
    let totalLiveChannels: Int
    
    init(id: String = UUID().uuidString,
         name: String,
         sourceURL: URL? = nil,
         categories: [Category] = [],
         allChannels: [Channel] = [],
         credentials: XCAredentials? = nil) {
        self.id = id
        self.name = name
        self.sourceURL = sourceURL
        self.categories = categories
        self.allChannels = allChannels
        self.createdAt = Date()
        self.credentials = credentials
        
        self.totalMovies = allChannels.filter { $0.streamType == .movie }.count
        self.totalSeries = allChannels.filter { $0.streamType == .series }.count
        self.totalLiveChannels = allChannels.filter { $0.streamType == .live }.count
    }
}

/// EPG Program information
struct Program: Identifiable {
    let id: String
    let title: String
    let description: String?
    let startTime: Date
    let endTime: Date
    let channelID: String
    let iconURL: URL?
    let season: Int?
    let episode: Int?
    
    var duration: TimeInterval {
        endTime.timeIntervalSince(startTime)
    }
    
    var progress: Double {
        let now = Date()
        guard now >= startTime && now <= endTime else { return 0 }
        return now.timeIntervalSince(startTime) / duration
    }
    
    var currentTimeFormatted: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        return formatter.string(from: startTime)
    }
    
    var endTimeFormatted: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        return formatter.string(from: endTime)
    }
}

/// Risultato ricerca avanzata
struct SearchResult {
    let channels: [Channel]
    let movies: [Channel]
    let series: [Channel]
    let categories: [Category]
    
    var totalResults: Int {
        channels.count + movies.count + series.count
    }
    
    var isEmpty: Bool {
        totalResults == 0 && categories.isEmpty
    }
}
