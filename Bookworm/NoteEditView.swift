import SwiftData
import SwiftUI

struct NoteEditView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    let book: Book
    let note: Note?
    
    @State private var text: String
    @State private var page: String
    @State private var isQuote: Bool
    
    init(book: Book, note: Note? = nil) {
        self.book = book
        self.note = note
        _text = State(initialValue: note?.text ?? "")
        _page = State(initialValue: note.map { String($0.page) } ?? "")
        _isQuote = State(initialValue: note?.isQuote ?? false)
    }
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Text") {
                    TextEditor(text: $text)
                        .frame(minHeight: 120)
                }
                
                Section("Additional") {
                    TextField("Page", text: $page)
                        .keyboardType(.numberPad)
                    
                    Toggle("This is a quote", isOn: $isQuote)
                }
            }
            .navigationTitle(note == nil ? "New note" : "Edit note")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", action: save)
                        .disabled(text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }
    
    private func save() {
        let pageNumber = Int(page) ?? 0
        
        if let note {
            note.text = text
            note.page = pageNumber
            note.isQuote = isQuote
        } else {
            let newNote = Note(
                text: text,
                createdAt: .now,
                page: pageNumber,
                isQuote: isQuote,
                book: book
            )
            modelContext.insert(newNote)
            book.notes.append(newNote)
        }
        
        dismiss()
    }
}

#Preview {
    do {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: Book.self, Note.self, configurations: config)
        let exampleBook = Book(
            title: "Sample book",
            author: "Author",
            genre: "Fantasy",
            review: "Great book",
            rating: 5
        )
        
        return NoteEditView(book: exampleBook)
            .modelContainer(container)
    } catch {
        return Text("Failed to create preview: \(error.localizedDescription)")
    }
}

