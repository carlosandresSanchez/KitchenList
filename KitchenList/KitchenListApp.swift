import SwiftUI
import SwiftData

@main
struct KitchenListApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(SharedModelContainer.container)
    }
}

/// One container shared by the UI and the Siri / Shortcuts intent,
/// so items added by voice show up in the list immediately.
enum SharedModelContainer {
    @MainActor
    static let container: ModelContainer = {
        do {
            return try ModelContainer(for: GroceryItem.self)
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()
}
