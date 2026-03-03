import Charts
import SwiftData
import SwiftUI

struct StatsView: View {
    @Query(sort: [SortDescriptor(\Book.date, order: .forward)]) private var books: [Book]
    
    private struct GenreStat: Identifiable {
        let id = UUID()
        let genre: String
        let count: Int
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    summarySection
                    genreChartSection
                    topRatedSection
                    recentBooksSection
                }
                .padding()
            }
            .navigationTitle("Statistics")
        }
    }
    
    private var summarySection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Overview")
                .font(.headline)
            
            HStack {
                VStack(alignment: .leading) {
                    Text("Total books")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text("\(books.count)")
                        .font(.title2.bold())
                }
                
                Spacer()
                
                VStack(alignment: .leading) {
                    Text("Average rating")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text(String(format: "%.1f ★", averageRating))
                        .font(.title2.bold())
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(.thinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
    
    private var genreChartSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Books by genre")
                .font(.headline)
            
            if genreStats.isEmpty {
                Text("Not enough data to build chart.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            } else {
                Chart(genreStats) { stat in
                    SectorMark(
                        angle: .value("Count", stat.count),
                        innerRadius: .ratio(0.5),
                        angularInset: 1
                    )
                    .foregroundStyle(by: .value("Genre", stat.genre))
                }
                .frame(height: 220)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(.thinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
    
    private var topRatedSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Highest rated book")
                .font(.headline)
            
            if let top = topRatedBook {
                VStack(alignment: .leading, spacing: 4) {
                    Text(top.title)
                        .font(.title3.bold())
                    Text(top.author)
                        .foregroundStyle(.secondary)
                    Text("Rating: \(top.rating) ★")
                        .font(.subheadline)
                }
            } else {
                Text("No rated books yet.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(.thinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
    
    private var recentBooksSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Finished last month")
                .font(.headline)
            
            if booksFinishedLastMonth.isEmpty {
                Text("No books finished in the last month.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            } else {
                ForEach(booksFinishedLastMonth) { book in
                    HStack {
                        VStack(alignment: .leading) {
                            Text(book.title)
                                .font(.subheadline.bold())
                            Text(book.author)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        
                        Spacer()
                        
                        if let finishDate = book.finishDate {
                            Text(finishDate, style: .date)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .padding(.vertical, 4)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(.thinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
    
    private var averageRating: Double {
        guard !books.isEmpty else { return 0 }
        let total = books.reduce(0) { $0 + $1.rating }
        return Double(total) / Double(books.count)
    }
    
    private var genreStats: [GenreStat] {
        let counts = Dictionary(grouping: books, by: { $0.genre })
            .mapValues { $0.count }
        
        return counts.map { genre, count in
            GenreStat(genre: genre, count: count)
        }
    }
    
    private var topRatedBook: Book? {
        books.max(by: { lhs, rhs in
            if lhs.rating == rhs.rating {
                return lhs.date < rhs.date
            }
            return lhs.rating < rhs.rating
        })
    }
    
    private var booksFinishedLastMonth: [Book] {
        let calendar = Calendar.current
        guard let monthAgo = calendar.date(byAdding: .month, value: -1, to: Date()) else {
            return []
        }
        
        return books.filter { book in
            guard let finishDate = book.finishDate else { return false }
            return finishDate >= monthAgo
        }
        .sorted(by: { ($0.finishDate ?? .distantPast) > ($1.finishDate ?? .distantPast) })
    }
}

#Preview {
    StatsView()
}

