//
//  MenuListView.swift
//  Restaurant
//
//  Created by Cortney Anderson on 12/11/26.
//


import SwiftUI

@MainActor
struct MenuListView: View {
    let category: String

    @State private var viewModel: MenuListViewModel

    init(
        category: String,
        viewModel: MenuListViewModel? = nil
    ) {
        self.category = category

        _viewModel = State(
            initialValue: viewModel ?? MenuListViewModel()
        )
    }

    var body: some View {
        Group {
            switch viewModel.state {
            case .loading:
                ProgressView("Loading...")

            case .loaded(let items):
                List(items) { item in
                    NavigationLink {
                        MenuItemDetailView(item: item)
                    } label: {
                        MenuItemRow(item: item)
                    }
                }

            case .failed(let message):
                VStack(spacing: 16) {
                    Text(message)
                        .foregroundStyle(.red)
                        .multilineTextAlignment(.center)

                    Button("Try Again") {
                        Task {
                            await viewModel.loadMenu(for: category)
                        }
                    }
                    .buttonStyle(.borderedProminent)
                }
                .padding()
            }
        }
        .navigationTitle(category.capitalized)
        .task {
            await viewModel.loadMenu(for: category)
        }
    }
}

#Preview("Loaded") {
    NavigationStack {
        MenuListView(
            category: "entrees",
            viewModel: MenuListViewModel(
                menuService: FakeMenuService()
            )
        )
    }
    .environment(
        OrderViewModel(menuService: FakeMenuService())
    )
}

#Preview("Failed") {
    NavigationStack {
        MenuListView(
            category: "entrees",
            viewModel: MenuListViewModel(
                menuService: FailingMenuService()
            )
        )
    }
    .environment(
        OrderViewModel(menuService: FakeMenuService())
    )
}
