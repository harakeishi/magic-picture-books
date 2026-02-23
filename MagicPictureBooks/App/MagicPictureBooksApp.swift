import SwiftUI
import SwiftData

@main
struct MagicPictureBooksApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: Book.self)
    }
}
