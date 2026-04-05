//
//  IPTVService.swift
//  LuxeTV
//
//  Servizio per la connessione alle API Xtream Codes e parsing M3U
//

import Foundation

class IPTVService {
    static let shared = IPTVService()
    
    private init() {}
    
    // MARK: - Xtream Codes API
    
    func authenticate(url: String, username: String, password: String) async throws -> XtreamAuthResponse {
        guard var components = URLComponents(string: url) else {
            throw IPTVError.invalidURL
        }
        
        components.path = "/player_api.php"
        components.queryItems = [
            URLQueryItem(name: "username", value: username),
            URLQueryItem(name: "password", value: password)
        ]
        
        guard let requestURL = components.url else {
            throw IPTVError.invalidURL
        }
        
        var request = URLRequest(url: requestURL)
        request.httpMethod = "GET"
        request.timeoutInterval = 30
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse,
              (200...299).contains(httpResponse.statusCode) else {
            throw IPTVError.networkError
        }
        
        let decoder = JSONDecoder()
        return try decoder.decode(XtreamAuthResponse.self, from: data)
    }
    
    func getLiveCategories(baseURL: String, username: String, password: String) async throws -> [LiveCategory] {
        guard var components = URLComponents(string: baseURL) else {
            throw IPTVError.invalidURL
        }
        
        components.path = "/player_api.php"
        components.queryItems = [
            URLQueryItem(name: "username", value: username),
            URLQueryItem(name: "password", value: password),
            URLQueryItem(name: "action", value: "get_live_categories")
        ]
        
        guard let requestURL = components.url else {
            throw IPTVError.invalidURL
        }
        
        return try await fetchJSON(from: requestURL)
    }
    
    func getVodCategories(baseURL: String, username: String, password: String) async throws -> [VodCategory] {
        guard var components = URLComponents(string: baseURL) else {
            throw IPTVError.invalidURL
        }
        
        components.path = "/player_api.php"
        components.queryItems = [
            URLQueryItem(name: "username", value: username),
            URLQueryItem(name: "password", value: password),
            URLQueryItem(name: "action", value: "get_vod_categories")
        ]
        
        guard let requestURL = components.url else {
            throw IPTVError.invalidURL
        }
        
        return try await fetchJSON(from: requestURL)
    }
    
    func getSeriesCategories(baseURL: String, username: String, password: String) async throws -> [SeriesCategory] {
        guard var components = URLComponents(string: baseURL) else {
            throw IPTVError.invalidURL
        }
        
        components.path = "/player_api.php"
        components.queryItems = [
            URLQueryItem(name: "username", value: username),
            URLQueryItem(name: "password", value: password),
            URLQueryItem(name: "action", value: "get_series_categories")
        ]
        
        guard let requestURL = components.url else {
            throw IPTVError.invalidURL
        }
        
        return try await fetchJSON(from: requestURL)
    }
    
    func getLiveStreams(baseURL: String, username: String, password: String, categoryId: String? = nil) async throws -> [LiveStream] {
        guard var components = URLComponents(string: baseURL) else {
            throw IPTVError.invalidURL
        }
        
        components.path = "/player_api.php"
        var queryItems: [URLQueryItem] = [
            URLQueryItem(name: "username", value: username),
            URLQueryItem(name: "password", value: password),
            URLQueryItem(name: "action", value: "get_live_streams")
        ]
        
        if let categoryId = categoryId {
            queryItems.append(URLQueryItem(name: "category_id", value: categoryId))
        }
        
        components.queryItems = queryItems
        
        guard let requestURL = components.url else {
            throw IPTVError.invalidURL
        }
        
        return try await fetchJSON(from: requestURL)
    }
    
    func getVodStreams(baseURL: String, username: String, password: String, categoryId: String? = nil) async throws -> [VodStream] {
        guard var components = URLComponents(string: baseURL) else {
            throw IPTVError.invalidURL
        }
        
        components.path = "/player_api.php"
        var queryItems: [URLQueryItem] = [
            URLQueryItem(name: "username", value: username),
            URLQueryItem(name: "password", value: password),
            URLQueryItem(name: "action", value: "get_vod_streams")
        ]
        
        if let categoryId = categoryId {
            queryItems.append(URLQueryItem(name: "category_id", value: categoryId))
        }
        
        components.queryItems = queryItems
        
        guard let requestURL = components.url else {
            throw IPTVError.invalidURL
        }
        
        return try await fetchJSON(from: requestURL)
    }
    
    func getSeriesStreams(baseURL: String, username: String, password: String, categoryId: String? = nil) async throws -> [SeriesStream] {
        guard var components = URLComponents(string: baseURL) else {
            throw IPTVError.invalidURL
        }
        
        components.path = "/player_api.php"
        var queryItems: [URLQueryItem] = [
            URLQueryItem(name: "username", value: username),
            URLQueryItem(name: "password", value: password),
            URLQueryItem(name: "action", value: "get_series")
        ]
        
        if let categoryId = categoryId {
            queryItems.append(URLQueryItem(name: "category_id", value: categoryId))
        }
        
        components.queryItems = queryItems
        
        guard let requestURL = components.url else {
            throw IPTVError.invalidURL
        }
        
        return try await fetchJSON(from: requestURL)
    }
    
    // MARK: - M3U Parsing
    
    func parseM3U(content: String) -> [LiveStream] {
        var streams: [LiveStream] = []
        let lines = content.components(separatedBy: .newlines)
        
        var currentStream: LiveStream?
        var streamId = 0
        
        for line in lines {
            let trimmedLine = line.trimmingCharacters(in: .whitespaces)
            
            if trimmedLine.hasPrefix("#EXTINF:") {
                // Parse EXTINF line
                let parts = trimmedLine.components(separatedBy: ",")
                let name = parts.last?.trimmingCharacters(in: .whitespaces) ?? "Unknown"
                
                // Extract metadata from EXTINF
                var categoryId = "0"
                if let categoryRange = trimmedLine.range(of: "group-title=\"") {
                    let start = categoryRange.upperBound
                    if let end = trimmedLine[start...].firstIndex(of: "\"") {
                        categoryId = String(trimmedLine[start..<end])
                    }
                }
                
                streamId += 1
                currentStream = LiveStream(
                    num: streamId,
                    name: name,
                    stream_type: "live",
                    stream_id: streamId,
                    stream_icon: nil,
                    epg_channel_id: nil,
                    added: nil,
                    category_id: categoryId,
                    custom_sid: nil,
                    tv_archive: nil,
                    direct_source: nil,
                    tv_archive_duration: nil
                )
            } else if trimmedLine.hasPrefix("http"), let stream = currentStream {
                // This is the URL line
                streams.append(stream)
                currentStream = nil
            }
        }
        
        return streams
    }
    
    // MARK: - Helper Methods
    
    private func fetchJSON<T: Decodable>(from url: URL) async throws -> T {
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.timeoutInterval = 30
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse,
              (200...299).contains(httpResponse.statusCode) else {
            throw IPTVError.networkError
        }
        
        let decoder = JSONDecoder()
        return try decoder.decode(T.self, from: data)
    }
    
    func buildStreamURL(baseURL: String, username: String, password: String, streamId: Int, type: StreamType) -> String {
        let endpoint: String
        let extensionType: String
        
        switch type {
        case .live:
            endpoint = "live"
            extensionType = "m3u8"
        case .movie(let ext):
            endpoint = "movie"
            extensionType = ext
        case .series:
            endpoint = "series"
            extensionType = "m3u8"
        }
        
        return "\(baseURL)/\(endpoint)/\(username)/\(password)/\(streamId).\(extensionType)"
    }
}

// MARK: - Supporting Types

enum StreamType {
    case live
    case movie(String)
    case series
}

enum IPTVError: LocalizedError {
    case invalidURL
    case networkError
    case authenticationFailed
    case parsingError
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "URL del server non valido"
        case .networkError:
            return "Errore di connessione al server"
        case .authenticationFailed:
            return "Credenziali non valide"
        case .parsingError:
            return "Errore nell'analisi dei dati"
        }
    }
}
