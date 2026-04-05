//
//  M3UParser.swift
//  LuxeTV
//
//  Parser per file M3U/M3U8 IPTV
//

import Foundation

struct M3UParser {
    
    enum ParseError: Error {
        case invalidFormat
        case noChannelsFound
        case downloadFailed
    }
    
    /// Parse M3U content from string
    static func parse(content: String) -> (channels: [Channel], categories: [Category]) {
        var channels: [Channel] = []
        var categoryMap: [String: [Channel]] = [:]
        
        let lines = content.components(separatedBy: .newlines)
        var currentIndex = 0
        
        while currentIndex < lines.count {
            let line = lines[currentIndex].trimmingCharacters(in: .whitespaces)
            
            // Cerca linea #EXTINF
            if line.hasPrefix("#EXTINF:") {
                let extInfoLine = line
                let nextLineIndex = currentIndex + 1
                
                // Trova URL nella prossima linea non vuota
                var urlLineIndex = nextLineIndex
                while urlLineIndex < lines.count {
                    let potentialURL = lines[urlLineIndex].trimmingCharacters(in: .whitespaces)
                    if !potentialURL.isEmpty && !potentialURL.hasPrefix("#") {
                        // È un URL valido
                        if let streamURL = URL(string: potentialURL) {
                            let channel = parseExtInfo(extInfoLine: extInfoLine, streamURL: streamURL)
                            channels.append(channel)
                            
                            // Aggiungi alla categoria
                            if let groupTitle = channel.groupTitle {
                                if categoryMap[groupTitle] == nil {
                                    categoryMap[groupTitle] = []
                                }
                                categoryMap[groupTitle]?.append(channel)
                            }
                        }
                        break
                    }
                    urlLineIndex += 1
                }
                currentIndex = urlLineIndex + 1
            } else {
                currentIndex += 1
            }
        }
        
        // Crea categorie
        var categories: [Category] = []
        for (groupName, groupChannels) in categoryMap {
            categories.append(Category(name: groupName, channels: groupChannels))
        }
        
        // Ordina categorie alfabeticamente
        categories.sort { $0.name < $1.name }
        
        return (channels, categories)
    }
    
    /// Parse da URL remoto
    static func parseFromURL(_ url: URL) async throws -> (channels: [Channel], categories: [Category]) {
        let (data, _) = try await URLSession.shared.data(from: url)
        guard let content = String(data: data, encoding: .utf8) else {
            throw ParseError.invalidFormat
        }
        return parse(content: content)
    }
    
    /// Parse da file locale
    static func parseFromFile(url: URL) throws -> (channels: [Channel], categories: [Category]) {
        let content = try String(contentsOf: url, encoding: .utf8)
        return parse(content: content)
    }
    
    // MARK: - Private Helpers
    
    private static func parseExtInfo(extInfoLine: String, streamURL: URL) -> Channel {
        var name: String = "Unknown Channel"
        var logoURL: URL? = nil
        var groupTitle: String? = nil
        var epgChannelId: String? = nil
        
        // Estrai il nome dopo la virgola
        if let commaRange = extInfoLine.range(of: ",") {
            name = String(extInfoLine[commaRange.upperBound...]).trimmingCharacters(in: .whitespaces)
        }
        
        // Estrai attributi
        let attributes = extractAttributes(from: extInfoLine)
        
        if let logo = attributes["tvg-logo"], let url = URL(string: logo) {
            logoURL = url
        }
        
        groupTitle = attributes["group-title"]
        epgChannelId = attributes["tvg-id"]
        
        return Channel(
            name: name,
            logoURL: logoURL,
            streamURL: streamURL,
            groupTitle: groupTitle,
            epgChannelId: epgChannelId
        )
    }
    
    private static func extractAttributes(from line: String) -> [String: String] {
        var attributes: [String: String] = [:]
        
        // Pattern semplice per estrarre key="value"
        let pattern = #"([a-zA-Z\-]+)="([^"]*)""#
        if let regex = try? NSRegularExpression(pattern: pattern) {
            let range = NSRange(line.startIndex..., in: line)
            let matches = regex.matches(in: line, range: range)
            
            for match in matches {
                if let keyRange = Range(match.range(at: 1), in: line),
                   let valueRange = Range(match.range(at: 2), in: line) {
                    let key = String(line[keyRange])
                    let value = String(line[valueRange])
                    attributes[key] = value
                }
            }
        }
        
        return attributes
    }
}
