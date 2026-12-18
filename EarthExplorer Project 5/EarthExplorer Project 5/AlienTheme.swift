//
//  AlienTheme.swift
//  EarthExplorer Project 5
//
//  Created by Cortney Anderson on 12/17/26.
//


import SwiftUI

// MARK: - EarthExplorer Alien Theme

enum AlienTheme {
    static let green = Color(
        red: 0.10,
        green: 0.70,
        blue: 0.33
    )

    static let darkGreen = Color(
        red: 0.05,
        green: 0.27,
        blue: 0.17
    )

    static let mint = Color(
        red: 0.82,
        green: 0.98,
        blue: 0.87
    )

    static let background = LinearGradient(
        colors: [
            Color(red: 0.91, green: 1.00, blue: 0.94),
            Color(red: 0.81, green: 0.95, blue: 0.86)
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}

// MARK: - Alien Background

struct AlienBackground: View {
    var body: some View {
        ZStack {
            AlienTheme.background

            VStack {
                HStack {
                    Image(systemName: "sparkles")
                        .font(.largeTitle)

                    Spacer()

                    Image(systemName: "moon.stars.fill")
                        .font(.title)
                }

                Spacer()

                HStack {
                    Spacer()

                    Image(systemName: "sparkle")
                        .font(.largeTitle)
                }
            }
            .foregroundStyle(
                AlienTheme.green.opacity(0.13)
            )
            .padding(35)
        }
        .ignoresSafeArea()
    }
}

// MARK: - Reusable Alien Header

struct AlienHeader: View {
    let title: String
    let subtitle: String
    let symbol: String

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 18)
                    .fill(AlienTheme.darkGreen)
                    .frame(width: 65, height: 65)

                Text("👽")
                    .font(.system(size: 38))
            }

            VStack(alignment: .leading, spacing: 5) {
                Text("MISSION: PLANET EARTH")
                    .font(.caption2.bold())
                    .tracking(1.3)
                    .foregroundStyle(AlienTheme.green)

                Text(title)
                    .font(.title3.bold())
                    .foregroundStyle(AlienTheme.darkGreen)

                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer(minLength: 0)

            Image(systemName: symbol)
                .foregroundStyle(AlienTheme.green)
        }
        .padding(12)
        .background(
            AlienTheme.mint.opacity(0.7),
            in: RoundedRectangle(cornerRadius: 20)
        )
    }
}
