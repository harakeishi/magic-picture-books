import SwiftUI
import SwiftData

struct BookViewerView: View {
    let book: Book

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    @State private var currentPage = 0
    @State private var showDeleteAlert = false
    @State private var editingTitle: String = ""
    @State private var showEditAlert = false

    private var sortedPages: [Page] {
        book.pages.sorted { $0.pageNumber < $1.pageNumber }
    }

    var body: some View {
        ZStack {
            Color(.systemGroupedBackground)
                .ignoresSafeArea()

            if sortedPages.isEmpty {
                ContentUnavailableView(
                    "ページがありません",
                    systemImage: "doc",
                    description: Text("この絵本にはまだページがありません")
                )
            } else {
                pageViewer
            }
        }
        .navigationTitle(book.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar { toolbarContent }
        .alert("タイトルを編集", isPresented: $showEditAlert) {
            TextField("タイトル", text: $editingTitle)
            Button("保存") {
                book.title = editingTitle
                book.updatedAt = Date()
            }
            Button("キャンセル", role: .cancel) {}
        }
        .alert("この絵本を削除しますか？", isPresented: $showDeleteAlert) {
            Button("削除", role: .destructive) {
                modelContext.delete(book)
                dismiss()
            }
            Button("キャンセル", role: .cancel) {}
        } message: {
            Text("「\(book.title)」を削除すると元に戻せません。")
        }
    }

    // MARK: - Page Viewer

    private var pageViewer: some View {
        VStack(spacing: 0) {
            TabView(selection: $currentPage) {
                ForEach(Array(sortedPages.enumerated()), id: \.element.id) { index, page in
                    PageView(page: page)
                        .tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))

            pageIndicator
        }
    }

    private var pageIndicator: some View {
        HStack {
            Button {
                withAnimation { currentPage = max(0, currentPage - 1) }
            } label: {
                Image(systemName: "chevron.left")
            }
            .disabled(currentPage == 0)

            Spacer()

            Text("\(currentPage + 1) / \(sortedPages.count)")
                .font(.subheadline)
                .monospacedDigit()
                .foregroundStyle(.secondary)

            Spacer()

            Button {
                withAnimation { currentPage = min(sortedPages.count - 1, currentPage + 1) }
            } label: {
                Image(systemName: "chevron.right")
            }
            .disabled(currentPage >= sortedPages.count - 1)
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 12)
        .background(.ultraThinMaterial)
    }

    // MARK: - Toolbar

    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        ToolbarItem(placement: .topBarTrailing) {
            Menu {
                Button {
                    editingTitle = book.title
                    showEditAlert = true
                } label: {
                    Label("タイトルを編集", systemImage: "pencil")
                }

                Divider()

                Button(role: .destructive) {
                    showDeleteAlert = true
                } label: {
                    Label("絵本を削除", systemImage: "trash")
                }
            } label: {
                Image(systemName: "ellipsis.circle")
            }
        }
    }
}

// MARK: - Page View

struct PageView: View {
    let page: Page

    var body: some View {
        GeometryReader { geometry in
            ScrollView {
                VStack(spacing: 0) {
                    imageArea(height: geometry.size.height * 0.6, width: geometry.size.width)
                    textArea
                }
            }
            .scrollIndicators(.hidden)
        }
    }

    private func imageArea(height: CGFloat, width: CGFloat) -> some View {
        Group {
            if let imageData = page.imageData,
               let uiImage = UIImage(data: imageData)
            {
                Image(uiImage: uiImage)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(maxWidth: width)
                    .frame(minHeight: height)
            } else {
                Rectangle()
                    .fill(Color.gray.opacity(0.15))
                    .frame(height: height)
                    .overlay {
                        VStack(spacing: 8) {
                            Image(systemName: "photo")
                                .font(.largeTitle)
                            Text("画像なし")
                                .font(.caption)
                        }
                        .foregroundStyle(.secondary)
                    }
            }
        }
    }

    private var textArea: some View {
        Text(page.text)
            .font(.body)
            .lineSpacing(6)
            .padding(20)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color(.systemBackground))
    }
}

#Preview {
    NavigationStack {
        BookViewerView(
            book: Book(title: "サンプル絵本", storyText: "むかしむかし...")
        )
    }
    .modelContainer(for: Book.self, inMemory: true)
}
