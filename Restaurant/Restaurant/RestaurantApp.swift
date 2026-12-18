//
//  RestaurantApp.swift
//  Restaurant
//
//  Created by Cortney Anderson on 12/11/26.
//


import SwiftUI

@main
struct RestaurantApp: App {
    @State private var orderViewModel = OrderViewModel()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(orderViewModel)
        }
    }
}
