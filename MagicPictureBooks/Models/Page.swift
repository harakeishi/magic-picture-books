import Foundation
import SwiftData

@Model
final class Page {
    var id: UUID
    var pageNumber: Int
    var text: String
    @Attribute(.externalStorage) var imageData: Data?
    var imagePrompt: String
    var book: Book?

    init(pageNumber: Int, text: String, imagePrompt: String) {
        self.id = UUID()
        self.pageNumber = pageNumber
        self.text = text
        self.imagePrompt = imagePrompt
    }
}
