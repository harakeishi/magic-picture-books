import SwiftUI
import SwiftData

struct CreateBookView: View {
    @Environment(\.modelContext) private var modelContext

    @State private var title = ""
    @State private var storyText = ""
    @State private var isGenerating = false
    @State private var generatedBook: Book?
    @State private var showViewer = false
    @State private var completedPages = 0
    @State private var totalPages = 0
    @State private var errorMessage: String?
    @State private var showError = false

    var body: some View {
        NavigationStack {
            Form {
                titleSection
                storySection
                generateButton
                if isGenerating { progressSection }
            }
            .navigationTitle("絵本をつくる")
            .navigationDestination(isPresented: $showViewer) {
                if let book = generatedBook {
                    BookViewerView(book: book)
                }
            }
            .alert("エラー", isPresented: $showError) {
                Button("OK") {}
            } message: {
                Text(errorMessage ?? "不明なエラーが発生しました")
            }
        }
    }

    // MARK: - Sections

    private var titleSection: some View {
        Section {
            TextField("絵本のタイトルを入力", text: $title)
                .font(.title3)
        } header: {
            Text("タイトル")
        }
    }

    private var storySection: some View {
        Section {
            TextEditor(text: $storyText)
                .frame(minHeight: 200)
        } header: {
            Text("物語")
        } footer: {
            Text("段落ごとに空行で区切ると、きれいにページ分割されます")
        }
    }

    private var generateButton: some View {
        Section {
            Button(action: startGeneration) {
                HStack {
                    Spacer()
                    if isGenerating {
                        ProgressView()
                            .padding(.trailing, 8)
                        Text("生成中...")
                    } else {
                        Image(systemName: "wand.and.stars")
                        Text("絵本を生成")
                    }
                    Spacer()
                }
                .font(.headline)
                .padding(.vertical, 4)
            }
            .disabled(title.isEmpty || storyText.isEmpty || isGenerating)
        }
    }

    private var progressSection: some View {
        Section("進捗") {
            VStack(alignment: .leading, spacing: 8) {
                ProgressView(
                    value: Double(completedPages),
                    total: Double(max(totalPages, 1))
                )
                .tint(.blue)

                Text("\(completedPages) / \(totalPages) ページの画像を生成済み")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }

    // MARK: - Generation

    private func startGeneration() {
        guard let apiKey = UserDefaults.standard.string(forKey: "openai_api_key"),
              !apiKey.isEmpty
        else {
            errorMessage = "設定画面でOpenAI APIキーを入力してください"
            showError = true
            return
        }

        let pages = StoryParser.splitIntoPages(story: storyText)
        guard !pages.isEmpty else {
            errorMessage = "物語を分割できませんでした。テキストを確認してください。"
            showError = true
            return
        }

        isGenerating = true
        totalPages = pages.count
        completedPages = 0

        let book = Book(title: title, storyText: storyText)
        modelContext.insert(book)

        Task {
            await generatePages(book: book, pageTexts: pages, apiKey: apiKey)
        }
    }

    private func generatePages(book: Book, pageTexts: [String], apiKey: String) async {
        let service = OpenAIService(apiKey: apiKey)

        do {
            for (index, pageText) in pageTexts.enumerated() {
                let prompt = Self.buildImagePrompt(
                    pageText: pageText,
                    pageNumber: index + 1,
                    totalPages: pageTexts.count,
                    bookTitle: book.title
                )

                let imageData = try await service.generateImage(prompt: prompt)

                let page = Page(
                    pageNumber: index + 1,
                    text: pageText,
                    imagePrompt: prompt
                )
                page.imageData = imageData
                page.book = book
                book.pages.append(page)

                if index == 0 {
                    book.coverImageData = imageData
                }

                completedPages = index + 1
            }

            book.updatedAt = Date()
            try modelContext.save()

            generatedBook = book
            showViewer = true
            resetForm()
        } catch {
            errorMessage = error.localizedDescription
            showError = true
            modelContext.delete(book)
            isGenerating = false
            completedPages = 0
            totalPages = 0
        }
    }

    private func resetForm() {
        title = ""
        storyText = ""
        isGenerating = false
        completedPages = 0
        totalPages = 0
    }

    static func buildImagePrompt(
        pageText: String,
        pageNumber: Int,
        totalPages: Int,
        bookTitle: String
    ) -> String {
        """
        Children's picture book illustration. Style: warm watercolor with soft \
        digital coloring, gentle and whimsical, suitable for ages 3-8.

        Book: "\(bookTitle)" (page \(pageNumber) of \(totalPages))

        Scene to illustrate:
        \(pageText)

        Requirements: No text or letters in the image. Full-page illustration \
        with rich colors and expressive characters.
        """
    }
}

#Preview {
    CreateBookView()
        .modelContainer(for: Book.self, inMemory: true)
}
