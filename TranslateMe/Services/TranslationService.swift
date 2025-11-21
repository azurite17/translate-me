//
//  TranslationService.swift
//  TranslateMe
//
//  Created by Madison Peterkin on 11/18/25.
//

import Foundation

class TranslationService: ObservableObject {
    private let baseURL = "https://api.mymemory.translated.net/get"
    
    func translate(text: String, from sourceLanguage: String, to targetLanguage: String) async throws -> String {
        guard !text.isEmpty else {
            throw TranslationError.emptyText
        }
        
        // URLComponents for URL encoding
        guard var components = URLComponents(string: baseURL) else {
            throw TranslationError.invalidURL
        }
        
        let langPair = "\(sourceLanguage)|\(targetLanguage)"
        components.queryItems = [
            URLQueryItem(name: "q", value: text),
            URLQueryItem(name: "langpair", value: langPair)
        ]
        
        guard let url = components.url else {
            throw TranslationError.invalidURL
        }
        
        do {
            let (data, response) = try await URLSession.shared.data(from: url)
            
            guard let httpResponse = response as? HTTPURLResponse,
                  httpResponse.statusCode == 200 else {
                throw TranslationError.networkError
            }
            
            let decoder = JSONDecoder()
            let translationResponse = try decoder.decode(MyMemoryResponse.self, from: data)
            
            guard translationResponse.responseStatus == 200 else {
                throw TranslationError.translationFailed
            }
            
            // Helper function to clean translation text
            func cleanTranslation(_ text: String) -> String {
                var cleaned = text
                    .replacingOccurrences(of: "+", with: " ")
                
                if let decoded = cleaned.removingPercentEncoding {
                    cleaned = decoded
                }
                
                cleaned = cleaned
                    .replacingOccurrences(of: "&quot;", with: "\"")
                    .replacingOccurrences(of: "&#39;", with: "'")
                    .replacingOccurrences(of: "&amp;", with: "&")
                    .replacingOccurrences(of: "&lt;", with: "<")
                    .replacingOccurrences(of: "&gt;", with: ">")
                
                return cleaned.trimmingCharacters(in: .whitespacesAndNewlines)
            }
            
            // Try responseData first
            if let responseData = translationResponse.responseData {
                let cleaned = cleanTranslation(responseData.translatedText)
                if !cleaned.isEmpty {
                    return cleaned
                }
            }
            
            // Fallback to matches array if responseData is missing or empty
            if let matches = translationResponse.matches, !matches.isEmpty {
                let sortedMatches = matches.sorted { (match1, match2) -> Bool in
                    let score1 = match1.match ?? 0.0
                    let score2 = match2.match ?? 0.0
                    return score1 > score2
                }
                
                // Try the best matches
                for match in sortedMatches {
                    let cleaned = cleanTranslation(match.translation)
                    if !cleaned.isEmpty {
                        return cleaned
                    }
                }
            }
            
            throw TranslationError.translationFailed
        } catch {
            if error is TranslationError {
                throw error
            }
            throw TranslationError.networkError
        }
    }
}

enum TranslationError: LocalizedError {
    case emptyText
    case invalidText
    case invalidURL
    case networkError
    case translationFailed
    
    var errorDescription: String? {
        switch self {
        case .emptyText:
            return "Please enter text to translate"
        case .invalidText:
            return "Invalid text format"
        case .invalidURL:
            return "Invalid URL"
        case .networkError:
            return "Network error. Please check your connection."
        case .translationFailed:
            return "Translation failed. Please try again."
        }
    }
}

struct MyMemoryResponse: Codable {
    let responseData: TranslationData?
    let responseStatus: Int
    let matches: [TranslationMatch]?
}

struct TranslationData: Codable {
    let translatedText: String
    let match: Double?
}

struct TranslationMatch: Codable {
    let translation: String
    let match: Double?
}

