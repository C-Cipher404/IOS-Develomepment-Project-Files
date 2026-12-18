//
//  DogView.swift
//  EarthExplorer Project 5
//
//  Created by Cortney Anderson on 12/15/26.
//


import SwiftUI
import SwiftData

@MainActor
struct DogView: View {
    @Environment(\.modelContext) private var modelContext

    @Query(sort: \SavedDog.createdAt, order: .reverse)
    private var dogs: [SavedDog]

    private let service: any DogAPIServiceProtocol

    @State private var imageData: Data?
    @State private var sourceURL = ""
    @State private var dogName = ""
    @State private var isLoading = false
    @State private var errorMessage: String?

    init(service: (any DogAPIServiceProtocol)? = nil) {
        self.service = service ?? DogAPIService()
    }

    var body: some View {
        NavigationStack {
            List {

                Section {
                    VStack(spacing: 18) {

                        AlienHeader(
                            title: "GALACTIC DOG LAB",
                            subtitle: "Meet Earth's furry creatures!",
                            symbol: "pawprint.fill"
                        )

                        Group {
                            if let imageData,
                               let picture = UIImage(data: imageData) {

                                Image(uiImage: picture)
                                    .resizable()
                                    .scaledToFit()
                                    .clipShape(
                                        RoundedRectangle(cornerRadius: 18)
                                    )

                            } else if isLoading {
                                ProgressView("Finding an Earth creature...")
                                    .tint(AlienTheme.green)

                            } else {
                                Image(systemName: "pawprint.fill")
                                    .font(.system(size: 65))
                                    .foregroundStyle(AlienTheme.green)
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 250)

                        // Name the Dog
                        TextField(
                            "Give this Earth creature a name",
                            text: $dogName
                        )
                        .textFieldStyle(.roundedBorder)

                        // Generate a New Image
                        Button {
                            Task {
                                await saveAndLoadNext()
                            }
                        } label: {
                            Label(
                                "Discover New Dog",
                                systemImage: "arrow.clockwise"
                            )
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(AlienTheme.green)
                        .disabled(isLoading || imageData == nil)

                        Text("Discovering a new dog saves the current one!")
                            .font(.caption)
                            .foregroundStyle(AlienTheme.darkGreen)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.vertical, 10)
                }
                .listRowBackground(
                    AlienTheme.mint.opacity(0.75)
                )

                Section {
                    if dogs.isEmpty {
                        ContentUnavailableView(
                            "No Earth Dogs Saved",
                            systemImage: "pawprint",
                            description: Text(
                                "Name a dog and discover another to save it!"
                            )
                        )
                    }

                    ForEach(dogs) { dog in
                        NavigationLink {
                            DogDetailView(dog: dog)
                        } label: {
                            DogListCell(dog: dog)
                        }
                    }
                    .onDelete(perform: deleteDogs)

                } header: {
                    Label(
                        "My Saved Earth Dogs (\(dogs.count))",
                        systemImage: "star.fill"
                    )
                    .foregroundStyle(AlienTheme.darkGreen)
                }
                .listRowBackground(
                    AlienTheme.mint.opacity(0.65)
                )
            }
            .navigationTitle("Earth Dogs 👽")
            .scrollContentBackground(.hidden)
            .background(AlienBackground())
            .tint(AlienTheme.green)

            .task {
                if imageData == nil && !isLoading {
                    await loadDog()
                }
            }

            .alert(
                "Galactic Dog Error",
                isPresented: Binding(
                    get: { errorMessage != nil },
                    set: { value in
                        if !value {
                            errorMessage = nil
                        }
                    }
                )
            ) {
                Button("OK", role: .cancel) {
                    errorMessage = nil
                }

                Button("Try Again") {
                    Task {
                        await loadDog()
                    }
                }
            } message: {
                Text(errorMessage ?? "Please try again.")
            }
        }
    }

    // MARK: - Download Random Dog

    func loadDog() async {
        guard !isLoading else { return }

        isLoading = true
        defer { isLoading = false }

        do {
            let picture = try await service.fetchRandomDog()

            imageData = picture.imageData
            sourceURL = picture.sourceURL

        } catch {
            errorMessage = error.localizedDescription
        }
    }

    // MARK: - Save Dog and Load Next

    func saveAndLoadNext() async {
        guard let imageData else { return }

        let name = dogName.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        let savedDog = SavedDog(
            name: name.isEmpty ? "Mystery Pup" : name,
            imageData: imageData,
            sourceURL: sourceURL
        )

        modelContext.insert(savedDog)

        do {
            try modelContext.save()
        } catch {
            errorMessage = error.localizedDescription
            return
        }

        dogName = ""
        self.imageData = nil

        await loadDog()
    }

    // MARK: - Delete Saved Dogs

    func deleteDogs(at offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(dogs[index])
        }

        do {
            try modelContext.save()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

// MARK: - Offline Preview

#Preview("Galactic Dogs") {
    let schema = Schema([
        SavedDog.self,
        CachedNobelYear.self
    ])

    let configuration = ModelConfiguration(
        schema: schema,
        isStoredInMemoryOnly: true
    )

    let container = try! ModelContainer(
        for: schema,
        configurations: [configuration]
    )

    DogView(service: FakeDogAPIService())
        .modelContainer(container)
}
