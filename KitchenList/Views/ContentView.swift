import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \GroceryItem.createdAt, order: .reverse) private var items: [GroceryItem]

    @State private var draft = ""
    @State private var addedCount = 0
    @FocusState private var isTyping: Bool

    private struct AisleSection: Identifiable {
        let category: GroceryCategory
        let items: [GroceryItem]
        var id: GroceryCategory { category }
    }

    private var toBuy: [GroceryItem] { items.filter { !$0.isPurchased } }

    private var inCart: [GroceryItem] {
        items.filter(\.isPurchased)
            .sorted { ($0.purchasedAt ?? .distantPast) > ($1.purchasedAt ?? .distantPast) }
    }

    private var aisles: [AisleSection] {
        Dictionary(grouping: toBuy, by: \.category)
            .map { AisleSection(category: $0.key, items: $0.value) }
            .sorted { $0.category.sortOrder < $1.category.sortOrder }
    }

    private var shareText: String {
        "Grocery list:\n" + toBuy.map { "• \($0.name)" }.joined(separator: "\n")
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    HStack(spacing: 12) {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                            .foregroundStyle(.tint)
                        TextField("Out of something? Add it…", text: $draft)
                            .focused($isTyping)
                            .submitLabel(.done)
                            .textInputAutocapitalization(.sentences)
                            .onSubmit(addDraft)
                    }
                    .listRowBackground(Color.rowBackground)
                } footer: {
                    Text("Tip: add several at once with commas, e.g. “milk, eggs, cilantro”.")
                }

                if toBuy.isEmpty {
                    ContentUnavailableView(
                        "Kitchen's stocked",
                        systemImage: "cart",
                        description: Text("Add things as you notice they're running out, or say “Hey Siri, add eggs with Pantry”.")
                    )
                    .listRowBackground(Color.clear)
                }

                ForEach(aisles) { aisle in
                    Section {
                        ForEach(aisle.items) { ItemRow(item: $0) }
                            .onDelete { offsets in delete(offsets.map { aisle.items[$0] }) }
                            .listRowBackground(Color.rowBackground)
                    } header: {
                        Label(aisle.category.title, systemImage: aisle.category.symbol)
                            .foregroundStyle(.tint)
                    }
                }

                if !inCart.isEmpty {
                    Section {
                        ForEach(inCart) { ItemRow(item: $0) }
                            .onDelete { offsets in delete(offsets.map { inCart[$0] }) }
                            .listRowBackground(Color.rowBackground)
                    } header: {
                        Label("In the cart", systemImage: "cart.fill")
                            .foregroundStyle(.tint)
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .background(
                LinearGradient(
                    colors: [.listBackgroundTop, .listBackground],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
            )
            .navigationTitle("Groceries")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    ShareLink(item: shareText) {
                        Image(systemName: "square.and.arrow.up")
                    }
                    .disabled(toBuy.isEmpty)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done Shopping", action: clearCart)
                        .disabled(inCart.isEmpty)
                }
            }
            .sensoryFeedback(.success, trigger: addedCount)
            // Teach Siri the current item names so "Add eggs with Pantry" works.
            .task(id: items.count) {
                KitchenListShortcuts.updateAppShortcutParameters()
            }
        }
    }

    private func addDraft() {
        let names = draft.split(separator: ",").map(String.init)
        draft = ""
        var added = false
        withAnimation {
            for name in names where GroceryStore.add(name: name, in: context) != nil {
                added = true
            }
        }
        if added { addedCount += 1 }
        isTyping = true // keep the keyboard up for rapid entry
    }

    private func delete(_ doomed: [GroceryItem]) {
        withAnimation {
            for item in doomed { context.delete(item) }
        }
    }

    private func clearCart() {
        delete(inCart)
    }
}

#Preview {
    let container = try! ModelContainer(
        for: GroceryItem.self,
        configurations: ModelConfiguration(isStoredInMemoryOnly: true)
    )
    for name in ["Milk", "Avocados", "Tortillas", "Coffee", "Paper towels"] {
        GroceryStore.add(name: name, in: container.mainContext)
    }
    return ContentView().modelContainer(container)
}
