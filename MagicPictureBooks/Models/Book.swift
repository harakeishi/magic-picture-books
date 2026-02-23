import Foundation
import SwiftData

@Model
final class Book {
    var id: UUID
    var title: String
    var storyText: String
    @Attribute(.externalStorage) var coverImageData: Data?
    var createdAt: Date
    var updatedAt: Date
    @Relationship(deleteRule: .cascade, inverse: \Page.book) var pages: [Page]

    init(title: String, storyText: String) {
        self.id = UUID()
        self.title = title
        self.storyText = storyText
        self.createdAt = Date()
        self.updatedAt = Date()
        self.pages = []
    }
}
