//
//  RepresentativesView.swift
//  EarthExplorer Project 5
//
//  Created by Cortney Anderson on 12/16/26.
//


import SwiftUI

@MainActor
struct RepresentativesView: View {

    private let service: any RepresentativeAPIControllerProtocol

    @State private var searchText = "UT"
    @State private var office: OfficeType = .representatives
    @State private var people: [Representative] = []
    @State private var isLoading = false
    @State private var message = "Search by ZIP code or state."

    init(
        service: (any RepresentativeAPIControllerProtocol)? = nil
    ) {
        self.service = service ?? RepresentativeAPIController()
    }

    var body: some View {
        NavigationStack {
            List {

                // MARK: - Earth Government Search
                Section {
                    VStack(alignment: .leading, spacing: 18) {

                        AlienHeader(
                            title: "EARTH GOVERNMENT",
                            subtitle: "Discover Earth's human leaders!",
                            symbol: "building.columns.fill"
                        )

                        Text("🌎 Find Your Earth Representatives")
                            .font(.headline)
                            .foregroundStyle(AlienTheme.darkGreen)

                        // Search Field
                        TextField(
                            "ZIP code or State",
                            text: $searchText
                        )
                        .textFieldStyle(.roundedBorder)
                        .textInputAutocapitalization(.characters)
                        .submitLabel(.search)
                        .onSubmit {
                            Task {
                                await search()
                            }
                        }

                        // Choose Senators or Representatives
                        Picker("Find", selection: $office) {
                            ForEach(OfficeType.allCases) { type in
                                Text(type.rawValue)
                                    .tag(type)
                            }
                        }
                        .pickerStyle(.segmented)

                        // Search Button
                        Button {
                            Task {
                                await search()
                            }
                        } label: {
                            Label(
                                "Search Earth Government",
                                systemImage: "magnifyingglass"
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

                // MARK: - Search Results
                Section {

                    if isLoading {
                        HStack {
                            Spacer()

                            ProgressView("Searching Earth...")
                                .tint(AlienTheme.green)

                            Spacer()
                        }
                        .padding()
                    }

                    else if people.isEmpty {
                        VStack(spacing: 12) {
                            Image(systemName: "globe.americas.fill")
                                .font(.system(size: 35))
                                .foregroundStyle(AlienTheme.green)

                            Text(message)
                                .foregroundStyle(AlienTheme.darkGreen)
                                .multilineTextAlignment(.center)
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                    }

                    ForEach(people) { person in
                        VStack(alignment: .leading, spacing: 10) {

                            Label(
                                person.name,
                                systemImage: "person.crop.circle.fill"
                            )
                            .font(.headline)
                            .foregroundStyle(AlienTheme.darkGreen)

                            Label(
                                "\(person.state) • \(person.district)",
                                systemImage: "mappin.circle.fill"
                            )
                            .font(.subheadline)
                            .foregroundStyle(.secondary)

                            if let party = person.party {
                                Text("Political Party: \(party)")
                                    .font(.caption)
                            }

                            if let phone = person.phone {
                                Label(
                                    phone,
                                    systemImage: "phone.fill"
                                )
                                .font(.caption)
                            }

                            if let link = person.link,
                               let url = URL(string: link) {

                                Link(destination: url) {
                                    Label(
                                        "Visit Official Website",
                                        systemImage: "link"
                                    )
                                    .font(.caption.bold())
                                }
                                .tint(AlienTheme.green)
                            }
                        }
                        .padding(.vertical, 8)
                    }

                } header: {
                    Label(
                        "Earth Leaders Found (\(people.count))",
                        systemImage: "person.3.fill"
                    )
                    .foregroundStyle(AlienTheme.darkGreen)
                }
                .listRowBackground(
                    AlienTheme.mint.opacity(0.65)
                )
            }
            .navigationTitle("Earth Government 👽")
            .scrollContentBackground(.hidden)
            .background(AlienBackground())
            .tint(AlienTheme.green)
        }
    }

    // MARK: - Search Representatives API

    func search() async {
        guard !isLoading else { return }

        isLoading = true
        people = []
        message = "Searching..."

        defer {
            isLoading = false
        }

        do {
            people = try await service.search(
                query: searchText,
                office: office
            )

            message = people.isEmpty
                ? "No Earth leaders found."
                : ""

        } catch {
            message = error.localizedDescription
        }
    }
}
