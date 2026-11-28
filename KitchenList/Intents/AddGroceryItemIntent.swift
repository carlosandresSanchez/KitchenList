import AppIntents
import SwiftData

/// "Hey Siri, add an item with Pantry" → "What do you need?" → "Eggs"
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
        KitchenListShortcuts.updateAppShortcutParameters()
        return .result(dialog: "Added \(name) to your list.")
    }
}

/// "Hey Siri, add eggs with Pantry" — the item is said in the same breath.
/// Works for items Siri already knows (see `GroceryItemQuery`).
struct QuickAddGroceryItemIntent: AppIntent {
    static let title: LocalizedStringResource = "Quick Add to Grocery List"
    static let description = IntentDescription("Adds a known item to your grocery list in one step.")

    @Parameter(title: "Item")
    var item: GroceryItemEntity

    static var parameterSummary: some ParameterSummary {
        Summary("Add \(\.$item) to the grocery list")
    }

    @MainActor
    func perform() async throws -> some IntentResult & ProvidesDialog {
        let context = SharedModelContainer.container.mainContext
        GroceryStore.add(name: item.id, in: context)
        try context.save()
        KitchenListShortcuts.updateAppShortcutParameters()
        return .result(dialog: "Added \(item.id) to your list.")
    }
}

struct KitchenListShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: QuickAddGroceryItemIntent(),
            phrases: [
                "Add \(\.$item) with \(.applicationName)",
                "\(.applicationName) add \(\.$item)",
                "Add \(\.$item) to \(.applicationName)",
                "Add \(\.$item) in \(.applicationName)",
            ],
            shortTitle: "Quick Add",
            systemImageName: "cart.fill.badge.plus"
        )
        AppShortcut(
            intent: AddGroceryItemIntent(),
            // "Add to <name>" alone gets claimed by Reminders when the name
            // sounds like a list, so lead with phrases that clearly mean "use this app".
            phrases: [
                "Add an item with \(.applicationName)",
                "Use \(.applicationName) to add an item",
                "\(.applicationName) add item",
                "Add to \(.applicationName)",
                "Add something to \(.applicationName)",
                "Add an item to \(.applicationName)",
            ],
            shortTitle: "Add Item",
            systemImageName: "cart.badge.plus"
        )
    }
}
