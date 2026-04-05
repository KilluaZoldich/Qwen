//
//  ContentViewModel.swift
//  LuxeTV
//
//  Gestione contenuti IPTV, categorie e metadata TMDB
//

import Foundation
import Combine

class ContentViewModel: ObservableObject {
    @Published var liveCategories: [LiveCategory] = []
    @Published var vodCategories: [VodCategory] = []
    @Published var seriesCategories: [SeriesCategory] = []
    
    @Published var liveStreams: [String: [LiveStream]] = [:]
    @Published var vodStreams: [String: [VodStream]] = [:]
    @Published var seriesStreams: [String: [SeriesStream]] = [:]
    
    @Published var enhancedContent: [EnhancedContent] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private var authViewModel: AuthViewModel
    private let tmdbAPIKey: String
    
    init(authViewModel: AuthViewModel, tmdbAPIKey: String = "") {
        self.authViewModel = authViewModel
        self.tmdbAPIKey = tmdbAPIKey
    }
    
    // MARK: - Fetch Categories
    func fetchLiveCategories() async {
        guard let serverInfo = authViewModel.serverInfo,
              let url = serverInfo.url,
              let port = serverInfo.port,
              let userInfo = authViewModel.userInfo,
              let username = userInfo.username,
              let password = userInfo.password else {
            return
        }
        
        let protocolType = serverInfo.server_protocol ?? "http"
        let urlString = "\(protocolType)://\(url):\(port)/player_api.php?username=\(username)&password=\(password)&action=get_live_categories"
        
        await fetchCategories(urlString: urlString, type: .live)
    }
    
    func fetchVodCategories() async {
        guard let serverInfo = authViewModel.serverInfo,
              let url = serverInfo.url,
              let port = serverInfo.port,
              let userInfo = authViewModel.userInfo,
              let username = userInfo.username,
              let password = userInfo.password else {
            return
        }
        
        let protocolType = serverInfo.server_protocol ?? "http"
        let urlString = "\(protocolType)://\(url):\(port)/player_api.php?username=\(username)&password=\(password)&action=get_vod_categories"
        
        await fetchCategories(urlString: urlString, type: .vod)
    }
    
    func fetchSeriesCategories() async {
        guard let serverInfo = authViewModel.serverInfo,
              let url = serverInfo.url,
              let port = serverInfo.port,
              let userInfo = authViewModel.userInfo,
              let username = userInfo.username,
              let password = userInfo.password else {
            return
        }
        
        let protocolType = serverInfo.server_protocol ?? "http"
        let urlString = "\(protocolType)://\(url):\(port)/player_api.php?username=\(username)&password=\(password)&action=get_series_categories"
        
        await fetchCategories(urlString: urlString, type: .series)
    }
    
    private func fetchCategories(urlString: String, type: ContentType) async {
        guard let url = URL(string: urlString) else { return }
        
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            let decoder = JSONDecoder()
            
            switch type {
            case .live:
                let categories = try decoder.decode([LiveCategory].self, from: data)
                DispatchQueue.main.async {
                    self.liveCategories = categories
                }
            case .vod:
                let categories = try decoder.decode([VodCategory].self, from: data)
                DispatchQueue.main.async {
                    self.vodCategories = categories
                }
            case .series:
                let categories = try decoder.decode([SeriesCategory].self, from: data)
                DispatchQueue.main.async {
                    self.seriesCategories = categories
                }
            }
        } catch {
            print("Error fetching \(type) categories: \(error)")
        }
    }
    
    // MARK: - Fetch Streams
    func fetchLiveStreams(categoryId: String? = nil) async {
        guard let serverInfo = authViewModel.serverInfo,
              let url = serverInfo.url,
              let port = serverInfo.port,
              let userInfo = authViewModel.userInfo,
              let username = userInfo.username,
              let password = userInfo.password else {
            return
        }
        
        let protocolType = serverInfo.server_protocol ?? "http"
        var urlString = "\(protocolType)://\(url):\(port)/player_api.php?username=\(username)&password=\(password)&action=get_live_streams"
        
        if let categoryId = categoryId {
            urlString += "&category_id=\(categoryId)"
        }
        
        await fetchStreams(urlString: urlString, categoryId: categoryId, type: .live)
    }
    
    func fetchVodStreams(categoryId: String? = nil) async {
        guard let serverInfo = authViewModel.serverInfo,
              let url = serverInfo.url,
              let port = serverInfo.port,
              let userInfo = authViewModel.userInfo,
              let username = userInfo.username,
              let password = userInfo.password else {
            return
        }
        
        let protocolType = serverInfo.server_protocol ?? "http"
        var urlString = "\(protocolType)://\(url):\(port)/player_api.php?username=\(username)&password=\(password)&action=get_vod_streams"
        
        if let categoryId = categoryId {
            urlString += "&category_id=\(categoryId)"
        }
        
        await fetchStreams(urlString: urlString, categoryId: categoryId, type: .vod)
    }
    
    func fetchSeriesStreams(categoryId: String? = nil) async {
        guard let serverInfo = authViewModel.serverInfo,
              let url = serverInfo.url,
              let port = serverInfo.port,
              let userInfo = authViewModel.userInfo,
              let username = userInfo.username,
              let password = userInfo.password else {
            return
        }
        
        let protocolType = serverInfo.server_protocol ?? "http"
        var urlString = "\(protocolType)://\(url):\(port)/player_api.php?username=\(username)&password=\(password)&action=get_series"
        
        if let categoryId = categoryId {
            urlString += "&category_id=\(categoryId)"
        }
        
        await fetchStreams(urlString: urlString, categoryId: categoryId, type: .series)
    }
    
    private func fetchStreams(urlString: String, categoryId: String?, type: ContentType) async {
        guard let url = URL(string: urlString) else { return }
        
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            let decoder = JSONDecoder()
            
            switch type {
            case .live:
                let streams = try decoder.decode([LiveStream].self, from: data)
                DispatchQueue.main.async {
                    if let categoryId = categoryId {
                        self.liveStreams[categoryId] = streams
                    } else {
                        // Group by category
                        for stream in streams {
                            var categoryStreams = self.liveStreams[stream.category_id] ?? []
                            categoryStreams.append(stream)
                            self.liveStreams[stream.category_id] = categoryStreams
                        }
                    }
                }
            case .vod:
                let streams = try decoder.decode([VodStream].self, from: data)
                DispatchQueue.main.async {
                    if let categoryId = categoryId {
                        self.vodStreams[categoryId] = streams
                    } else {
                        for stream in streams {
                            var categoryStreams = self.vodStreams[stream.category_id] ?? []
                            categoryStreams.append(stream)
                            self.vodStreams[stream.category_id] = categoryStreams
                        }
                    }
                }
            case .series:
                let streams = try decoder.decode([SeriesStream].self, from: data)
                DispatchQueue.main.async {
                    if let categoryId = categoryId {
                        self.seriesStreams[categoryId] = streams
                    } else {
                        for stream in streams {
                            var categoryStreams = self.seriesStreams[stream.category_id] ?? []
                            categoryStreams.append(stream)
                            self.seriesStreams[stream.category_id] = categoryStreams
                        }
                    }
                }
            }
        } catch {
            print("Error fetching \(type) streams: \(error)")
        }
    }
    
    // MARK: - TMDB Metadata
    func fetchMetadata(for content: EnhancedContent) async -> EnhancedContent {
        guard !tmdbAPIKey.isEmpty else { return content }
        
        let query = content.originalName
            .replacingOccurrences(of: "(", with: "")
            .replacingOccurrences(of: ")", with: "")
            .trimmingCharacters(in: .whitespaces)
        
        let searchURL = "https://api.themoviedb.org/3/search/multi?api_key=\(tmdbAPIKey)&query=\(query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? "")&language=it-IT&page=1"
        
        guard let url = URL(string: searchURL) else { return content }
        
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            let decoder = JSONDecoder()
            decoder.keyDecodingStrategy = .convertFromSnakeCase
            
            let result = try decoder.decode(TMDbSearchResult.self, from: data)
            
            if let firstResult = result.results.first {
                var updatedContent = content
                
                switch firstResult {
                case .movie(let movie):
                    updatedContent.displayName = movie.title ?? content.originalName
                    updatedContent.description = movie.overview
                    updatedContent.posterURL = movie.poster_path.map { "https://image.tmdb.org/t/p/w500\($0)" }
                    updatedContent.backdropURL = movie.backdrop_path.map { "https://image.tmdb.org/t/p/original\($0)" }
                    updatedContent.rating = movie.vote_average
                    updatedContent.releaseYear = movie.release_date.map { String($0.prefix(4)) }
                case .tv(let tv):
                    updatedContent.displayName = tv.name ?? content.originalName
                    updatedContent.description = tv.overview
                    updatedContent.posterURL = tv.poster_path.map { "https://image.tmdb.org/t/p/w500\($0)" }
                    updatedContent.backdropURL = tv.backdrop_path.map { "https://image.tmdb.org/t/p/original\($0)" }
                    updatedContent.rating = tv.vote_average
                    updatedContent.releaseYear = tv.first_air_date.map { String($0.prefix(4)) }
                }
                
                return updatedContent
            }
        } catch {
            print("Error fetching metadata: \(error)")
        }
        
        return content
    }
    
    // MARK: - Search & Filter
    func searchContent(query: String, filterType: SearchFilterType, genre: GenreFilter) -> [EnhancedContent] {
        var results: [EnhancedContent] = []
        
        let normalizedQuery = query.lowercased()
        
        // Filter by type
        switch filterType {
        case .all:
            results = enhancedContent
        case .live:
            results = enhancedContent.filter { $0.contentType == .live }
        case .movies:
            results = enhancedContent.filter { $0.contentType == .movie }
        case .series:
            results = enhancedContent.filter { $0.contentType == .series }
        }
        
        // Filter by query
        if !normalizedQuery.isEmpty {
            results = results.filter {
                $0.displayName.lowercased().contains(normalizedQuery) ||
                $0.originalName.lowercased().contains(normalizedQuery) ||
                ($0.description?.lowercased().contains(normalizedQuery) ?? false)
            }
        }
        
        // Filter by genre (simplified - would need proper genre mapping)
        if genre != .all {
            let genreString = genre.rawValue.lowercased()
            results = results.filter {
                $0.genres.contains { $0.lowercased().contains(genreString) } ||
                $0.originalName.lowercased().contains(genreString)
            }
        }
        
        return results
    }
}

enum ContentType: String {
    case live
    case vod
    case series
}
