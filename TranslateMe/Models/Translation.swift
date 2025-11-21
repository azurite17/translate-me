//
//  Translation.swift
//  TranslateMe
//
//  Created by Madison Peterkin on 11/18/25.
//

import Foundation
import FirebaseFirestore

struct Translation: Identifiable, Codable {
    var id: String?
    var originalText: String
    var translatedText: String
    var sourceLanguage: String
    var targetLanguage: String
    var timestamp: Date
    
    init(id: String? = nil, originalText: String, translatedText: String, sourceLanguage: String, targetLanguage: String, timestamp: Date = Date()) {
        self.id = id
        self.originalText = originalText
        self.translatedText = translatedText
        self.sourceLanguage = sourceLanguage
        self.targetLanguage = targetLanguage
        self.timestamp = timestamp
    }
    
    init?(id: String?, dictionary: [String: Any]) {
        guard
            let originalText = dictionary["originalText"] as? String,
            let translatedText = dictionary["translatedText"] as? String,
            let sourceLanguage = dictionary["sourceLanguage"] as? String,
            let targetLanguage = dictionary["targetLanguage"] as? String,
            let timestamp = dictionary["timestamp"] as? Timestamp
        else { return nil }
        
        self.id = id
        self.originalText = originalText
        self.translatedText = translatedText
        self.sourceLanguage = sourceLanguage
        self.targetLanguage = targetLanguage
        self.timestamp = timestamp.dateValue()
    }
    
    var dictionary: [String: Any] {
        return [
            "originalText": originalText,
            "translatedText": translatedText,
            "sourceLanguage": sourceLanguage,
            "targetLanguage": targetLanguage,
            "timestamp": Timestamp(date: timestamp)
        ]
    }
}

struct Language: Identifiable, Hashable {
    let id: String
    let name: String
    let code: String
    
    static let languages: [Language] = [
        Language(id: "en", name: "English", code: "en"),
        Language(id: "es", name: "Spanish", code: "es"),
        Language(id: "fr", name: "French", code: "fr"),
        Language(id: "de", name: "German", code: "de"),
        Language(id: "it", name: "Italian", code: "it"),
        Language(id: "pt", name: "Portuguese", code: "pt"),
        Language(id: "ru", name: "Russian", code: "ru"),
        Language(id: "ja", name: "Japanese", code: "ja"),
        Language(id: "ko", name: "Korean", code: "ko"),
        Language(id: "zh", name: "Chinese", code: "zh"),
        Language(id: "ar", name: "Arabic", code: "ar"),
        Language(id: "hi", name: "Hindi", code: "hi"),
        Language(id: "nl", name: "Dutch", code: "nl"),
        Language(id: "sv", name: "Swedish", code: "sv"),
        Language(id: "pl", name: "Polish", code: "pl"),
        Language(id: "tr", name: "Turkish", code: "tr"),
        Language(id: "vi", name: "Vietnamese", code: "vi"),
        Language(id: "th", name: "Thai", code: "th"),
        Language(id: "cs", name: "Czech", code: "cs"),
        Language(id: "el", name: "Greek", code: "el")
    ]
}

