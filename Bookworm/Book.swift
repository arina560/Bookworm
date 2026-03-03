//
//  Book.swift
//  Bookworm
//
//  Created by Арина Петрожицкая on 26.12.25.
//

import Foundation
import SwiftData

enum ReadingStatus: String, CaseIterable, Identifiable, Codable {
    case wantToRead = "Хочу прочитать"
    case reading = "Читаю"
    case finished = "Прочитано"
    
    var id: Self { self }
    
    var displayName: String {
        switch self {
        case .wantToRead: return "Want to read"
        case .reading: return "Reading"
        case .finished: return "Finished"
        }
    }
}

@Model
class Book{
    var title: String
    var author: String
    var genre: String
    var review: String
    var rating: Int
    var date: Date
    private var readingStatusRaw: String
    var isFavorite: Bool
    var totalPages: Int
    var currentPage: Int
    var startDate: Date
    var finishDate: Date?
    var notes: [Note] = []
    
    init(
        title: String,
        author: String,
        genre: String,
        review: String,
        rating: Int,
        date: Date = .now,
        readingStatus: ReadingStatus = .wantToRead,
        isFavorite: Bool = false,
        totalPages: Int = 0,
        currentPage: Int = 0,
        startDate: Date = .now,
        finishDate: Date? = nil
    ) {
        self.title = title
        self.author = author
        self.genre = genre
        self.review = review
        self.rating = rating
        self.date = date
        self.readingStatusRaw = readingStatus.rawValue
        self.isFavorite = isFavorite
        self.totalPages = totalPages
        self.currentPage = currentPage
        self.startDate = startDate
        self.finishDate = finishDate
    }
    
    var hasVallid: Bool {
        if title.isEmpty || author.isEmpty || genre.isEmpty {
            return false
        }
        
        return true
    }
    
    var readingStatus: ReadingStatus {
        get {
            ReadingStatus(rawValue: readingStatusRaw) ?? .wantToRead
        }
        set {
            readingStatusRaw = newValue.rawValue
        }
    }
    
    var progress: Double {
        guard totalPages > 0 else { return 0 }
        return Double(min(currentPage, totalPages)) / Double(totalPages)
    }
    
    var readingDuration: TimeInterval? {
        guard let finishDate else { return nil }
        return finishDate.timeIntervalSince(startDate)
    }
}
