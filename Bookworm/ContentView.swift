//
//  ContentView.swift
//  Bookworm
//
//  Created by Арина Петрожицкая on 26.12.25.
//
import SwiftData
import SwiftUI

struct ContentView: View {
    @Environment(\.modelContext) var modelContext
    @Query(sort: [SortDescriptor(\Book.title), SortDescriptor(\Book.author)]) var books: [Book]
    
    @State private var showingAddScreen = false
    @State private var searchText = ""
    @State private var selectedGenre: String = "All genres"
    @State private var minimumRating: Int = 1
    @State private var showOnlyFavorites = false
    
    var body: some View {
        NavigationStack{
            VStack {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Menu {
                            ForEach(availableGenres, id: \.self) { genre in
                                Button {
                                    selectedGenre = genre
                                } label: {
                                    Label(genre, systemImage: selectedGenre == genre ? "checkmark" : "")
                                }
                            }
                        } label: {
                            Label(selectedGenre, systemImage: "line.3.horizontal.decrease.circle")
                        }
                        
                        Spacer()
                        
                        Toggle("Favorites only", isOn: $showOnlyFavorites)
                            .toggleStyle(.switch)
                    }
                    
                    HStack {
                        Text("Min rating: \(minimumRating)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        
                        Slider(
                            value: Binding(
                                get: { Double(minimumRating) },
                                set: { minimumRating = Int($0) }
                            ),
                            in: 1...5,
                            step: 1
                        )
                    }
                }
                .padding(.horizontal)
                .padding(.top, 8)
                
                List{
                    ForEach(filteredBooks) { book in
                        NavigationLink(value: book){
                            HStack{
                                EmojiRatingView(rating: book.rating)
                                    .font(.largeTitle)
                                
                                VStack(alignment: .leading){
                                    Text(book.title)
                                        .font(.headline)
                                        .foregroundStyle(book.rating < 2 ? .red : .black)
                                    
                                    Text(book.author)
                                        .foregroundStyle(.secondary)
                                    
                                    Text(book.readingStatus.displayName)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                                
                                Spacer()
                                
                                Image(systemName: book.isFavorite ? "heart.fill" : "heart")
                                    .foregroundStyle(book.isFavorite ? .red : .secondary)
                            }
                        }
                    }
                    .onDelete(perform: deleteBooks)
                }
            }
            .navigationTitle("Booksworm")
            .navigationDestination(for: Book.self){ book in
                DetailView(book: book)
            }
            .searchable(text: $searchText, placement: .navigationBarDrawer, prompt: "Title or author")
            .toolbar {
                ToolbarItem(placement: .topBarLeading){
                    EditButton()
                }
                ToolbarItem(placement: .topBarTrailing){
                    Button("Add Book", systemImage: "plus"){
                        showingAddScreen.toggle()
                    }
                }
            }
            .sheet(isPresented: $showingAddScreen){
                AddBookView()
            }
            .animation(.easeInOut, value: filteredBooks)
        }
    }
    
    private var availableGenres: [String] {
        let genres = Set(books.map { $0.genre })
        return ["All genres"] + genres.sorted()
    }
    
    private var filteredBooks: [Book] {
        books.filter { book in
            if showOnlyFavorites && !book.isFavorite {
                return false
            }
            
            if selectedGenre != "All genres" && book.genre != selectedGenre {
                return false
            }
            
            if book.rating < minimumRating {
                return false
            }
            
            if !searchText.isEmpty {
                let query = searchText.lowercased()
                let title = book.title.lowercased()
                let author = book.author.lowercased()
                
                if !title.contains(query) && !author.contains(query) {
                    return false
                }
            }
            
            return true
        }
    }
    
    func deleteBooks(at offsets: IndexSet) {
        withAnimation {
            for offset in offsets {
                let book = books[offset]
                modelContext.delete(book)
            }
        }
    }
}

#Preview {
    ContentView()
}
