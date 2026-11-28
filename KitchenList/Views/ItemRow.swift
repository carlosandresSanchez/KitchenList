import SwiftUI
import SwiftData

struct ItemRow: View {
    @Bindable var item: GroceryItem

    var body: some View {
        Button {
            withAnimation(.snappy) { item.togglePurchased() }
        } label: {
            HStack(spacing: 12) {
                Image(systemName: item.isPurchased ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundStyle(item.isPurchased ? Color.accentColor : Color.secondary)
                    .contentTransition(.symbolEffect(.replace))
                Text(item.name)
                    .strikethrough(item.isPurchased)
                    .foregroundStyle(item.isPurchased ? .secondary : .primary)
                Spacer()
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .sensoryFeedback(.selection, trigger: item.isPurchased)
        .contextMenu {
            Picker("Aisle", selection: $item.category) {
                ForEach(GroceryCategory.allCases) { category in
                    Label(category.title, systemImage: category.symbol).tag(category)
                }
            }
        }
    }
}
