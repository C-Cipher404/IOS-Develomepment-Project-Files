//
//  DogDetailView.swift
//  EarthExplorer Project 5
//
//  Created by Cortney Anderson on 12/15/26.
//


import SwiftUI
import SwiftData

struct DogDetailView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    @Bindable var dog: SavedDog
    @State private var editedName: String

    init(dog: SavedDog) {
        self.dog = dog
        _editedName = State(initialValue: dog.name)
    }

    var body: some View {
        Form {
            Section("My Dog") {
                if let picture = UIImage(data: dog.imageData) {
                    Image(uiImage: picture)
                        .resizable()
                        .scaledToFit()
                        .frame(maxWidth: .infinity)
                }

                TextField("Dog Name", text: $editedName)
            }

            Section {
                Button("Save Changes") {
                    saveChanges()
                }
                .buttonStyle(.borderedProminent)
            }
        }
        .navigationTitle("Edit Dog")
    }

    func saveChanges() {
        let name = editedName.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        dog.name = name.isEmpty ? "Mystery Pup" : name

        do {
            try modelContext.save()
            dismiss()
        } catch {
            print("Could not save dog: \(error)")
        }
    }
}
