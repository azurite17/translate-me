//
//  TranslateMeApp.swift
//  TranslateMe
//
//  Created by Madison Peterkin on 11/18/25.
//

import SwiftUI
import FirebaseCore

@main
struct TranslateMeApp: App {
    init() {
        // Configure Firebase with error handling
        if FirebaseApp.app() == nil {
            FirebaseApp.configure()
        }
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
