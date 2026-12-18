//
//  MenuItemDetailView.swift
//  Restaurant
//
//  Created by Cortney Anderson on 12/11/26.
//


import SwiftUI

struct MenuItemDetailView: View {
    @Environment(OrderViewModel.self) private var order

    let item: MenuItem

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                AsyncImage(url: URL(string: item.imageUrl)) { phase in
                    switch phase {
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFit()

                    case .empty, .failure:
                        Image(systemName: "photo.on.rectangle")
                            .resizable()
                            .scaledToFit()
                            .foregroundStyle(.secondary)
                            .padding(60)

                    @unknown default:
                        Image(systemName: "photo.on.rectangle")
                    }
                }
                .frame(maxWidth: .infinity)
                .frame(height: 250)

                Text(item.name)
                    .font(.largeTitle)
                    .bold()

                Text(item.price.formatted(.currency(code: "USD")))
                    .font(.title2)
                    .foregroundStyle(.secondary)

                Text(item.description)
                    .font(.body)
            }
            .padding()
        }
        .navigationTitle(item.name)
        .navigationBarTitleDisplayMode(.inline)
        .safeAreaInset(edge: .bottom) {
            Button("Add to Order") {
                order.addItem(item)
            }
            .buttonStyle(.borderedProminent)
            .frame(maxWidth: .infinity)
            .padding()
            .background(.regularMaterial)
        }
    }
}

#Preview("Sample Item") {
    NavigationStack {
        MenuItemDetailView(
            item: FakeMenuService.sampleItems[0]
        )
    }
    .environment(
        OrderViewModel(menuService: FakeMenuService())
    )
}
