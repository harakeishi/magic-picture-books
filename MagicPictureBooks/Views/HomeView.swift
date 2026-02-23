import SwiftUI
import SwiftData

struct HomeView: View {
    @Query(sort: \Book.updatedAt, order: .reverse) private var books: [Book]
    @Environment(\.modelContext) private var modelContext

    @State private var bookToEdit: Book?
    @State private var editingTitle = ""
    @State private var showEditAlert = false
    @State private var bookToDelete: Book?
    @State private var showDeleteAlert = false

    private let columns = [
        GridItem(.flexible(), spacing: 16),
        GridItem(.flexible(), spacing: 16),
    ]

    var body: some View {
        NavigationStack {
            Group {
                if books.isEmpty {
                    emptyStateView
                } else {
                    bookGridView
                }
            }
            .navigationTitle("ライブラリ")
            .navigationDestination(for: Book.self) { book in
                BookViewerView(book: book)
            }
            .alert("タイトルを編集", isPresented: $showEditAlert) {
                TextField("タイトル", text: $editingTitle)
                Button("保存") {
                    if let book = bookToEdit {
                        book.title = editingTitle
                        book.updatedAt = Date()
                    }
                }
                Button("キャンセル", role: .cancel) {}
            }
            .alert("この絵本を削除しますか？", isPresented: $showDeleteAlert) {
                Button("削除", role: .destructive) {
                    if let book = bookToDelete {
                        modelContext.delete(book)
                    }
                }
                Button("キャンセル", role: .cancel) {}
            } message: {
                if let book = bookToDelete {
                    Text("「\(book.title)」を削除すると元に戻せません。")
                }
            }
        }
    }

    // MARK: - Subviews

    private var emptyStateView: some View {
        ContentUnavailableView(
            "絵本がありません",
            systemImage: "book.closed",
            description: Text("「つくる」タブから新しい絵本を作りましょう")
        )
    }

    private var bookGridView: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: 16) {
                ForEach(books) { book in
                    NavigationLink(value: book) {
                        BookCardView(book: book)
                    }
                    .contextMenu {
                        Button {
                            bookToEdit = book
                            editingTitle = book.title
                            showEditAlert = true
                        } label: {
                            Label("タイトルを編集", systemImage: "pencil")
                        }

                        Button(role: .destructive) {
                            bookToDelete = book
                            showDeleteAlert = true
                        } label: {
                            Label("削除", systemImage: "trash")
                        }
                    }
                }
            }
            .padding()
        }
    }
}

// MARK: - Book Card

struct BookCardView: View {
    let book: Book

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            coverImage
            bookInfo
        }
    }

    private var coverImage: some View {
        Group {
            if let imageData = book.coverImageData,
               let uiImage = UIImage(data: imageData)
            {
                Image(uiImage: uiImage)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
            } else {
                Rectangle()
                    .fill(
                        LinearGradient(
                            colors: [.purple.opacity(0.3), .blue.opacity(0.3)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .overlay {
                        Image(systemName: "book.closed")
                            .font(.system(size: 36))
                            .foregroundStyle(.secondary)
                    }
            }
        }
        .frame(height: 200)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .shadow(color: .black.opacity(0.1), radius: 4, y: 2)
    }

    private var bookInfo: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(book.title)
                .font(.subheadline.weight(.semibold))
                .lineLimit(2)
                .foregroundStyle(.primary)
                .multilineTextAlignment(.leading)

            HStack(spacing: 4) {
                Text("\(book.pages.count)ページ")
                Text("・")
                Text(book.createdAt, style: .date)
            }
            .font(.caption2)
            .foregroundStyle(.secondary)
        }
    }
}

#Preview {
    HomeView()
        .modelContainer(for: Book.self, inMemory: true)
}
