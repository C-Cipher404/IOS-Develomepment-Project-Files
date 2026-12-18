//
//  ContentView.swift
//  Basic Journal App
//
//  Created by Cortney Anderson on 12/8/26.
//


import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext

    @Query(sort: \Journal.updatedAt, order: .reverse)
    private var journals: [Journal]

    @State private var showingJournalAlert = false
    @State private var journalTitle = ""
    @State private var journalToEdit: Journal?

    var body: some View {
        NavigationStack {
            List {
                ForEach(journals) { journal in
                    NavigationLink {
                        EntriesView(journal: journal)
                    } label: {
                        VStack(alignment: .leading, spacing: 6) {
                            Text(journal.title)
                                .font(.headline)

                            Text("\(journal.entries.count) entries")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        .padding(.vertical, 4)
                    }
                    .contextMenu {
                        Button("Rename", systemImage: "pencil") {
                            journalToEdit = journal
                            journalTitle = journal.title
                            showingJournalAlert = true
                        }
                    }
                }
                .onDelete(perform: deleteJournals)
            }
            .navigationTitle("Journals")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        journalToEdit = nil
                        journalTitle = ""
                        showingJournalAlert = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .alert(
                journalToEdit == nil ? "New Journal" : "Rename Journal",
                isPresented: $showingJournalAlert
            ) {
                TextField("Journal Name", text: $journalTitle)

                Button("Cancel", role: .cancel) {
                    journalTitle = ""
                    journalToEdit = nil
                }

                Button("Save") {
                    saveJournal()
                }
            }
        }
    }

    func saveJournal() {
        let title = journalTitle.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        guard !title.isEmpty else { return }

        if let journalToEdit {
            journalToEdit.title = title
            journalToEdit.updatedAt = Date()
        } else {
            let newJournal = Journal(title: title)
            modelContext.insert(newJournal)
        }

        try? modelContext.save()

        journalTitle = ""
        journalToEdit = nil
    }

    func deleteJournals(at offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(journals[index])
        }

        try? modelContext.save()
    }
}

#Preview {
    ContentView()
        .modelContainer(
            for: [Journal.self, Entry.self],
            inMemory: true
        )
}
