//
//  MenuItemRow.swift
//  Restaurant
//
//  Created by Cortney Anderson on 12/14/26.
//


import SwiftUI

struct MenuItemRow: View {
    let item: MenuItem

    var body: some View {
        HStack(spacing: 12) {
            AsyncImage(url: URL(string: item.imageUrl)) { phase in
                switch phase {
                case .success(let image):
                    image
                        .resizable()
                        .scaledToFill()

                case .empty, .failure:
                    Image(systemName: "photo.on.rectangle")
                        .resizable()
                        .scaledToFit()
                        .foregroundStyle(.secondary)

                @unknown default:
                    Image(systemName: "photo.on.rectangle")
                }
            }
            .frame(width: 60, height: 60)
            .clipShape(RoundedRectangle(cornerRadius: 8))

            VStack(alignment: .leading, spacing: 5) {
                Text(item.name)
                    .font(.headline)

                Text(item.price.formatted(.currency(code: "USD")))
                    .foregroundStyle(.secondary)
            }
        }
    }
}
