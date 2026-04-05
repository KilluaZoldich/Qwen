//
//  Models.swift
//  LuxeTV
//
//  Modelli dati per IPTV, Utenti e Metadata
//

import Foundation

// MARK: - User Credentials
struct UserCredentials: Codable, Equatable {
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
}

// MARK: - Xtream Codes API Response
struct XtreamAuthResponse: Codable {
    let user_info: XtreamUserInfo?
    let server_info: XtreamServerInfo?
    
    enum CodingKeys: String, CodingKey {
        case user_info
        case server_info
    }
}

struct XtreamUserInfo: Codable {
    let auth: Int
    let status: String?
    let exp_date: String?
    let is_trial: String?
    let active_cons: String?
    let created_at: String?
    let max_connections: String?
    let username: String?
    let password: String?
    
    enum CodingKeys: String, CodingKey {
        case auth
        case status
        case exp_date
        case is_trial
        case active_cons
        case created_at
        case max_connections
        case username
        case password
    }
}

struct XtreamServerInfo: Codable {
    let url: String?
    let port: String?
    let https_port: String?
    let server_protocol: String?
    let rtmp_port: String?
    let timezone: String?
    let timestamp_now: Int?
    
    enum CodingKeys: String, CodingKey {
        case url
        case port
        case https_port
        case server_protocol
        case rtmp_port
        case timezone
        case timestamp_now
    }
}

// MARK: - Live Stream Categories
struct LiveCategory: Codable, Identifiable, Hashable {
    let category_id: String
    let category_name: String
    
    var id: String { category_id }
    
    enum CodingKeys: String, CodingKey {
        case category_id
        case category_name
    }
}

// MARK: - Live Streams
struct LiveStream: Codable, Identifiable, Hashable {
    let num: Int
    let name: String
    let stream_type: String
    let stream_id: Int
    let stream_icon: String?
    let epg_channel_id: String?
    let added: String?
    let category_id: String
    let custom_sid: String?
    let tv_archive: Int?
    let direct_source: String?
    let tv_archive_duration: Int?
    
    var id: Int { stream_id }
    
    enum CodingKeys: String, CodingKey {
        case num
        case name
        case stream_type
        case stream_id
        case stream_icon
        case epg_channel_id
        case added
        case category_id
        case custom_sid
        case tv_archive
        case direct_source
        case tv_archive_duration
    }
}

// MARK: - VOD (Video on Demand)
struct VodCategory: Codable, Identifiable, Hashable {
    let category_id: String
    let category_name: String
    
    var id: String { category_id }
    
    enum CodingKeys: String, CodingKey {
        case category_id
        case category_name
    }
}

struct VodStream: Codable, Identifiable, Hashable {
    let num: Int
    let name: String
    let stream_type: String
    let stream_id: Int
    let stream_icon: String?
    let rating: String?
    let rating_5based: Double?
    let added: String?
    let category_id: String
    let container_extension: String?
    let custom_sid: String?
    let direct_source: String?
    
    var id: Int { stream_id }
    
    enum CodingKeys: String, CodingKey {
        case num
        case name
        case stream_type
        case stream_id
        case stream_icon
        case rating
        case rating_5based
        case added
        case category_id
        case container_extension
        case custom_sid
        case direct_source
    }
}

// MARK: - Series
struct SeriesCategory: Codable, Identifiable, Hashable {
    let category_id: String
    let category_name: String
    
    var id: String { category_id }
    
    enum CodingKeys: String, CodingKey {
        case category_id
        case category_name
    }
}

struct SeriesStream: Codable, Identifiable, Hashable {
    let num: Int
    let name: String
    let series_id: Int
    let cover: String?
    let plot: String?
    let cast: String?
    let director: String?
    let genre: String?
    let releaseDate: String?
    let last_modified: String?
    let rating: String?
    let rating_5based: Double?
    let backdrop_path: [String]?
    let youtube_trailer: String?
    let episode_run_time: String?
    let category_id: String
    
    var id: Int { series_id }
    
    enum CodingKeys: String, CodingKey {
        case num
        case name
        case series_id
        case cover
        case plot
        case cast
        case director
        case genre
        case releaseDate
        case last_modified
        case rating
        case rating_5based
        case backdrop_path
        case youtube_trailer
        case episode_run_time
        case category_id
    }
}

// MARK: - EPG (Electronic Program Guide)
struct EPGProgram: Codable, Identifiable {
    let id: String
    let title: String
    let description: String?
    let start: String
    let end: String
    let channelId: String
    let icon: String?
    let category: String?
    let rating: String?
    
    enum CodingKeys: String, CodingKey {
        case id
        case title
        case description
        case start
        case end
        case channelId
        case icon
        case category
        case rating
    }
}

// MARK: - TMDB Metadata
struct TMDbMovie: Codable {
    let id: Int
    let title: String?
    let overview: String?
    let poster_path: String?
    let backdrop_path: String?
    let vote_average: Double?
    let vote_count: Int?
    let release_date: String?
    let genre_ids: [Int]?
    let popularity: Double?
}

struct TMDbTV: Codable {
    let id: Int
    let name: String?
    let overview: String?
    let poster_path: String?
    let backdrop_path: String?
    let vote_average: Double?
    let vote_count: Int?
    let first_air_date: String?
    let genre_ids: [Int]?
    let popularity: Double?
}

struct TMDbSearchResult: Codable {
    let results: [TMDbItem]
    let total_pages: Int
    let total_results: Int
    
    enum CodingKeys: String, CodingKey {
        case results
        case total_pages
        case total_results
    }
}

enum TMDbItem: Codable {
    case movie(TMDbMovie)
    case tv(TMDbTV)
    
    private enum CodingKeys: String, CodingKey {
        case media_type
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let mediaType = try container.decode(String.self, forKey: .media_type)
        
        if mediaType == "movie" {
            let movie = try TMDbMovie(from: decoder)
            self = .movie(movie)
        } else {
            let tv = try TMDbTV(from: decoder)
            self = .tv(tv)
        }
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        switch self {
        case .movie:
            try container.encode("movie", forKey: .media_type)
        case .tv:
            try container.encode("tv", forKey: .media_type)
        }
    }
    
    var title: String? {
        switch self {
        case .movie(let m): return m.title
        case .tv(let t): return t.name
        }
    }
    
    var overview: String? {
        switch self {
        case .movie(let m): return m.overview
        case .tv(let t): return t.overview
        }
    }
    
    var posterPath: String? {
        switch self {
        case .movie(let m): return m.poster_path
        case .tv(let t): return t.poster_path
        }
    }
    
    var backdropPath: String? {
        switch self {
        case .movie(let m): return m.backdrop_path
        case .tv(let t): return t.backdrop_path
        }
    }
    
    var voteAverage: Double? {
        switch self {
        case .movie(let m): return m.vote_average
        case .tv(let t): return t.vote_average
        }
    }
    
    var releaseDate: String? {
        switch self {
        case .movie(let m): return m.release_date
        case .tv(let t): return t.first_air_date
        }
    }
}

// MARK: - Enhanced Content with Metadata
struct EnhancedContent: Identifiable, Hashable {
    let id: Int
    let originalName: String
    let displayName: String
    let description: String?
    let posterURL: String?
    let backdropURL: String?
    let rating: Double?
    let releaseYear: String?
    let genres: [String]
    let cast: [String]
    let director: String?
    let streamURL: String
    let contentType: ContentType
    let categoryId: String
    
    enum ContentType: String, Hashable {
        case live
        case movie
        case series
    }
    
    var id: Int { id }
    
    init(from live: LiveStream, serverURL: String, metadata: TMDbItem? = nil) {
        self.id = live.stream_id
        self.originalName = live.name
        self.displayName = metadata?.title ?? live.name
        self.description = metadata?.overview
        self.posterURL = metadata?.posterPath != nil ? "https://image.tmdb.org/t/p/w500\(metadata!.posterPath!)" : live.stream_icon
        self.backdropURL = metadata?.backdropPath != nil ? "https://image.tmdb.org/t/p/original\(metadata!.backdropPath!)" : nil
        self.rating = metadata?.voteAverage
        self.releaseYear = metadata?.releaseDate.map { String($0.prefix(4)) }
        self.genres = [] // Will be populated from category
        self.cast = []
        self.director = nil
        self.streamURL = "\(serverURL)/live/\(username)/\(password)/\(live.stream_id).m3u8" // Placeholder
        self.contentType = .live
        self.categoryId = live.category_id
    }
    
    init(from vod: VodStream, serverURL: String, username: String, password: String, metadata: TMDbItem? = nil) {
        self.id = vod.stream_id
        self.originalName = vod.name
        self.displayName = metadata?.title ?? vod.name
        self.description = metadata?.overview
        self.posterURL = metadata?.posterPath != nil ? "https://image.tmdb.org/t/p/w500\(metadata!.posterPath!)" : vod.stream_icon
        self.backdropURL = metadata?.backdropPath != nil ? "https://image.tmdb.org/t/p/original\(metadata!.backdropPath!)" : nil
        self.rating = metadata?.voteAverage ?? (vod.rating_5based ?? 0.0) * 2
        self.releaseYear = metadata?.releaseDate.map { String($0.prefix(4)) }
        self.genres = []
        self.cast = []
        self.director = nil
        self.streamURL = "\(serverURL)/movie/\(username)/\(password)/\(vod.stream_id).\(vod.container_extension ?? "mp4")"
        self.contentType = .movie
        self.categoryId = vod.category_id
    }
    
    init(from series: SeriesStream, serverURL: String, username: String, password: String, metadata: TMDbItem? = nil) {
        self.id = series.series_id
        self.originalName = series.name
        self.displayName = metadata?.title ?? series.name
        self.description = metadata?.overview ?? series.plot
        self.posterURL = metadata?.posterPath != nil ? "https://image.tmdb.org/t/p/w500\(metadata!.posterPath!)" : series.cover
        self.backdropURL = (metadata?.backdropPath ?? series.backdrop_path?.first).map { "https://image.tmdb.org/t/p/original\($0)" }
        self.rating = metadata?.voteAverage ?? (series.rating_5based ?? 0.0) * 2
        self.releaseYear = metadata?.releaseDate ?? series.releaseDate
        self.genres = series.genre.components(separatedBy: ",").map { $0.trimmingCharacters(in: .whitespaces) }
        self.cast = series.cast?.components(separatedBy: ",").map { $0.trimmingCharacters(in: .whitespaces) } ?? []
        self.director = series.director
        self.streamURL = "\(serverURL)/series/\(username)/\(password)/\(series.series_id).m3u8"
        self.contentType = .series
        self.categoryId = series.category_id
    }
}

// MARK: - Search Filter
enum SearchFilterType: String, CaseIterable {
    case all = "Tutti"
    case live = "Live TV"
    case movies = "Film"
    case series = "Serie TV"
}

enum GenreFilter: String, CaseIterable {
    case all = "Tutti"
    case action = "Azione"
    case adventure = "Avventura"
    case animation = "Animazione"
    case comedy = "Commedia"
    case crime = "Crime"
    case documentary = "Documentario"
    case drama = "Drammatico"
    case family = "Famiglia"
    case fantasy = "Fantasy"
    case history = "Storia"
    case horror = "Horror"
    case music = "Musica"
    case mystery = "Mistero"
    case romance = "Romantico"
    case scifi = "Fantascienza"
    case thriller = "Thriller"
    case war = "Guerra"
    case western = "Western"
}
