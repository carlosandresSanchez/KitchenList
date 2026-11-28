import SwiftUI
import SwiftData

@main
struct KitchenListApp: App {
    init() {
        // SwiftUI has no modifier for the navigation title color, so set it once here.
        let blue = UIColor(named: "AccentColor") ?? .systemBlue
        UINavigationBar.appearance().largeTitleTextAttributes = [.foregroundColor: blue]
        UINavigationBar.appearance().titleTextAttributes = [.foregroundColor: blue]
    }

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
