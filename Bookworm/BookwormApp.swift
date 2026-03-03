//
//  BookwormApp.swift
//  Bookworm
//
//  Created by Арина Петрожицкая on 26.12.25.
//
import SwiftData
import SwiftUI

@main
struct BookwormApp: App {
    var body: some Scene {
        WindowGroup {
            TabView {
                ContentView()
                    .tabItem {
                        Label("Library", systemImage: "books.vertical")
                    }
                
                StatsView()
                    .tabItem {
                        Label("Statistics", systemImage: "chart.pie")
                    }
                
                BookSearchView()
                    .tabItem {
                        Label("Search", systemImage: "magnifyingglass")
                    }
            }
        }
        .modelContainer(for: [Book.self, Note.self])
    }
}
