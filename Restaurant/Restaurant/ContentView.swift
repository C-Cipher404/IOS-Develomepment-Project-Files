//
//  ContentView.swift
//  Restaurant
//
//  Created by Cortney Anderson on 12/11/26.
//


import SwiftUI

struct ContentView: View {
    @Environment(OrderViewModel.self) private var order

    var body: some View {
        TabView {
            Tab("Menu", systemImage: "list.bullet") {
                CategoryListView()
            }

            Tab("Your Order", systemImage: "bag") {
                OrderView()
            }
            .badge(order.orderItems.count)
        }
    }
}

#Preview {
    ContentView()
        .environment(OrderViewModel())
}
