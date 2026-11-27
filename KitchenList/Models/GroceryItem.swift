import Foundation
import SwiftData

@Model
final class GroceryItem {
    // Every property has a default so the model is ready for CloudKit sync later.
    var name: String = ""
    var categoryRaw: String = "other"
    var isPurchased: Bool = false
    var createdAt: Date = Date.now
    var purchasedAt: Date?

    init(name: String, category: GroceryCategory) {
        self.name = name
        self.categoryRaw = category.rawValue
        self.createdAt = .now
    }

    var category: GroceryCategory {
        get { GroceryCategory(rawValue: categoryRaw) ?? .other }
        set { categoryRaw = newValue.rawValue }
    }

    func togglePurchased() {
        isPurchased.toggle()
        purchasedAt = isPurchased ? .now : nil
    }
}

enum GroceryStore {
    /// Adds an item, or puts it back on the list if it was already there
    /// (e.g. sitting in the cart from last time). Returns nil for blank input.
    @discardableResult
    static func add(name raw: String, in context: ModelContext) -> GroceryItem? {
        let name = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else { return nil }

        let existing = (try? context.fetch(FetchDescriptor<GroceryItem>())) ?? []
        if let match = existing.first(where: {
            $0.name.localizedCaseInsensitiveCompare(name) == .orderedSame
        }) {
            match.isPurchased = false
            match.purchasedAt = nil
            match.createdAt = .now
            return match
        }

        let item = GroceryItem(name: name, category: .guess(for: name))
        context.insert(item)
        return item
    }
}
