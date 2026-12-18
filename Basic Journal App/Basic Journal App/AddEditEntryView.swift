//
//  AddEditEntryView.swift
//  Basic Journal App
//
//  Created by Cortney Anderson on 12/8/26.
//


import SwiftUI
import SwiftData

struct AddEditEntryView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    let journal: Journal
    let entry: Entry?

    @State private var title: String
    @State private var bodyText: String

    init(journal: Journal, entry: Entry? = nil) {
        self.journal = journal
        self.entry = entry
        _title = State(initialValue: entry?.title ?? "")
        _bodyText = State(initialValue: entry?.body ?? "")
    }

    var body: some View {
        NavigationStack {
            Form {
                TextField("Title", text: $title)

                Section("Journal Entry") {
                    TextEditor(text: $bodyText)
                        .frame(minHeight: 200)
                }
            }
            .navigationTitle(
                entry == nil ? "New Entry" : "Edit Entry"
            )
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveEntry()
                    }
                    .disabled(
                        title.trimmingCharacters(
                            in: .whitespacesAndNewlines
                        ).isEmpty
                    )
                }
            }
        }
    }

    func saveEntry() {
        if let entry {
            entry.title = title
            entry.body = bodyText
            entry.updatedAt = Date()
            entry.journal = journal
        } else {
            let newEntry = Entry(
                title: title,
                body: bodyText,
                journal: journal
            )

            modelContext.insert(newEntry)
        }

        journal.updatedAt = Date()

        do {
            try modelContext.save()
            dismiss()
        } catch {
            print("Could not save entry: \(error)")
        }
    }
}

