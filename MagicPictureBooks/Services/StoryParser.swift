import Foundation

enum StoryParser {
    /// 物語テキストをページ単位に分割する
    /// 目標: 3〜10ページに分割
    static func splitIntoPages(story: String) -> [String] {
        let trimmed = story.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return [] }

        // まず段落（空行区切り）で分割を試みる
        let paragraphs = trimmed
            .components(separatedBy: "\n\n")
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }

        if paragraphs.count >= 3 && paragraphs.count <= 10 {
            return paragraphs
        }

        // 段落が少なすぎる場合: 文単位で分割してグルーピング
        if paragraphs.count < 3 {
            let sentences = splitIntoSentences(trimmed)

            if sentences.count < 3 {
                return sentences.isEmpty ? [trimmed] : sentences
            }

            return groupItems(sentences, targetGroups: min(max(sentences.count / 2, 3), 8))
        }

        // 段落が多すぎる場合: グルーピング
        return groupItems(paragraphs, targetGroups: 8)
    }

    /// 日本語・英語の文末記号で文に分割
    private static func splitIntoSentences(_ text: String) -> [String] {
        var sentences: [String] = []
        var current = ""

        for char in text {
            current.append(char)
            if "。.！!？?".contains(char) {
                let trimmed = current.trimmingCharacters(in: .whitespacesAndNewlines)
                if !trimmed.isEmpty {
                    sentences.append(trimmed)
                }
                current = ""
            }
        }

        let remaining = current.trimmingCharacters(in: .whitespacesAndNewlines)
        if !remaining.isEmpty {
            if let last = sentences.last {
                sentences[sentences.count - 1] = last + remaining
            } else {
                sentences.append(remaining)
            }
        }

        return sentences
    }

    /// アイテムを目標グループ数にグルーピング
    private static func groupItems(_ items: [String], targetGroups: Int) -> [String] {
        let groupSize = max(1, items.count / targetGroups)
        var pages: [String] = []

        for i in stride(from: 0, to: items.count, by: groupSize) {
            let end = min(i + groupSize, items.count)
            let pageText = items[i..<end].joined(separator: "\n")
            pages.append(pageText)
        }

        // 最後のページが短すぎたら前のページに結合
        if pages.count > 1,
           let last = pages.last, last.count < 20,
           let secondLast = pages.dropLast().last
        {
            pages[pages.count - 2] = secondLast + "\n" + last
            pages.removeLast()
        }

        return pages
    }
}
