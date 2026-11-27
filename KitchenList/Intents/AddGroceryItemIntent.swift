import AppIntents
import SwiftData

/// "Hey Siri, add to Groceries" → "What do you need?" → "Eggs"
struct AddGroceryItemIntent: AppIntent {
    static let title: LocalizedStringResource = "Add to Grocery List"
    static let description = IntentDescription("Adds an item to your grocery list.")

    @Parameter(title: "Item", requestValueDialog: "What do you need?")
    var name: String

    static var parameterSummary: some ParameterSummary {
        Summary("Add \(\.$name) to the grocery list")
    }

    @MainActor
    func perform() async throws -> some IntentResult & ProvidesDialog {
        let context = SharedModelContainer.container.mainContext
        GroceryStore.add(name: name, in: context)
        try context.save()
        return .result(dialog: "Added \(name) to your list.")
    }
}

struct KitchenListShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: AddGroceryItemIntent(),
            phrases: [
                "Add to \(.applicationName)",
                "Add something to \(.applicationName)",
                "Add an item to \(.applicationName)",
            ],
            shortTitle: "Add Item",
            systemImageName: "cart.badge.plus"
        )
    }
}
