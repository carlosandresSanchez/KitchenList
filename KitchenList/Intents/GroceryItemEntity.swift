import AppIntents
import SwiftData

/// A grocery item name Siri can hear inside a phrase ("Add eggs with Pantry").
///
/// Siri only matches phrase parameters against values the app registered ahead
/// of time, so the query below offers everything already on (or once on) the list
/// plus a starter set of common groceries. Brand-new items still go through
/// `AddGroceryItemIntent`, which asks "What do you need?".
struct GroceryItemEntity: AppEntity {
    static let typeDisplayRepresentation: TypeDisplayRepresentation = "Grocery Item"
    static let defaultQuery = GroceryItemQuery()

    /// The item's name, as it will be added to the list.
    var id: String

    var displayRepresentation: DisplayRepresentation {
        DisplayRepresentation(title: "\(id)")
    }
}

struct GroceryItemQuery: EntityStringQuery {
    func entities(for identifiers: [String]) async throws -> [GroceryItemEntity] {
        identifiers.map(GroceryItemEntity.init(id:))
    }

    /// Anything typed in the Shortcuts app is a valid item.
    func entities(matching string: String) async throws -> [GroceryItemEntity] {
        let name = string.trimmingCharacters(in: .whitespacesAndNewlines)
        return name.isEmpty ? [] : [GroceryItemEntity(id: name)]
    }

    func suggestedEntities() async throws -> [GroceryItemEntity] {
        await MainActor.run {
            knownNames(in: SharedModelContainer.container.mainContext)
        }
        .map(GroceryItemEntity.init(id:))
    }

    /// Items the user has added before, then common groceries, without duplicates.
    @MainActor
    private func knownNames(in context: ModelContext) -> [String] {
        let saved = ((try? context.fetch(FetchDescriptor<GroceryItem>())) ?? []).map(\.name)
        var seen = Set<String>()
        return (saved + Self.commonItems).filter { seen.insert($0.lowercased()).inserted }
    }

    private static let commonItems = [
        "milk", "eggs", "bread", "butter", "cheese", "yogurt", "cream",
        "bananas", "apples", "avocados", "tomatoes", "onions", "garlic", "potatoes",
        "lettuce", "spinach", "carrots", "limes", "lemons", "cilantro", "strawberries",
        "chicken", "ground beef", "bacon", "ham", "salmon", "tuna", "shrimp",
        "tortillas", "bagels", "rice", "pasta", "beans", "flour", "sugar", "salt",
        "olive oil", "cereal", "oats", "peanut butter", "honey", "salsa",
        "coffee", "tea", "juice", "water", "soda", "beer", "wine",
        "ice cream", "frozen pizza", "paper towels", "toilet paper", "trash bags",
        "dish soap", "detergent", "shampoo", "toothpaste",
        "leche", "huevos", "pan", "queso", "mantequilla", "crema", "aguacates",
        "jitomates", "cebollas", "limones", "plátanos", "pollo", "carne", "arroz",
        "frijoles", "tortillas de harina", "café", "jugo", "agua", "cerveza", "jabón",
    ]
}
