import SwiftData
import SwiftUI

struct BookSearchView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var selectedBook: Book?
    
    @State private var query: String = ""
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var results: [GoogleBookVolume] = []
    
    var body: some View {
        NavigationStack {
            VStack {
                Form {
                    Section("Book search") {
                        TextField("ISBN or title", text: $query)
                            .textInputAutocapitalization(.words)
                            .disableAutocorrection(true)
                            .onSubmit {
                                Task { await performSearch() }
                            }
                        
                        Button {
                            Task { await performSearch() }
                        } label: {
                            if isLoading {
                                ProgressView()
                            } else {
                                Label("Search", systemImage: "magnifyingglass")
                            }
                        }
                        .disabled(query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || isLoading)
                    }
                    
                    if let errorMessage {
                        Section {
                            Text(errorMessage)
                                .foregroundStyle(.red)
                                .font(.caption)
                        }
                    }
                }
                .frame(maxHeight: 220)
                
                List(results) { volume in
                    VStack(alignment: .leading, spacing: 6) {
                        HStack(alignment: .top, spacing: 12) {
                            if let url = volume.volumeInfo.thumbnailURL {
                                AsyncImage(url: url) { phase in
                                    switch phase {
                                    case .empty:
                                        ProgressView()
                                    case .success(let image):
                                        image
                                            .resizable()
                                            .scaledToFill()
                                    case .failure:
                                        Image(systemName: "book")
                                            .resizable()
                                            .scaledToFit()
                                            .foregroundStyle(.secondary)
                                    @unknown default:
                                        EmptyView()
                                    }
                                }
                                .frame(width: 50, height: 75)
                                .clipShape(.rect(cornerRadius: 6))
                            } else {
                                Image(systemName: "book")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 40, height: 60)
                                    .foregroundStyle(.secondary)
                            }
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Text(volume.volumeInfo.title ?? "Untitled")
                                    .font(.headline)
                                
                                if let authors = volume.volumeInfo.authors, !authors.isEmpty {
                                    Text(authors.joined(separator: ", "))
                                        .font(.subheadline)
                                        .foregroundStyle(.secondary)
                                }
                                
                                if let description = volume.volumeInfo.description {
                                    Text(description)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                        .lineLimit(3)
                                }
                                
                                HStack {
                                    if let pageCount = volume.volumeInfo.pageCount {
                                        Text("\(pageCount) pages")
                                            .font(.caption2)
                                            .foregroundStyle(.secondary)
                                    }
                                    
                                    if let rating = volume.volumeInfo.averageRating {
                                        Text(String(format: "%.1f ★", rating))
                                            .font(.caption2)
                                            .foregroundStyle(.secondary)
                                    }
                                }
                            }
                        }
                        
                        HStack {
                            Spacer()
                            Button {
                                addToLibrary(volume)
                            } label: {
                                Label("Add to library", systemImage: "plus")
                            }
                            .buttonStyle(.borderedProminent)
                        }
                        .padding(.top, 4)
                    }
                    .padding(.vertical, 4)
                }
            }
            .navigationTitle("Book search")
            .navigationDestination(item: $selectedBook) { book in
                DetailView(book: book)
            }
        }
    }
    
    private func performSearch() async {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        
        await MainActor.run {
            isLoading = true
            errorMessage = nil
            results = []
        }
        
        do {
            let fetched = try await GoogleBooksAPI.searchBooks(matching: trimmed)
            await MainActor.run {
                self.results = fetched
                self.isLoading = false
            }
        } catch {
            await MainActor.run {
                self.errorMessage = "Failed to load results: \(error.localizedDescription)"
                self.isLoading = false
            }
        }
    }
    
    private func addToLibrary(_ volume: GoogleBookVolume) {
        let info = volume.volumeInfo
        
        let title = info.title ?? "Untitled"
        let author = info.authors?.joined(separator: ", ") ?? "Unknown author"
        let genre = info.categories?.first ?? "Unknown"
        let description = info.description ?? ""
        let rating = Int((info.averageRating ?? 0).rounded())
        let totalPages = info.pageCount ?? 0
        
        let newBook = Book(
            title: title,
            author: author,
            genre: genre,
            review: description,
            rating: max(1, min(rating, 5)),
            totalPages: totalPages,
            currentPage: 0,
            startDate: .now,
            finishDate: nil
        )
        
        modelContext.insert(newBook)
        selectedBook = newBook
    }
}

struct GoogleBooksResponse: Decodable {
    let items: [GoogleBookVolume]?
}

struct GoogleBookVolume: Decodable, Identifiable {
    let id: String
    let volumeInfo: GoogleBookVolumeInfo
}

struct GoogleBookVolumeInfo: Decodable {
    let title: String?
    let authors: [String]?
    let description: String?
    let categories: [String]?
    let pageCount: Int?
    let averageRating: Double?
    let imageLinks: GoogleBookImageLinks?
    
    var thumbnailURL: URL? {
        guard let urlString = imageLinks?.thumbnail else { return nil }
        return URL(string: urlString)
    }
}

struct GoogleBookImageLinks: Decodable {
    let smallThumbnail: String?
    let thumbnail: String?
}

enum GoogleBooksAPI {
    static func searchBooks(matching query: String) async throws -> [GoogleBookVolume] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return [] }
        
        let isISBN = CharacterSet.decimalDigits.isSuperset(of: CharacterSet(charactersIn: trimmed.replacingOccurrences(of: "-", with: "")))
        let queryParam: String
        if isISBN {
            queryParam = "isbn:\(trimmed)"
        } else {
            let encoded = trimmed.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? trimmed
            queryParam = "intitle:\(encoded)"
        }
        
        let urlString = "https://www.googleapis.com/books/v1/volumes?q=\(queryParam)&maxResults=20"
        guard let url = URL(string: urlString) else {
            throw URLError(.badURL)
        }
        
        let (data, response) = try await URLSession.shared.data(from: url)
        guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
            throw URLError(.badServerResponse)
        }
        
        let decoded = try JSONDecoder().decode(GoogleBooksResponse.self, from: data)
        return decoded.items ?? []
    }
}

#Preview {
    BookSearchView()
}

