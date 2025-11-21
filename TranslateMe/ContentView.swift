//
//  ContentView.swift
//  TranslateMe
//
//  Created by Madison Peterkin on 11/18/25.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var translationService = TranslationService()
    @StateObject private var firebaseService = FirebaseService()
    
    @State private var inputText = ""
    @State private var translatedText = ""
    @State private var sourceLanguage = Language.languages[0]
    @State private var targetLanguage = Language.languages[1]
    @State private var isTranslating = false
    @State private var errorMessage: String?
    @State private var showHistory = false
    
    private let blueGradient = LinearGradient(
        colors: [Color(red: 0.2, green: 0.4, blue: 0.8), Color(red: 0.1, green: 0.3, blue: 0.7)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Background gradient
                blueGradient
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Header
                        VStack(spacing: 8) {
                            Image(systemName: "globe.americas.fill")
                                .font(.system(size: 60))
                                .foregroundColor(.white)
                                .shadow(radius: 5)
                            
                            Text("TranslateMe")
                                .font(.system(size: 36, weight: .bold))
                                .foregroundColor(.white)
                                .shadow(radius: 3)
                        }
                        .padding(.top, 20)
                        
                        // Translation Card
                        VStack(spacing: 20) {
                            // Source Language Picker
                            VStack(alignment: .leading, spacing: 8) {
                                Text("From")
                                    .font(.headline)
                                    .foregroundColor(.blue)
                                
                                Picker("Source Language", selection: $sourceLanguage) {
                                    ForEach(Language.languages) { language in
                                        Text(language.name).tag(language)
                                    }
                                }
                                .pickerStyle(.menu)
                                .tint(.blue)
                            }
                            
                            // Input Text Field
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Enter text to translate")
                                    .font(.headline)
                                    .foregroundColor(.blue)
                                
                                TextEditor(text: $inputText)
                                    .frame(height: 120)
                                    .padding(8)
                                    .background(Color(.systemGray6))
                                    .cornerRadius(12)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12)
                                            .stroke(Color.blue.opacity(0.3), lineWidth: 2)
                                    )
                            }
                            
                            // Swap Languages Button
                            Button(action: swapLanguages) {
                                HStack {
                                    Image(systemName: "arrow.left.arrow.right")
                                    Text("Swap Languages")
                                }
                                .font(.subheadline)
                                .foregroundColor(.blue)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 8)
                                .background(Color.blue.opacity(0.1))
                                .cornerRadius(8)
                            }
                            
                            // Target Language Picker
                            VStack(alignment: .leading, spacing: 8) {
                                Text("To")
                                    .font(.headline)
                                    .foregroundColor(.blue)
                                
                                Picker("Target Language", selection: $targetLanguage) {
                                    ForEach(Language.languages) { language in
                                        Text(language.name).tag(language)
                                    }
                                }
                                .pickerStyle(.menu)
                                .tint(.blue)
                            }
                            
                            // Translated Text Field
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Translation")
                                    .font(.headline)
                                    .foregroundColor(.blue)
                                
                                ZStack(alignment: .topLeading) {
                                    if translatedText.isEmpty {
                                        Text("Translation will appear here...")
                                            .foregroundColor(.gray.opacity(0.5))
                                            .padding(.horizontal, 12)
                                            .padding(.vertical, 8)
                                    }
                                    
                                    Text(translatedText)
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                        .padding(8)
                                        .background(Color(.systemGray6))
                                        .cornerRadius(12)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 12)
                                                .stroke(Color.blue.opacity(0.3), lineWidth: 2)
                                        )
                                }
                                .frame(minHeight: 120)
                            }
                            
                            // Translate Button
                            Button(action: translateText) {
                                HStack {
                                    if isTranslating {
                                        ProgressView()
                                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                    } else {
                                        Image(systemName: "arrow.right.circle.fill")
                                    }
                                    Text(isTranslating ? "Translating..." : "Translate")
                                        .fontWeight(.semibold)
                                }
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(
                                    LinearGradient(
                                        colors: [Color.blue, Color.blue.opacity(0.8)],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .foregroundColor(.white)
                                .cornerRadius(12)
                                .shadow(color: .blue.opacity(0.3), radius: 5, x: 0, y: 3)
                            }
                            .disabled(isTranslating || inputText.isEmpty)
                            .opacity(isTranslating || inputText.isEmpty ? 0.6 : 1.0)
                            
                            // Error Message
                            if let errorMessage = errorMessage {
                                Text(errorMessage)
                                    .font(.caption)
                                    .foregroundColor(.red)
                                    .padding(.horizontal)
                            }
                        }
                        .padding(20)
                        .background(Color.white)
                        .cornerRadius(20)
                        .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
                        .padding(.horizontal, 20)
                        
                        // History Section
                        VStack(alignment: .leading, spacing: 12) {
                            HStack {
                                Text("Translation History")
                                    .font(.title2)
                                    .fontWeight(.bold)
                                    .foregroundColor(.white)
                                
                                Spacer()
                                
                                if !firebaseService.translations.isEmpty {
                                    Button(action: {
                                        firebaseService.clearAllTranslations()
                                    }) {
                                        HStack {
                                            Image(systemName: "trash")
                                            Text("Clear All")
                                        }
                                        .font(.subheadline)
                                        .foregroundColor(.white)
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 6)
                                        .background(Color.red.opacity(0.7))
                                        .cornerRadius(8)
                                    }
                                }
                            }
                            .padding(.horizontal, 20)
                            
                            if firebaseService.translations.isEmpty {
                                VStack(spacing: 12) {
                                    Image(systemName: "clock.arrow.circlepath")
                                        .font(.system(size: 40))
                                        .foregroundColor(.white.opacity(0.7))
                                    Text("No translations yet")
                                        .font(.headline)
                                        .foregroundColor(.white.opacity(0.7))
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 40)
                            } else {
                                LazyVStack(spacing: 12) {
                                    ForEach(firebaseService.translations) { translation in
                                        TranslationHistoryCard(translation: translation) {
                                            firebaseService.deleteTranslation(translation)
                                        }
                                    }
                                }
                                .padding(.horizontal, 20)
                            }
                        }
                        .padding(.bottom, 20)
                    }
                }
            }
            .navigationBarTitleDisplayMode(.inline)
        }
    }
    
    private func swapLanguages() {
        let temp = sourceLanguage
        sourceLanguage = targetLanguage
        targetLanguage = temp
        
        // Also swap the texts
        let tempText = inputText
        inputText = translatedText
        translatedText = tempText
    }
    
    private func translateText() {
        guard !inputText.isEmpty else { return }
        
        isTranslating = true
        errorMessage = nil
        
        Task {
            do {
                let result = try await translationService.translate(
                    text: inputText,
                    from: sourceLanguage.code,
                    to: targetLanguage.code
                )
                
                await MainActor.run {
                    translatedText = result
                    isTranslating = false
                    
                    // Save to Firebase
                    let translation = Translation(
                        originalText: inputText,
                        translatedText: result,
                        sourceLanguage: sourceLanguage.name,
                        targetLanguage: targetLanguage.name
                    )
                    firebaseService.saveTranslation(translation)
                }
            } catch {
                await MainActor.run {
                    isTranslating = false
                    errorMessage = error.localizedDescription
                }
            }
        }
    }
}

struct TranslationHistoryCard: View {
    let translation: Translation
    let onDelete: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(translation.sourceLanguage)
                        .font(.caption)
                        .foregroundColor(.blue)
                        .fontWeight(.semibold)
                    
                    Text(translation.originalText)
                        .font(.body)
                        .foregroundColor(.primary)
                }
                
                Spacer()
                
                Button(action: onDelete) {
                    Image(systemName: "trash")
                        .foregroundColor(.red)
                        .font(.caption)
                }
            }
            
            Divider()
            
            VStack(alignment: .leading, spacing: 4) {
                Text(translation.targetLanguage)
                    .font(.caption)
                    .foregroundColor(.blue)
                    .fontWeight(.semibold)
                
                Text(translation.translatedText)
                    .font(.body)
                    .foregroundColor(.primary)
            }
            
            Text(translation.timestamp, style: .relative)
                .font(.caption2)
                .foregroundColor(.gray)
        }
        .padding(16)
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
}

#Preview {
    ContentView()
}
