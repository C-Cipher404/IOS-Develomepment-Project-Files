//
//  DogListCell.swift
//  EarthExplorer Project 5
//
//  Created by Cortney Anderson on 12/15/26.
//


import SwiftUI

struct DogListCell: View {
    let dog: SavedDog

    var body: some View {
        HStack(spacing: 14) {
            if let picture = UIImage(data: dog.imageData) {
                Image(uiImage: picture)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 65, height: 65)
                    .clipShape(
                        RoundedRectangle(cornerRadius: 12)
                    )
            } else {
                Image(systemName: "pawprint.fill")
                    .frame(width: 65, height: 65)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(dog.name)
                    .font(.headline)

                Text(dog.createdAt, style: .date)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()
        }
        .padding(.vertical, 5)
    }
}
