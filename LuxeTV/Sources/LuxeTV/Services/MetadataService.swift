//
//  MetadataService.swift
//  LuxeTV
//
//  Servizio per recuperare metadata da fonti esterne (IMDb, TMDB)
//

import Foundation

/// Servizio per recuperare metadata cinematografici da API esterne
actor MetadataService {
    
    static let shared = MetadataService()
    
    private let sessionManager: URLSession
    private var tmdbAPIKey: String?
    
    // Cache locale per evitare richieste duplicate
    private var metadataCache: [String: ContentMetadata] = [:]
    private let cacheQueue = DispatchQueue(label: "com.luxetv.metadata.cache")
    
    init() {
        let config = URLSessionConfiguration.default
        config.requestCachePolicy = .returnCacheDataElseLoad
        config.urlCache = URLCache(memoryCapacity: 50_000_000, diskCapacity: 100_000_000)
        self.sessionManager = URLSession(configuration: config)
        
        // Carica API key da environment o configurazione
        self.tmdbAPIKey = ProcessInfo.processInfo.environment["TMDB_API_KEY"]
    }
    
    // MARK: - Public Methods
    
    /// Cerca metadata per un titolo
    func searchMetadata(for title: String, year: Int? = nil, type: MediaType = .movie) async -> [ContentMetadata] {
        // Controlla cache prima
        let cacheKey = "\(title)_\(year ?? 0)_\(type.rawValue)"
        if let cached = getCachedMetadata(for: cacheKey) {
            return [cached]
        }
        
        do {
            switch type {
            case .movie:
                return try await searchTMDBMovies(query: title, year: year)
            case .series:
                return try await searchTMDBSeries(query: title, year: year)
            }
        } catch {
            print("Errore ricerca metadata: \(error)")
            return []
        }
    }
    
    /// Ottieni metadata dettagliati per ID TMDB
    func getMetadata(tmdbID: Int, type: MediaType = .movie) async -> ContentMetadata? {
        let cacheKey = "tmdb_\(tmdbID)_\(type.rawValue)"
        
        if let cached = getCachedMetadata(for: cacheKey) {
            return cached
        }
        
        do {
            switch type {
            case .movie:
                return try await fetchTMDBMovieDetails(id: tmdbID)
            case .series:
                return try await fetchTMDBSeriesDetails(id: tmdbID)
            }
        } catch {
            print("Errore fetch metadata: \(error)")
            return nil
        }
    }
    
    /// Arricchisci un canale con metadata
    func enrichChannel(_ channel: Channel) async -> Channel {
        guard channel.metadata == nil else {
            return channel
        }
        
        // Estrai anno dal nome se presente
        let year = extractYear(from: channel.name)
        let cleanTitle = removeYear(from: channel.name)
        
        let type: MediaType = channel.streamType == .series ? .series : .movie
        
        let results = await searchMetadata(for: cleanTitle, year: year, type: type)
        
        if let bestMatch = results.first {
            cacheMetadata(bestMatch, key: "\(channel.id)_metadata")
            
            return Channel(
                id: channel.id,
                name: channel.name,
                logoURL: channel.logoURL,
                streamURL: channel.streamURL,
                groupTitle: channel.groupTitle,
                epgChannelId: channel.epgChannelId,
                category: channel.category,
                streamType: channel.streamType,
                streamIcon: channel.streamIcon,
                rating: channel.rating,
                added: channel.added,
                isAdult: channel.isAdult,
                containerExtension: channel.containerExtension,
                directSource: channel.directSource,
                metadata: bestMatch
            )
        }
        
        return channel
    }
    
    /// Arricchisci una lista di canali con metadata (batch)
    func enrichChannels(_ channels: [Channel]) async -> [Channel] {
        // Limita le richieste concorrenti per non superare rate limits
        let semaphore = AsyncSemaphore(value: 3)
        
        return await withTaskGroup(of: Channel.self) { group in
            for channel in channels {
                group.addTask {
                    await semaphore.wait()
                    let enriched = await self.enrichChannel(channel)
                    semaphore.signal()
                    return enriched
                }
            }
            
            var results: [Channel] = []
            for await result in group {
                results.append(result)
            }
            return results
        }
    }
    
    // MARK: - Private Methods - TMDB API
    
    private func searchTMDBMovies(query: String, year: Int?) async throws -> [ContentMetadata] {
        guard let apiKey = tmdbAPIKey else {
            throw MetadataError.apiKeyMissing
        }
        
        var components = URLComponents(string: "https://api.themoviedb.org/3/search/movie")!
        components.queryItems = [
            URLQueryItem(name: "api_key", value: apiKey),
            URLQueryItem(name: "query", value: query),
            URLQueryItem(name: "include_adult", value: "false"),
            URLQueryItem(name: "language", value: "it-IT"),
            URLQueryItem(name: "page", value: "1")
        ]
        
        if let year = year {
            components.queryItems?.append(URLQueryItem(name: "year", value: "\(year)"))
        }
        
        guard let url = components.url else {
            throw MetadataError.invalidURL
        }
        
        let (data, _) = try await sessionManager.data(from: url)
        let response = try JSONDecoder().decode(TMDBSearchResponse.self, from: data)
        
        return response.results.map { mapTMDBMovie($0) }
    }
    
    private func searchTMDBSeries(query: String, year: Int?) async throws -> [ContentMetadata] {
        guard let apiKey = tmdbAPIKey else {
            throw MetadataError.apiKeyMissing
        }
        
        var components = URLComponents(string: "https://api.themoviedb.org/3/search/tv")!
        components.queryItems = [
            URLQueryItem(name: "api_key", value: apiKey),
            URLQueryItem(name: "query", value: query),
            URLQueryItem(name: "include_adult", value: "false"),
            URLQueryItem(name: "language", value: "it-IT"),
            URLQueryItem(name: "page", value: "1")
        ]
        
        guard let url = components.url else {
            throw MetadataError.invalidURL
        }
        
        let (data, _) = try await sessionManager.data(from: url)
        let response = try JSONDecoder().decode(TMDBSearchResponse.self, from: data)
        
        return response.results.map { mapTMDBSeries($0) }
    }
    
    private func fetchTMDBMovieDetails(id: Int) async throws -> ContentMetadata {
        guard let apiKey = tmdbAPIKey else {
            throw MetadataError.apiKeyMissing
        }
        
        let urlString = "https://api.themoviedb.org/3/movie/\(id)?api_key=\(apiKey)&language=it-IT"
        guard let url = URL(string: urlString) else {
            throw MetadataError.invalidURL
        }
        
        let (data, _) = try await sessionManager.data(from: url)
        let movie = try JSONDecoder().decode(TMDBMovieDetail.self, from: data)
        
        return mapTMDBMovieDetail(movie)
    }
    
    private func fetchTMDBSeriesDetails(id: Int) async throws -> ContentMetadata {
        guard let apiKey = tmdbAPIKey else {
            throw MetadataError.apiKeyMissing
        }
        
        let urlString = "https://api.themoviedb.org/3/tv/\(id)?api_key=\(apiKey)&language=it-IT"
        guard let url = URL(string: urlString) else {
            throw MetadataError.invalidURL
        }
        
        let (data, _) = try await sessionManager.data(from: url)
        let series = try JSONDecoder().decode(TMDBSeriesDetail.self, from: data)
        
        return mapTMDBSeriesDetail(series)
    }
    
    // MARK: - Mapping Functions
    
    private func mapTMDBMovie(_ movie: TMDBMovieResult) -> ContentMetadata {
        ContentMetadata(
            id: UUID().uuidString,
            title: movie.title ?? movie.originalTitle ?? "Unknown",
            originalTitle: movie.originalTitle,
            overview: movie.overview,
            releaseYear: movie.releaseDate.flatMap { parseYear(from: $0) },
            rating: movie.voteAverage,
            voteCount: movie.voteCount,
            runtime: nil,
            genres: mapGenres(movie.genreIDs ?? []),
            directors: [],
            cast: [],
            posterURL: movie.posterPath.flatMap { URL(string: "https://image.tmdb.org/t/p/w500\($0)") },
            backdropURL: movie.backdropPath.flatMap { URL(string: "https://image.tmdb.org/t/p/original\($0)") },
            trailerURL: nil,
            imdbID: nil,
            tmdbID: movie.id,
            language: movie.originalLanguage,
            country: nil,
            seasons: nil,
            episodes: nil
        )
    }
    
    private func mapTMDBSeries(_ series: TMDBSeriesResult) -> ContentMetadata {
        ContentMetadata(
            id: UUID().uuidString,
            title: series.name ?? series.originalName ?? "Unknown",
            originalTitle: series.originalName,
            overview: series.overview,
            releaseYear: series.firstAirDate.flatMap { parseYear(from: $0) },
            rating: series.voteAverage,
            voteCount: series.voteCount,
            runtime: nil,
            genres: mapGenres(series.genreIDs ?? []),
            directors: [],
            cast: [],
            posterURL: series.posterPath.flatMap { URL(string: "https://image.tmdb.org/t/p/w500\($0)") },
            backdropURL: series.backdropPath.flatMap { URL(string: "https://image.tmdb.org/t/p/original\($0)") },
            trailerURL: nil,
            imdbID: nil,
            tmdbID: series.id,
            language: series.originalLanguage,
            country: nil,
            seasons: nil,
            episodes: nil
        )
    }
    
    private func mapTMDBMovieDetail(_ movie: TMDBMovieDetail) -> ContentMetadata {
        ContentMetadata(
            id: UUID().uuidString,
            title: movie.title ?? movie.originalTitle ?? "Unknown",
            originalTitle: movie.originalTitle,
            overview: movie.overview,
            releaseYear: movie.releaseDate.flatMap { parseYear(from: $0) },
            rating: movie.voteAverage,
            voteCount: movie.voteCount,
            runtime: movie.runtime,
            genres: movie.genres.map { mapGenres($0.map { $0.id }) },
            directors: movie.credits?.crew.filter { $0.job == "Director" }.map { $0.name } ?? [],
            cast: movie.credits?.cast.prefix(5).map { $0.name } ?? [],
            posterURL: movie.posterPath.flatMap { URL(string: "https://image.tmdb.org/t/p/w500\($0)") },
            backdropURL: movie.backdropPath.flatMap { URL(string: "https://image.tmdb.org/t/p/original\($0)") },
            trailerURL: movie.videos?.results.first(where: { $0.type == "Trailer" }).flatMap { URL(string: "https://youtube.com/watch?v=\($0.key)") },
            imdbID: movie.imdbID,
            tmdbID: movie.id,
            language: movie.originalLanguage,
            country: movie.productionCountries.first?.iso_3166_1,
            seasons: nil,
            episodes: nil
        )
    }
    
    private func mapTMDBSeriesDetail(_ series: TMDBSeriesDetail) -> ContentMetadata {
        ContentMetadata(
            id: UUID().uuidString,
            title: series.name ?? series.originalName ?? "Unknown",
            originalTitle: series.originalName,
            overview: series.overview,
            releaseYear: series.firstAirDate.flatMap { parseYear(from: $0) },
            rating: series.voteAverage,
            voteCount: series.voteCount,
            runtime: series.episodeRunTime.first,
            genres: series.genres.map { mapGenres($0.map { $0.id }) },
            directors: [],
            cast: series.credits?.cast.prefix(5).map { $0.name } ?? [],
            posterURL: series.posterPath.flatMap { URL(string: "https://image.tmdb.org/t/p/w500\($0)") },
            backdropURL: series.backdropPath.flatMap { URL(string: "https://image.tmdb.org/t/p/original\($0)") },
            trailerURL: series.videos?.results.first(where: { $0.type == "Trailer" }).flatMap { URL(string: "https://youtube.com/watch?v=\($0.key)") },
            imdbID: series.externalIDs?.imdbID,
            tmdbID: series.id,
            language: series.originalLanguage,
            country: series.productionCountries.first?.iso_3166_1,
            seasons: series.numberOfSeasons,
            episodes: series.numberOfEpisodes
        )
    }
    
    private func mapGenres(_ ids: [Int]) -> [ContentGenre] {
        // Mappatura semplificata - in produzione si userebbe una mappatura completa
        ids.compactMap { id -> ContentGenre? in
            switch id {
            case 28: return .action
            case 35: return .comedy
            case 18: return .drama
            case 27: return .horror
            case 53: return .thriller
            case 10749: return .romance
            case 878: return .sciFi
            case 99: return .documentary
            case 16: return .animation
            case 80: return .crime
            case 10751: return .family
            case 14: return .fantasy
            case 9648: return .mystery
            case 12: return .adventure
            default: return .other
            }
        }
    }
    
    // MARK: - Utility Functions
    
    private func extractYear(from string: String) -> Int? {
        let pattern = "\\((\\d{4})\\)|\\[(\\d{4})\\]|(\\d{4})"
        guard let regex = try? NSRegularExpression(pattern: pattern),
              let match = regex.firstMatch(in: string, range: NSRange(string.startIndex..., in: string)),
              let range = Range(match.range(at: 0), in: string) else {
            return nil
        }
        
        let yearString = String(string[range]).components(separatedBy: CharacterSet.decimalDigits.inverted).joined()
        return Int(yearString)
    }
    
    private func removeYear(from string: String) -> String {
        let pattern = "\\s*\\(\\d{4}\\)|\\s*\\[\\d{4}\\]|\\s*\\d{4}"
        guard let regex = try? NSRegularExpression(pattern: pattern) else {
            return string
        }
        
        let range = NSRange(string.startIndex..., in: string)
        let modified = regex.stringByReplacingMatches(in: string, options: [], range: range, withTemplate: "")
        return modified.trimmingCharacters(in: .whitespaces)
    }
    
    private func parseYear(from dateString: String) -> Int? {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        guard let date = formatter.date(from: dateString) else { return nil }
        return Calendar.current.component(.year, from: date)
    }
    
    // MARK: - Cache Management
    
    private func getCachedMetadata(for key: String) -> ContentMetadata? {
        cacheQueue.sync {
            metadataCache[key]
        }
    }
    
    private func cacheMetadata(_ metadata: ContentMetadata, key: String) {
        cacheQueue.async { [weak self] in
            self?.metadataCache[key] = metadata
        }
    }
    
    func clearCache() {
        cacheQueue.async { [weak self] in
            self?.metadataCache.removeAll()
        }
    }
}

// MARK: - Supporting Types

enum MediaType: String {
    case movie
    case series
}

enum MetadataError: LocalizedError {
    case apiKeyMissing
    case invalidURL
    case networkError
    case parsingError
    case notFound
    
    var errorDescription: String? {
        switch self {
        case .apiKeyMissing:
            return "API Key TMDB non configurata"
        case .invalidURL:
            return "URL non valido"
        case .networkError:
            return "Errore di connessione"
        case .parsingError:
            return "Errore nel parsing dei dati"
        case .notFound:
            return "Nessun risultato trovato"
        }
    }
}

// Async Semaphore per limitare richieste concorrenti
actor AsyncSemaphore {
    private var value: Int
    private var waiters: [CheckedContinuation<Void, Never>] = []
    
    init(value: Int) {
        self.value = value
    }
    
    func wait() async {
        if value > 0 {
            value -= 1
        } else {
            await withCheckedContinuation { continuation in
                waiters.append(continuation)
            }
        }
    }
    
    func signal() {
        if let waiter = waiters.popFirst() {
            waiter.resume()
        } else {
            value += 1
        }
    }
}

// MARK: - TMDB API Models

struct TMDBSearchResponse: Codable {
    let page: Int
    let results: [TMDBMovieResult]
    let totalPages: Int
    let totalResults: Int
    
    enum CodingKeys: String, CodingKey {
        case page
        case results
        case totalPages = "total_pages"
        case totalResults = "total_results"
    }
}

struct TMDBMovieResult: Codable {
    let id: Int
    let title: String?
    let originalTitle: String?
    let overview: String?
    let posterPath: String?
    let backdropPath: String?
    let releaseDate: String?
    let voteAverage: Double?
    let voteCount: Int?
    let genreIDs: [Int]?
    let originalLanguage: String?
    
    enum CodingKeys: String, CodingKey {
        case id
        case title
        case originalTitle = "original_title"
        case overview
        case posterPath = "poster_path"
        case backdropPath = "backdrop_path"
        case releaseDate = "release_date"
        case voteAverage = "vote_average"
        case voteCount = "vote_count"
        case genreIDs = "genre_ids"
        case originalLanguage = "original_language"
    }
}

struct TMDBSeriesResult: Codable {
    let id: Int
    let name: String?
    let originalName: String?
    let overview: String?
    let posterPath: String?
    let backdropPath: String?
    let firstAirDate: String?
    let voteAverage: Double?
    let voteCount: Int?
    let genreIDs: [Int]?
    let originalLanguage: String?
    
    enum CodingKeys: String, CodingKey {
        case id
        case name
        case originalName = "original_name"
        case overview
        case posterPath = "poster_path"
        case backdropPath = "backdrop_path"
        case firstAirDate = "first_air_date"
        case voteAverage = "vote_average"
        case voteCount = "vote_count"
        case genreIDs = "genre_ids"
        case originalLanguage = "original_language"
    }
}

struct TMDBMovieDetail: Codable {
    let id: Int
    let title: String?
    let originalTitle: String?
    let overview: String?
    let posterPath: String?
    let backdropPath: String?
    let releaseDate: String?
    let voteAverage: Double?
    let voteCount: Int?
    let runtime: Int?
    let genres: [TMDBGenre]?
    let credits: TMDBCredits?
    let videos: TMDBVideos?
    let imdbID: String?
    let productionCountries: [TMDBProductionCountry]?
    let originalLanguage: String?
    
    enum CodingKeys: String, CodingKey {
        case id
        case title
        case originalTitle = "original_title"
        case overview
        case posterPath = "poster_path"
        case backdropPath = "backdrop_path"
        case releaseDate = "release_date"
        case voteAverage = "vote_average"
        case voteCount = "vote_count"
        case runtime
        case genres
        case credits
        case videos
        case imdbID = "imdb_id"
        case productionCountries = "production_countries"
        case originalLanguage = "original_language"
    }
}

struct TMDBSeriesDetail: Codable {
    let id: Int
    let name: String?
    let originalName: String?
    let overview: String?
    let posterPath: String?
    let backdropPath: String?
    let firstAirDate: String?
    let voteAverage: Double?
    let voteCount: Int?
    let episodeRunTime: [Int]?
    let genres: [TMDBGenre]?
    let credits: TMDBCredits?
    let videos: TMDBVideos?
    let externalIDs: TMDBExternalIDs?
    let numberOfSeasons: Int?
    let numberOfEpisodes: Int?
    let productionCountries: [TMDBProductionCountry]?
    let originalLanguage: String?
    
    enum CodingKeys: String, CodingKey {
        case id
        case name
        case originalName = "original_name"
        case overview
        case posterPath = "poster_path"
        case backdropPath = "backdrop_path"
        case firstAirDate = "first_air_date"
        case voteAverage = "vote_average"
        case voteCount = "vote_count"
        case episodeRunTime = "episode_run_time"
        case genres
        case credits
        case videos
        case externalIDs = "external_ids"
        case numberOfSeasons = "number_of_seasons"
        case numberOfEpisodes = "number_of_episodes"
        case productionCountries = "production_countries"
        case originalLanguage = "original_language"
    }
}

struct TMDBGenre: Codable {
    let id: Int
    let name: String
}

struct TMDBCredits: Codable {
    let cast: [TMDBCastMember]
    let crew: [TMDBCrewMember]
}

struct TMDBCastMember: Codable {
    let id: Int
    let name: String
    let character: String
}

struct TMDBCrewMember: Codable {
    let id: Int
    let name: String
    let job: String
}

struct TMDBVideos: Codable {
    let results: [TMDBVideo]
}

struct TMDBVideo: Codable {
    let key: String
    let type: String
    let site: String
}

struct TMDBExternalIDs: Codable {
    let imdbID: String?
    
    enum CodingKeys: String, CodingKey {
        case imdbID = "imdb_id"
    }
}

struct TMDBProductionCountry: Codable {
    let iso_3166_1: String
    let name: String
}
