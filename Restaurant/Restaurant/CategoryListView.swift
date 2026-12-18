//
//  CategoryListView.swift
//  Restaurant
//
//  Created by Cortney Anderson on 12/11/26.
//


import SwiftUI

@MainActor
struct CategoryListView: View {
    @State private var viewModel: CategoryListViewModel

    init(viewModel: CategoryListViewModel? = nil) {
        _viewModel = State(
            initialValue: viewModel ?? CategoryListViewModel()
        )
    }

    var body: some View {
        NavigationStack {
            Group {
                switch viewModel.state {
                case .loading:
                    ProgressView("Loading...")

                case .loaded(let categories):
                    List(categories, id: \.self) { category in
                        NavigationLink {
                            MenuListView(category: category)
                        } label: {
                            Text(category.capitalized)
                        }
                    }

                case .failed(let message):
                    VStack(spacing: 16) {
                        Text(message)
                            .foregroundStyle(.red)
                            .multilineTextAlignment(.center)

                        Button("Try Again") {
                            Task {
                                await viewModel.loadCategories()
                            }
                        }
                        .buttonStyle(.borderedProminent)
                    }
                    .padding()
                }
            }
            .navigationTitle("Menu")
            .task {
                await viewModel.loadCategories()
            }
        }
    }
}

#Preview("Loaded") {
    CategoryListView(
        viewModel: CategoryListViewModel(
            menuService: FakeMenuService()
        )
    )
}

#Preview("Failed") {
    CategoryListView(
        viewModel: CategoryListViewModel(
            menuService: FailingMenuService()
        )
    )
}

#Preview("Loading") {
    CategoryListView(
        viewModel: CategoryListViewModel(
            menuService: SlowMenuService()
        )
    )
}
