//
//  CategoryListView.swift
//  Meal Finder
//
//  Created by Cortney Anderson on 12/1/26.
//


import SwiftUI

struct CategoryListView: View {
    @State private var viewModel = CategoryListViewModel()

    var body: some View {
        NavigationStack {
            Group {
                switch viewModel.state {

                case .loading:
                    ProgressView("Loading categories...")
                        .frame(
                            maxWidth: .infinity,
                            maxHeight: .infinity
                        )

                case .loaded(let categories):
                    List(categories, id: \.idCategory) { category in
                        HStack(spacing: 12) {
                            AsyncImage(
                                url: URL(string: category.strCategoryThumb)
                            ) { phase in
                                switch phase {
                                case .empty:
                                    ProgressView()

                                case .success(let image):
                                    image
                                        .resizable()
                                        .scaledToFit()

                                case .failure:
                                    Image(systemName: "photo")
                                        .font(.title)
                                        .foregroundStyle(.secondary)

                                @unknown default:
                                    Image(systemName: "photo")
                                }
                            }
                            .frame(width: 60, height: 60)

                            VStack(alignment: .leading, spacing: 5) {
                                Text(category.strCategory)
                                    .font(.headline)

                                Text(category.strCategoryDescription)
                                    .font(.caption)
                                    .lineLimit(2)
                            }
                        }
                    }

                case .failed(let message):
                    VStack(spacing: 15) {
                        Text("Could not load categories")
                            .font(.headline)

                        Text(message)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)

                        Button("Try Again") {
                            Task {
                                await viewModel.loadCategories()
                            }
                        }
                    }
                    .padding()
                    .frame(
                        maxWidth: .infinity,
                        maxHeight: .infinity
                    )
                }
            }
            .navigationTitle("Categories")
        }
        .task {
            await viewModel.loadCategories()
        }
    }
}

#Preview {
    CategoryListView()
}
