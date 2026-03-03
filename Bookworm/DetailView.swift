//
//  DetailView.swift
//  Bookworm
//
//  Created by Арина Петрожицкая on 26.12.25.
//
import SwiftData
import SwiftUI

struct DetailView: View {
    private enum ActiveSheet: String, Identifiable {
        case editBook
        case noteEditor
        
        var id: String { rawValue }
    }
    
    @Environment(\.modelContext) var modelContext
    @Environment(\.dismiss) var dismiss
    @State private var showingDeletingAlert = false
    @State private var activeSheet: ActiveSheet?
    @State private var editingNote: Note?
    
    let book: Book
    
    private var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .long
        formatter.timeStyle = .short
        return formatter.string(from: book.date)
    }
    
    var body: some View {
        ScrollView{
            ZStack(alignment: .bottomTrailing){
                Image(book.genre)
                    .resizable()
                    .scaledToFit()
                
                Text(book.genre.uppercased())
                    .fontWeight(.black)
                    .padding(8)
                    .foregroundStyle(.white)
                    .background(.black.opacity(0.75))
                    .clipShape(.capsule)
                    .offset(x: -5, y: -5)
            }
            
            Text(book.author)
                .font(.title)
                .foregroundStyle(.secondary)
            
            VStack(alignment: .leading, spacing: 12) {
                Label(book.readingStatus.displayName, systemImage: "book")
                    .font(.headline)
                
                Picker("Reading status", selection: Binding(
                    get: { book.readingStatus },
                    set: { newValue in book.readingStatus = newValue }
                )) {
                    ForEach(ReadingStatus.allCases) { status in
                        Text(status.displayName).tag(status)
                    }
                }
                .pickerStyle(.segmented)
            }
            .padding(.horizontal)
            .padding(.bottom, 8)

            VStack(alignment: .leading, spacing: 12) {
                Text("Reading progress")
                    .font(.headline)
                
                HStack {
                    ProgressView(value: book.progress)
                        .tint(.blue)
                    
                    Text(progressText)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .frame(width: 50, alignment: .trailing)
                }
                
                HStack(spacing: 12) {
                    TextField(
                        "Total pages",
                        value: Binding(
                            get: { max(0, book.totalPages) },
                            set: { newValue in
                                book.totalPages = max(0, newValue)
                                if book.currentPage > book.totalPages {
                                    book.currentPage = book.totalPages
                                }
                            }
                        ),
                        formatter: intFormatter
                    )
                    .keyboardType(.numberPad)
                    
                    TextField(
                        "Current page",
                        value: Binding(
                            get: { max(0, min(book.currentPage, max(book.totalPages, 0))) },
                            set: { newValue in
                                let clamped = max(0, newValue)
                                book.currentPage = min(clamped, max(book.totalPages, 0))
                            }
                        ),
                        formatter: intFormatter
                    )
                    .keyboardType(.numberPad)
                }
            }
            .padding(.horizontal)
            .padding(.bottom, 8)

            VStack(alignment: .leading, spacing: 8) {
                Text("Reading dates")
                    .font(.headline)

                DatePicker(
                    "Start",
                    selection: Binding(
                        get: { book.startDate },
                        set: { newValue in book.startDate = newValue }
                    ),
                    displayedComponents: .date
                )

                DatePicker(
                    "Finish",
                    selection: Binding(
                        get: { book.finishDate ?? Date() },
                        set: { newValue in book.finishDate = newValue }
                    ),
                    displayedComponents: .date
                )

                if let durationText = readingDurationText {
                    Text("Reading time: \(durationText)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .padding(.horizontal)
            .padding(.bottom, 8)

            HStack{
                Text("Date of adding")
                    .font(.headline)
                
                Text(formattedDate)
                    .foregroundStyle(.secondary)
            }
            
            Text(book.review)
                .padding()
            
            RatingView(rating: .constant(book.rating))
                .font(.largeTitle)
            
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("Заметки и цитаты")
                        .font(.headline)
                    Spacer()
                    Button {
                        editingNote = nil
                        activeSheet = .noteEditor
                    } label: {
                        Label("Добавить", systemImage: "plus")
                            .labelStyle(.iconOnly)
                    }
                }
                
                if book.notes.isEmpty {
                    Text("Пока нет заметок")
                        .foregroundStyle(.secondary)
                        .font(.subheadline)
                } else {
                    ForEach(book.notes.sorted(by: { $0.createdAt < $1.createdAt })) { note in
                        Button {
                            editingNote = note
                            activeSheet = .noteEditor
                        } label: {
                            HStack(alignment: .top, spacing: 8) {
                                if note.isQuote {
                                    Image(systemName: "quote.bubble")
                                        .foregroundStyle(.blue)
                                } else {
                                    Image(systemName: "note.text")
                                        .foregroundStyle(.secondary)
                                }
                                
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(note.text)
                                        .lineLimit(3)
                                    
                                    HStack(spacing: 12) {
                                        if note.page > 0 {
                                            Text("стр. \(note.page)")
                                        }
                                        
                                        Text(note.createdAt, style: .date)
                                    }
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                }
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .padding()
        }
        .navigationTitle(book.title)
        .navigationBarTitleDisplayMode(.inline)
        .scrollBounceBehavior(.basedOnSize)
        .alert("Delete book", isPresented: $showingDeletingAlert){
            Button("Delete", role: .destructive, action: deleteBook)
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Are you sure?")
        }
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    withAnimation(.spring()) {
                        book.isFavorite.toggle()
                    }
                } label: {
                    Image(systemName: book.isFavorite ? "heart.fill" : "heart")
                        .foregroundStyle(book.isFavorite ? .red : .secondary)
                }
            }
            
            ToolbarItem(placement: .topBarTrailing) {
                Button("Edit", systemImage: "pencil") {
                    activeSheet = .editBook
                }
            }
            
            ToolbarItem(placement: .topBarTrailing) {
                Button("Delete this book", systemImage: "trash"){
                    showingDeletingAlert = true
                }
            }
        }
        .sheet(item: $activeSheet) { sheet in
            switch sheet {
            case .editBook:
                EditBookView(book: book)
            case .noteEditor:
                NoteEditView(book: book, note: editingNote)
            }
        }
    }
    
    private var progressFormatter: NumberFormatter {
        let formatter = NumberFormatter()
        formatter.numberStyle = .percent
        formatter.maximumFractionDigits = 0
        return formatter
    }
    
    private var intFormatter: NumberFormatter {
        let formatter = NumberFormatter()
        formatter.numberStyle = .none
        formatter.maximumFractionDigits = 0
        return formatter
    }
    
    private var progressText: String {
        guard book.totalPages > 0 else { return "0%" }
        let value = book.progress
        return progressFormatter.string(from: NSNumber(value: value)) ?? "0%"
    }
    
    private var readingDurationText: String? {
        guard let interval = book.readingDuration else { return nil }
        let days = Int(interval / 86_400)
        if days > 0 {
            return "\(days) d."
        }
        let hours = Int(interval / 3_600)
        if hours > 0 {
            return "\(hours) h."
        }
        let minutes = Int(interval / 60)
        return "\(minutes) min."
    }
    
    func deleteBook(){
        withAnimation {
            modelContext.delete(book)
            dismiss()
        }
    }
}

#Preview {
    do{
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: Book.self, configurations: config)
        let example = Book(title: "Test Book", author: "Test Author", genre: "Fantasy", review: "This was a great book; I really enjoyed it", rating: 4, date: Date.now)
        
        return DetailView(book: example)
            .modelContainer(container)
    } catch {
        return Text("Failed to create preview: \(error.localizedDescription)")
    }
}
