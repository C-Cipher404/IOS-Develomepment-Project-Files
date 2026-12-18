//
//  NobelView.swift
//  EarthExplorer Project 5
//
//  Created by Cortney Anderson on 12/17/26.
//


import SwiftUI
import SwiftData

@MainActor
struct NobelView: View {

    @Environment(\.modelContext) private var modelContext

    @Query private var cachedYears: [CachedNobelYear]

    @State private var yearText = "2024"
    @State private var winners: [NobelWinner] = []

    @State private var selectedYear: Int?
    @State private var isLoading = false
    @State private var fromCache = false

    @State private var message =
        "Enter a year to discover Nobel Prize winners."

    private let service = NobelAPIService()

    var body: some View {
        NavigationStack {
            List {

                // MARK: - Galactic Discovery Search
                Section {
                    VStack(alignment: .leading, spacing: 18) {

                        AlienHeader(
                            title: "GALACTIC GENIUSES",
                            subtitle: "Meet Earth's brilliant minds!",
                            symbol: "medal.fill"
                        )

                        Text("🛸 Discover Earth's Greatest Minds")
                            .font(.headline)
                            .foregroundStyle(AlienTheme.darkGreen)

                        Text(
                            "Explore Nobel Prize winners and their discoveries."
                        )
                        .font(.subheadline)
                        .foregroundStyle(.secondary)

                        // Enter a Year
                        TextField(
                            "Enter a year",
                            text: $yearText
                        )
                        .keyboardType(.numberPad)
                        .textFieldStyle(.roundedBorder)

                        // Search Button
                        Button {
                            Task {
                                await search()
                            }
                        } label: {
                            Label(
                                "Discover Nobel Winners",
                                systemImage: "sparkles"
                            )
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(AlienTheme.green)
                        .disabled(isLoading)
                    }
                    .padding(.vertical, 10)
                }
                .listRowBackground(
                    AlienTheme.mint.opacity(0.75)
                )

                // MARK: - Nobel Prize Results
                Section {

                    if let selectedYear {
                        HStack {
                            Label(
                                "Year \(selectedYear)",
                                systemImage: "calendar"
                            )
                            .font(.headline)
                            .foregroundStyle(AlienTheme.darkGreen)

                            Spacer()

                            Text(
                                fromCache ? "CACHED" : "DOWNLOADED"
                            )
                            .font(.caption.bold())
                            .foregroundStyle(AlienTheme.green)
                        }
                    }

                    if isLoading {
                        ProgressView("Discovering winners...")
                            .tint(AlienTheme.green)
                    }

                    else if winners.isEmpty {
                        VStack(spacing: 12) {
                            Image(systemName: "star.circle.fill")
                                .font(.system(size: 40))
                                .foregroundStyle(AlienTheme.green)

                            Text(message)
                                .foregroundStyle(AlienTheme.darkGreen)
                                .multilineTextAlignment(.center)
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                    }

                    ForEach(winners) { winner in
                        VStack(alignment: .leading, spacing: 10) {

                            Label(
                                winner.category,
                                systemImage: "star.fill"
                            )
                            .font(.caption.bold())
                            .foregroundStyle(AlienTheme.green)

                            Text(winner.name)
                                .font(.headline)
                                .foregroundStyle(AlienTheme.darkGreen)

                            Text(winner.motivation)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                        .padding(.vertical, 10)
                    }

                } header: {
                    Label(
                        "Galactic Hall of Fame",
                        systemImage: "trophy.fill"
                    )
                    .foregroundStyle(AlienTheme.darkGreen)
                }
                .listRowBackground(
                    AlienTheme.mint.opacity(0.65)
                )
            }
            .navigationTitle("Nobel Prizes 👽")
            .scrollContentBackground(.hidden)
            .background(AlienBackground())
            .tint(AlienTheme.green)
        }
    }

    // MARK: - Search and SwiftData Cache

    func search() async {
        guard !isLoading else { return }

        let input = yearText.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        let currentYear = Calendar.current.component(
            .year,
            from: Date()
        )

        guard let year = Int(input),
              year >= 1901,
              year <= currentYear else {
            winners = []
            selectedYear = nil
            message = "Please enter a valid year."
            return
        }

        selectedYear = year

        // MARK: - Check SwiftData Cache First

        if let savedYear = cachedYears.first(where: {
            $0.year == year
        }) {

            do {
                winners = try JSONDecoder().decode(
                    [NobelWinner].self,
                    from: savedYear.winnersJSON
                )

                fromCache = true

                message = winners.isEmpty
                    ? "No winners found for this year."
                    : ""

                print("Loaded \(year) from SwiftData cache")
                return

            } catch {
                message = "Could not read saved results."
                winners = []
                return
            }
        }

        // MARK: - Download From Nobel API

        isLoading = true
        winners = []
        fromCache = false
        message = "Downloading winners..."

        defer {
            isLoading = false
        }

        do {
            let results = try await service.fetchWinners(
                for: year
            )

            let encodedData = try JSONEncoder().encode(
                results
            )

            // Save downloaded year to SwiftData.
            let newCache = CachedNobelYear(
                year: year,
                winnersJSON: encodedData
            )

            modelContext.insert(newCache)
            try modelContext.save()

            winners = results

            message = results.isEmpty
                ? "No winners found for this year."
                : ""

            print("Saved \(year) to SwiftData")

        } catch {
            message = error.localizedDescription
        }
    }
}

