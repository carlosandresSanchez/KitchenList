import Foundation

/// Aisles, in the rough order you walk a store.
enum GroceryCategory: String, CaseIterable, Codable, Identifiable {
    case produce, bakery, meat, dairy, pantry, frozen, beverages, household, other

    var id: String { rawValue }

    var title: String {
        switch self {
        case .produce: "Produce"
        case .bakery: "Bakery"
        case .meat: "Meat & Seafood"
        case .dairy: "Dairy & Eggs"
        case .pantry: "Pantry"
        case .frozen: "Frozen"
        case .beverages: "Drinks"
        case .household: "Household"
        case .other: "Other"
        }
    }

    var symbol: String {
        switch self {
        case .produce: "carrot"
        case .bakery: "birthday.cake"
        case .meat: "fish"
        case .dairy: "cup.and.saucer"
        case .pantry: "cabinet"
        case .frozen: "snowflake"
        case .beverages: "waterbottle"
        case .household: "house"
        case .other: "bag"
        }
    }

    var sortOrder: Int { Self.allCases.firstIndex(of: self) ?? 0 }

    /// Best-effort aisle guess from the item name (English + Spanish).
    /// Long-press an item in the app to change it.
    static func guess(for name: String) -> GroceryCategory {
        let lower = name.lowercased()
        let words = Set(lower.split(whereSeparator: { !$0.isLetter }).map(String.init))

        func matches(_ keyword: String) -> Bool {
            if keyword.contains(" ") { return lower.contains(keyword) }
            return words.contains(keyword)
                || words.contains(keyword + "s")
                || words.contains(keyword + "es")
        }

        // Multi-word phrases win first ("peanut butter" is pantry, not dairy).
        for (category, keywords) in keywords
        where keywords.contains(where: { $0.contains(" ") && matches($0) }) {
            return category
        }
        for (category, keywords) in keywords where keywords.contains(where: matches) {
            return category
        }
        return .other
    }

    // Checked in order, so "ice cream" lands in Frozen before "cream" hits Dairy.
    private static let keywords: [(GroceryCategory, [String])] = [
        (.frozen, ["frozen", "ice cream", "popsicle", "ice"]),
        (.household, ["paper towel", "toilet paper", "trash bag", "soap", "detergent",
                      "sponge", "foil", "napkin", "bleach", "shampoo", "toothpaste", "jabón"]),
        (.beverages, ["coffee", "tea", "juice", "soda", "water", "beer", "wine",
                      "kombucha", "café", "jugo", "agua", "cerveza"]),
        (.dairy, ["milk", "cheese", "yogurt", "butter", "cream", "egg", "creamer",
                  "leche", "queso", "huevo", "mantequilla", "crema"]),
        (.meat, ["chicken", "beef", "pork", "turkey", "bacon", "sausage", "steak", "ham",
                 "fish", "salmon", "tuna", "shrimp", "pollo", "carne", "res", "cerdo", "chorizo"]),
        (.bakery, ["bread", "bagel", "tortilla", "bun", "muffin", "croissant", "pan", "bolillo"]),
        (.produce, ["apple", "banana", "lettuce", "tomato", "onion", "garlic", "potato",
                    "avocado", "lime", "lemon", "carrot", "spinach", "cilantro", "berries",
                    "strawberry", "grape", "orange", "cucumber", "celery", "fruit", "jalapeño",
                    "aguacate", "cebolla", "jitomate", "limón", "papa", "manzana", "plátano"]),
        (.pantry, ["rice", "pasta", "bean", "flour", "sugar", "oil", "salt", "cereal",
                   "sauce", "spice", "oats", "peanut butter", "honey", "salsa",
                   "arroz", "frijol", "harina", "azúcar", "aceite", "sal"]),
    ]
}
