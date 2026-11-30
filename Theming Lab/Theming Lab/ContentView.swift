//
//  ContentView.swift
//  Theming Lab
//
//  Created by Cortney Anderson on 11/24/26.
//


import SwiftUI

struct Theme {
    static let cardBackground = Color("CardBackground")
    static let titleFont: Font = .title.bold()
    static let spacing: CGFloat = 20
}

struct ContentView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Welcome! 💜")
                .font(Theme.titleFont)
                .foregroundStyle(.primary)

            Text("This card changes colors in Light and Dark Mode.")
                .font(.body)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Theme.spacing)
        .background(
            Theme.cardBackground,
            in: RoundedRectangle(cornerRadius: 16)
        )
        .padding()
    }
}

#Preview("Light") {
    ContentView()
        .environment(\.colorScheme, .light)
}

#Preview("Dark") {
    ContentView()
        .environment(\.colorScheme, .dark)
}

