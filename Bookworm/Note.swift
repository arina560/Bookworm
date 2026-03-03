import Foundation
import SwiftData

@Model
class Note {
    var text: String
    var createdAt: Date
    var page: Int
    var isQuote: Bool
    
    var book: Book?
    
    init(
        text: String,
        createdAt: Date = .now,
        page: Int = 0,
        isQuote: Bool = false,
        book: Book? = nil
    ) {
        self.text = text
        self.createdAt = createdAt
        self.page = page
        self.isQuote = isQuote
        self.book = book
    }
}

