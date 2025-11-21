//
//  FirebaseService.swift
//  TranslateMe
//
//  Created by Madison Peterkin on 11/18/25.
//

import Foundation
import FirebaseFirestore

class FirebaseService: ObservableObject {
    private let db = Firestore.firestore()
    private let collectionName = "translations"
    
    @Published var translations: [Translation] = []
    
    init() {
        loadTranslations()
    }
    
    func saveTranslation(_ translation: Translation) {
        db.collection(collectionName).addDocument(data: translation.dictionary) { error in
            if let error = error {
                print("Error saving translation: \(error.localizedDescription)")
            }
        }
    }
    
    func loadTranslations() {
        db.collection(collectionName)
            .order(by: "timestamp", descending: true)
            .addSnapshotListener { [weak self] querySnapshot, error in
                guard let self = self else { return }
                
                if let error = error {
                    print("Error fetching translations: \(error.localizedDescription)")
                    return
                }
                
                let documents = querySnapshot?.documents ?? []
                let items = documents.compactMap { document in
                    Translation(id: document.documentID, dictionary: document.data())
                }
                
                DispatchQueue.main.async {
                    self.translations = items
                }
            }
    }
    
    func deleteTranslation(_ translation: Translation) {
        guard let id = translation.id else { return }
        
        db.collection(collectionName).document(id).delete { error in
            if let error = error {
                print("Error deleting translation: \(error.localizedDescription)")
            }
        }
    }
    
    func clearAllTranslations() {
        let batch = db.batch()
        
        translations.forEach { translation in
            if let id = translation.id {
                let ref = db.collection(collectionName).document(id)
                batch.deleteDocument(ref)
            }
        }
        
        batch.commit { error in
            if let error = error {
                print("Error clearing translations: \(error.localizedDescription)")
            }
        }
    }
}

